


provider "aws" {
  region   = var.aws_region
  insecure = true # certificado auto-firmado del emulador

  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  skip_region_validation      = true

  endpoints {
    ec2        = var.aws_endpoint
    s3         = var.aws_endpoint
    iam        = var.aws_endpoint
    sts        = var.aws_endpoint
    cloudwatch = var.aws_endpoint
    logs       = var.aws_endpoint
    events     = var.aws_endpoint
    sns        = var.aws_endpoint
    lambda     = var.aws_endpoint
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
