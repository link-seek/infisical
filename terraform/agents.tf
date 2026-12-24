# 常驻 agent 读取身份：opencode-xieyucheng 通过 Kubernetes Auth（Pod 的 ServiceAccount token）读 Infisical。
# - 只能认证：allowed_namespaces + allowed_service_account_names 绑定到该 Deployment 的 SA
# - 权限：8 个 project 的 viewer（只读）；无 clientSecret
locals {
  agent_identities = {
    "opencode-xieyucheng" = {
      namespace       = "opencode-xieyucheng"
      service_account = "opencode-xieyucheng-agent"
    }
  }
  agent_project_memberships = {
    for combo in setproduct(keys(infisical_project.managed), keys(local.agent_identities)) :
    "${combo[0]}/${combo[1]}" => { pslug = combo[0], akey = combo[1] }
  }
}

resource "infisical_identity" "agent" {
  for_each = local.agent_identities

  name   = each.key
  role   = "member"
  org_id = var.infisical_org_id
}

resource "infisical_identity_kubernetes_auth" "agent" {
  for_each = local.agent_identities

  identity_id                   = infisical_identity.agent[each.key].id
  kubernetes_host               = var.kubernetes_host
  kubernetes_ca_certificate     = var.kubernetes_ca_certificate
  token_reviewer_jwt_wo         = var.token_reviewer_jwt
  token_reviewer_jwt_wo_version = var.token_reviewer_jwt_version
  allowed_namespaces            = [each.value.namespace]
  allowed_service_account_names = [each.value.service_account]
  token_reviewer_mode           = "api"
  access_token_ttl              = 3600
  access_token_max_ttl          = 86400
}

resource "infisical_project_identity" "agent" {
  for_each = local.agent_project_memberships

  project_id     = infisical_project.managed[each.value.pslug].id
  identity_id    = infisical_identity.agent[each.value.akey].id
  adopt_existing = true
  roles          = [{ role_slug = "viewer" }]
}
