variable "infisical_host" {
  description = "Infisical API 地址（CI 里是 kubectl port-forward 的 127.0.0.1:18080）"
  type        = string
  default     = "http://127.0.0.1:18080"
}

variable "infisical_identity_id" {
  description = "GitHub OIDC CI 身份的 identityId（environment variable INFISICAL_OIDC_IDENTITY_ID；JWT 走 INFISICAL_AUTH_JWT）"
  type        = string
}

variable "kubernetes_host" {
  description = "Infisical 调 TokenReview 用的 kube-apiserver 地址（集群内地址）"
  type        = string
  default     = "https://kubernetes.default.svc"
}

variable "kubernetes_ca_certificate" {
  description = "kube-apiserver CA（PEM）"
  type        = string
}

variable "token_reviewer_jwt" {
  description = "token reviewer SA（infisical/infisical-token-reviewer）的 token；write-only，不落 state"
  type        = string
  sensitive   = true
}

variable "token_reviewer_jwt_version" {
  description = "轮换 token_reviewer_jwt 时 +1（write-only 值变化靠它触发更新）"
  type        = number
  default     = 1
}

variable "ci_identity_id_infisical" {
  description = "CI 身份 github-ci-infisical 的 identityId"
  type        = string
}

variable "ci_identity_id_talos" {
  description = "CI 身份 github-ci-talos-prod 的 identityId"
  type        = string
}

variable "infisical_org_id" {
  description = "Infisical organization id（identity 归属）"
  type        = string
  default     = "00f3b450-bc2a-432c-8ef8-db1f70e6dcdf"
}
