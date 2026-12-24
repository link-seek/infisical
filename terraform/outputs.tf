output "identity_ids" {
  description = "reader key -> project-scoped identity id（CI 写入各 ns 的 infisical-identity-<key> Secret）"
  value       = { for k, v in infisical_project_scoped_identity.reader : k => v.id }
}

output "readers" {
  description = "reader key -> namespace / Secret / ServiceAccount / identity 名"
  value = {
    for k, r in local.readers : k => {
      namespace       = r.namespace
      project_slug    = r.project_slug
      identity        = "infisical-reader-${k}"
      service_account = "infisical-reader-${k}"
      secret          = "infisical-identity-${k}"
    }
  }
}

output "agent_identity_ids" {
  description = "agent key -> Infisical identity id（写入对应 Deployment 的 INFISICAL_IDENTITY_ID）"
  value       = { for k, v in infisical_identity.agent : k => v.id }
}
