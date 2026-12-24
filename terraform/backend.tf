# Terraform state 后端：华为云 OBS（S3 兼容），与 infra/iac/terraform/cloudflare 同一模式。
# state 不含密钥值（token_reviewer_jwt 走 write-only 属性，不进 plan/state）；凭据由 CI 注入，不入仓。
terraform {
  backend "s3" {
    bucket = "linkseek"
    key    = "iac/infisical/terraform.tfstate"
    region = "cn-north-9"
    endpoints = {
      s3 = "https://obs.cn-north-9.myhuaweicloud.com"
    }
    skip_credentials_validation = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_s3_checksum            = true
    use_path_style              = false
  }
}
