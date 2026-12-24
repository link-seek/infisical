provider "infisical" {
  host = var.infisical_host

  auth = {
    oidc = {
      identity_id = var.infisical_identity_id
    }
  }
}
