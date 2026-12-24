variable "infisical_host" {
  description = "Infisical API 地址（CI 里是 kubectl port-forward 的 127.0.0.1:18080）"
  type        = string
  default     = "http://127.0.0.1:18080"
}

variable "infisical_client_id" {
  description = "ci-writer 的 Universal Auth clientId（GitHub environment secret）"
  type        = string
  sensitive   = true
}

variable "infisical_client_secret" {
  description = "ci-writer 的 Universal Auth clientSecret（GitHub environment secret）"
  type        = string
  sensitive   = true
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
