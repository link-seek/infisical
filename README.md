# link-seek/infisical

Infisical 控制面的声明源：项目身份 / 权限 / 认证方式（Terraform）。

| 层 | 仓 | 内容 |
|---|---|---|
| 值声明（写入口） | `link-seek/talos-prod` | environment secret `INFISICAL_WRITE_BATCH` + `infisical-write-values` / `infisical-coldstart` 流水线 |
| 同步清单 | `link-seek/k8s-platform`（+ 应用仓 CR） | operator、`InfisicalAuth`、`InfisicalStaticSecret` |
| **身份/权限/认证（本仓）** | `link-seek/infisical` | `terraform/`：project 身份、项目级角色、Kubernetes Auth |

## 原则

- **不放值**：没有 secret 值、没有 clientSecret；身份凭据走 Kubernetes Auth（operator 用短时 SA token）
- **只放控制面**：`terraform/readers.tf` 每个消费方一条声明：`project_slug` + `namespace`
- **命名约定**（由 key 派生，与 k8s-platform 的 SA/Secret/CR 对齐）：
  - identity `infisical-reader-<key>`（project-scoped，只能访问自己那个 project）
  - ServiceAccount `infisical-reader-<key>`（同 namespace，由 k8s-platform 建）
  - identityId Secret `infisical-identity-<key>`（key `identityId`，apply 后由 `iac` 流水线写入）
- **状态**：OBS `linkseek` 桶 `iac/infisical/terraform.tfstate`，不入仓

## 流水线

| 文件 | 触发 | 作用 |
|---|---|---|
| `.github/workflows/check.yml` | PR / push main | `terraform fmt -check` + `validate`（无凭据） |
| `.github/workflows/iac.yml` | `workflow_dispatch` `action=plan\|apply` | 进 tailnet → 现签 kubeconfig → port-forward svc/infisical → `terraform plan/apply`；apply 后把 `identityId` 写入各 ns Secret。apply 需 environment `infisical-prod` 审批 + `confirm=CONFIRM` |

## 依赖（在 k8s-platform）

- `infisical/infisical-token-reviewer`：ServiceAccount + `system:auth-delegator` 绑定 + token Secret（Infisical 调 TokenReview 用）
- 每个 reader 的 `infisical-reader-<key>` ServiceAccount

## 认证（OIDC，无长期 Infisical secret）

- CI 身份：`github-ci-infisical`（org admin，OIDC Auth，bound subject = `repo:link-seek@307812677/infisical@1509543216:environment:infisical-prod`，audience = `https://github.com/link-seek`）
- workflow 需 `permissions: id-token: write`；在 `environment: infisical-prod` 的 job 里现取 GitHub OIDC JWT → `INFISICAL_AUTH_JWT`，identityId 来自 environment variable `INFISICAL_OIDC_IDENTITY_ID`
- 唯一的 bootstrap 例外：`link-seek/talos-prod` 的 `infisical-coldstart` `stage=bootstrap` 用 `INFISICAL_ADMIN_PASSWORD`（实例管理员，break-glass）创建/更新这两个 OIDC 身份并写回 variable（`github-ci-infisical` / `github-ci-talos-prod`），随后不再使用管理员凭据

## Agent 读取密钥（Kubernetes Auth，常驻）

- 身份：`opencode-xieyucheng`（`agents.tf`，org role member），Kubernetes Auth 只允许 ns `opencode-xieyucheng` + SA `opencode-xieyucheng-agent`（Deployment 用的 SA）
- 权限：8 个 project 的 **viewer**（只读）；无 clientSecret
- identityId 通过 Deployment env `INFISICAL_IDENTITY_ID` 注入；API 地址 `http://infisical.infisical.svc.cluster.local:8080`

```python
# 在 opencode-xieyucheng Pod 内：登录拿 accessToken，再按 project slug 读 secret
import json, os, urllib.request
HOST = os.environ.get("INFISICAL_HOST", "http://infisical.infisical.svc.cluster.local:8080")
ID = os.environ["INFISICAL_IDENTITY_ID"]
SA = open("/var/run/secrets/kubernetes.io/serviceaccount/token").read()
def post(path, body):
    req = urllib.request.Request(HOST + path, data=json.dumps(body).encode(), method="POST",
        headers={"Content-Type": "application/json"})
    return json.load(urllib.request.urlopen(req, timeout=30))
def get(path, token):
    req = urllib.request.Request(HOST + path, headers={"Authorization": "Bearer " + token})
    return json.load(urllib.request.urlopen(req, timeout=30))
tok = post("/api/v1/auth/kubernetes-auth/login", {"identityId": ID, "jwt": SA})["accessToken"]
ws = {w["slug"]: w["id"] for w in get("/api/v1/projects", tok)["projects"]}
pid = ws["platform-cognee"]
secrets = get(f"/api/v3/secrets/raw?workspaceId={pid}&environment=prod&secretPath=/", tok)["secrets"]
print({s["secretKey"] for s in secrets})          # 只列 key 名
# val = next(s["secretValue"] for s in secrets if s["secretKey"] == "SOME_KEY")
```
