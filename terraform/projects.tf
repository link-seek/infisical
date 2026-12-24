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

# 一次性 import 块：apply 后移除（新实例不存在这些 ID）
import {
  to = infisical_project.managed["platform-cognee"]
  id = "f373e96a-21fa-4b36-945e-d432d618f9aa"
}
import {
  to = infisical_project.managed["platform-cognee-broker"]
  id = "9d7a370b-ecfb-4839-86f0-51dcb3aef80c"
}
import {
  to = infisical_project.managed["platform-go-proxy"]
  id = "98258474-8fc0-4da1-93c4-1547647922a0"
}
import {
  to = infisical_project.managed["platform-opencode-boss-test"]
  id = "af59cc3d-8dd7-4779-8674-757335acc399"
}
import {
  to = infisical_project.managed["platform-opencode-team"]
  id = "0c66ee91-b8ba-48ab-a212-6b7ead532dfb"
}
import {
  to = infisical_project.managed["platform-opencode-tunnel"]
  id = "0b3fcdae-8e89-4568-9c95-f88e3ceebf75"
}
import {
  to = infisical_project.managed["platform-opencode-xieyucheng"]
  id = "b811b5b4-c7e4-4962-84a8-8e146a49fd53"
}
import {
  to = infisical_project.managed["platform-opencode-yingxin"]
  id = "ba104e31-0ac5-4d40-9911-9ec31187925b"
}
