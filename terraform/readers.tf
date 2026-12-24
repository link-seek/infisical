# 每个消费方：一个 project-scoped identity + Kubernetes Auth。
#   - 项目级身份天生只能属于一个 project（不存在跨项目共用）
#   - 无长期 clientSecret：operator 用短时 SA token 登录，Infisical 用 TokenReview 验证
#
# 命名约定（与 k8s-platform CR / SA 一致，全部由 key 派生）：
#   identity        = infisical-reader-<key>
#   ServiceAccount  = infisical-reader-<key>（在同一 namespace）
#   identityId Secret = infisical-identity-<key>（key: identityId；apply 后由 CI 写入）
locals {
  readers = {
    boss-test     = {
      project_slug = "platform-opencode-boss-test"
      namespace    = "opencode-boss-test"
    }
    cognee        = {
      project_slug = "platform-cognee"
      namespace    = "cognee-trial"
    }
    cognee-broker = {
      project_slug = "platform-cognee-broker"
      namespace    = "cognee-trial"
    }
    go-proxy      = {
      project_slug = "platform-go-proxy"
      namespace    = "gateway"
    }
    team          = {
      project_slug = "platform-opencode-team"
      namespace    = "opencode-team"
    }
    tunnel        = {
      project_slug = "platform-opencode-tunnel"
      namespace    = "gateway"
    }
    xieyucheng    = {
      project_slug = "platform-opencode-xieyucheng"
      namespace    = "opencode-xieyucheng"
    }
    yingxin       = {
      project_slug = "platform-opencode-yingxin"
      namespace    = "opencode-yingxin"
    }
  }
}

data "infisical_projects_list" "readers" {
  slugs = distinct([for r in values(local.readers) : r.project_slug])
}

locals {
  project_ids = { for p in data.infisical_projects_list.readers.projects : p.slug => p.id }
}

resource "infisical_project_scoped_identity" "reader" {
  for_each = local.readers

  project_id = local.project_ids[each.value.project_slug]
  name       = "infisical-reader-${each.key}"
  roles      = [{ role_slug = "viewer" }]

  lifecycle {
    precondition {
      condition     = contains(keys(local.project_ids), each.value.project_slug)
      error_message = "project ${each.value.project_slug} 不在 Infisical（检查 project_slug 或先建 project）"
    }
  }
}

resource "infisical_identity_kubernetes_auth" "reader" {
  for_each = local.readers

  identity_id                   = infisical_project_scoped_identity.reader[each.key].id
  kubernetes_host               = var.kubernetes_host
  kubernetes_ca_certificate     = var.kubernetes_ca_certificate
  token_reviewer_jwt_wo         = var.token_reviewer_jwt
  token_reviewer_jwt_wo_version = var.token_reviewer_jwt_version
  allowed_namespaces            = [each.value.namespace]
  allowed_service_account_names = ["infisical-reader-${each.key}"]
  token_reviewer_mode           = "api"
}
