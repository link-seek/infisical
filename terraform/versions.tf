terraform {
  required_version = ">= 1.17.0"

  required_providers {
    infisical = {
      source  = "infisical/infisical"
      version = "~> 0.20"
    }
  }
}
