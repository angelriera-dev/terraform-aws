
provider "aws" {
  region  = "us-east-1"
  insecure = true  # certificado auto-firmado del emulador

  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  skip_region_validation      = true

  endpoints {
    ec2        = "https://127.0.0.1:9297"
    s3         = "https://127.0.0.1:9297"
    iam        = "https://127.0.0.1:9297"
    sts        = "https://127.0.0.1:9297"
    cloudwatch = "https://127.0.0.1:9297"
    logs       = "https://127.0.0.1:9297"
    events     = "https://127.0.0.1:9297"
    sns        = "https://127.0.0.1:9297"
    lambda     = "https://127.0.0.1:9297"
  }
}


# 
# provider "aws" {
#   region                      = var.region
#   access_key                  = var.access_key
#   secret_key                  = var.secret_key
#   s3_use_path_style           = var.s3_path_style
#   skip_credentials_validation = var.skip_validation
#   skip_metadata_api_check     = var.skip_validation
#   skip_requesting_account_id  = var.skip_validation
#   endpoints                   = var.endpoints
#   # Para AWS Emulator (cert auto-firmado):
#   # s3_key_id, s3_secret, etc. → no; se usa AWS_ENDPOINT_URL + CA
# }
