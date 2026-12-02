region          = "us-east-1"
access_key      = ""   # se toma de AWS_SHARED_CREDENTIALS_FILE
secret_key      = ""
s3_path_style   = true
skip_validation = true
endpoints       = null # AWS_ENDPOINT_URL lo maneja el provider v5+   

AWS_ENDPOINT_URL=https://127.0.0.1:9297
AWS_SHARED_CREDENTIALS_FILE="$HOME/.aws/emulator/9297/emulator_credentials"
AWS_CONFIG_FILE="$HOME/.aws/emulator/9297/config"
AWS_CA_BUNDLE="$HOME/.aws/emulator/9297/ca.pem"
AWS_EC2_METADATA_DISABLED=true
AWS_DISABLE_HOST_PREFIX_INJECTION=true
AWS_REGION=us-east-1
AWS_DEFAULT_REGION=us-east-1
