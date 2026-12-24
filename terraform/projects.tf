# 8 个 project 由 Terraform 管理（import 自现有实例；新实例 apply 时自动创建）。
locals {
  project_slugs = toset([for r in values(local.readers) : r.project_slug])
}

resource "infisical_project" "managed" {
  for_each = local.project_slugs

  name = each.key
  slug = each.key
  type = "secret-manager"
}
