# 两个 GitHub OIDC CI 身份必须是 8 个 project 的 admin 成员（Infisical 的 project 列表/权限按 membership 过滤）。
# adopt_existing：现有实例的 membership 是 bootstrap 时 SQL 补齐的；新实例由 Terraform 在 project 创建后添加。
locals {
  ci_identity_ids = {
    infisical  = var.ci_identity_id_infisical
    talos-prod = var.ci_identity_id_talos
  }
  ci_project_memberships = {
    for combo in setproduct(keys(infisical_project.managed), keys(local.ci_identity_ids)) :
    "${combo[0]}/${combo[1]}" => { pslug = combo[0], cikey = combo[1] }
  }
}

resource "infisical_project_identity" "ci" {
  for_each = local.ci_project_memberships

  project_id     = infisical_project.managed[each.value.pslug].id
  identity_id    = local.ci_identity_ids[each.value.cikey]
  adopt_existing = true
  roles          = [{ role_slug = "admin" }]
}
