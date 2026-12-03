
AWS emulator

https://github.com/aws/aws-emulator




Con **AWS Emulator** no necesitas configurar endpoints por servicio: la variable `AWS_ENDPOINT_URL` enruta **todos** los servicios (426+) al mismo puerto. El provider de Terraform queda así:


```hcl
provider "aws" {
  region  = "us-east-1"
  insecure = true

  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  skip_region_validation      = true
}
```

Y simplemente usas los recursos `aws_*` normales. Aquí van ejemplos por categoría:

## Compute

```hcl
# EC2
resource "aws_instance" "web" {
  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t3.micro"
  tags = { Name = "web" }
}

# Lambda
resource "aws_lambda_function" "handler" {
  filename         = "lambda.zip"
  function_name    = "my-function"
  role             = aws_iam_role.lambda.arn
  handler          = "index.handler"
  runtime          = "python3.12"
  source_code_hash = filebase64sha256("lambda.zip")
}

# ECS
resource "aws_ecs_cluster" "cluster" {
  name = "my-cluster"
}

resource "aws_ecs_task_definition" "task" {
  family                   = "my-task"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = "256"
  memory                   = "512"

  container_definitions = jsonencode([
    {
      name  = "app"
      image = "nginx:latest"
    }
  ])
}

# EKS
resource "aws_eks_cluster" "cluster" {
  name = "my-eks"
  role_arn = aws_iam_role.eks.arn
}
```

## Storage
- https://docs.aws.amazon.com/AmazonS3/latest/userguide/Welcome.html


```hcl
# S3
resource "aws_s3_bucket" "data" {
  bucket = "my-data-bucket"
}

resource "aws_s3_bucket_versioning" "v" {
  bucket = aws_s3_bucket.data.id
  versioning_configuration { status = "Enabled" }
}

# EFS
resource "aws_efs_file_system" "fs" {
  creation_token = "my-efs"
}

# ECR
resource "aws_ecr_repository" "app" {
  name = "my-app"
}
```

## Database & Caching

```hcl
# DynamoDB
resource "aws_dynamodb_table" "users" {
  name         = "users"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }
}

# RDS
resource "aws_db_instance" "postgres" {
  identifier     = "my-db"
  engine         = "postgres"
  engine_version = "16.3"
  instance_class = "db.t3.micro"
  allocated_storage = 20
}

# ElastiCache
resource "aws_elasticache_replication_group" "redis" {
  replication_group_id       = "my-redis"
  description                = "Redis"
  node_type                  = "cache.t3.micro"
  num_cache_clusters         = 1
  engine                     = "redis"
}
```

## Messaging & Events

```hcl
# SQS
resource "aws_sqs_queue" "orders" {
  name                      = "orders"
  visibility_timeout_seconds = 30
}

# SNS
resource "aws_sns_topic" "alerts" {
  name = "alerts"
}

# EventBridge
resource "aws_cloudwatch_event_rule" "trigger" {
  name                = "my-rule"
  event_pattern = jsonencode({
    source = ["aws.s3"]
  })
}

# Kinesis
resource "aws_kinesis_stream" "events" {
  name          = "events"
  shard_count   = 2
}

# Step Functions
resource "aws_sfn_state_machine" "workflow" {
  name     = "my-workflow"
  role_arn = aws_iam_role.sfn.arn

  definition = jsonencode({
    StartAt = "Step1"
    States = {
      Step1 = {
        Type    = "Task"
        Resource = "arn:aws:states:::lambda:invoke"
        Parameters = {
          FunctionName = aws_lambda_function.handler.arn
          Payload      = {}
        }
        End = true
      }
    }
  })
}
```

## Networking

```hcl
# VPC
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "public" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
}

# ALB
resource "aws_lb" "alb" {
  name               = "my-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = [aws_subnet.public.id]
}

# Route 53
resource "aws_route53_zone" "corp" {
  name = "example.com"
}

# CloudFront
resource "aws_cloudfront_distribution" "cdn" {
  enabled = true
  default_cache_behavior {
    target_origin_id = "s3"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods = ["GET", "HEAD"]
    cached_methods = ["GET", "HEAD"]
  }
  origin {
    domain_name  = aws_s3_bucket.data.bucket_regional_domain_name
    origin_id    = "s3"
  }
  aliases = ["cdn.example.com"]
}
```

## Security & Identity

```hcl
# IAM
resource "aws_iam_role" "lambda" {
  name = "lambda-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action   = "sts:AssumeRole"
    }]
  })
}

# KMS
resource "aws_kms_key" "app" {
  description = "App key"
}

# Secrets Manager
resource "aws_secretsmanager_secret" "db" {
  name = "db-password"
}

# Cognito
resource "aws_cognito_user_pool" "app" {
  name = "my-app"
}

# WAF
resource "aws_wafv2_web_acl" "web" {
  name  = "my-waf"
  scope = "REGIONAL"
}
```

## Observability

```hcl
# CloudWatch Logs
resource "aws_cloudwatch_log_group" "app" {
  name              = "/app/production"
  retention_in_days = 30
}

# CloudWatch Alarms
resource "aws_cloudwatch_metric_alarm" "cpu" {
  alarm_name          = "high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 80
}
```

## CI/CD & Dev Tools

```hcl
# CodePipeline
resource "aws_codepipeline_pipeline" "deploy" {
  name     = "deploy"
  role_arn = aws_iam_role.pipeline.arn
  # ...
}

# CodeBuild
resource "aws_codebuild_project" "build" {
  name          = "my-build"
  service_role  = aws_iam_role.codebuild.arn
  build_timeout = 10
}

# CloudFormation
resource "aws_cloudformation_stack" "stack" {
  name = "my-stack"
  template_body = file("template.yaml")
}
```

## Puntos clave

| Aspecto | Detalle |
|---------|---------|
| **Endpoints** | Un solo `AWS_ENDPOINT_URL=https://127.0.0.1:9297` cubre todos los servicios. No necesitas bloque `endpoints {}` por servicio. |
| **Cobertura** | 426/435 servicios AWS tienen modelo en el emulador. Solo faltan `importexport` y `sdb`. |
| **Fidelidad** | No es 1:1. Algunas operaciones devuelven `501` o se comportan de forma simplificada. El `terraform apply` valida la **forma** de la petición, no cuotas ni capacidad real. |
| **Estado** | En memoria por defecto. Al detener el contenedor se pierde todo. |
| **Terraform** | Funciona con cualquier recurso `aws_*` del provider oficial. No hay un provider alternativo. |

## Script de arranque rápido

```bash
#!/usr/bin/env bash
set -euo pipefail

# 1. Levantar emulador
docker run -d --name aws-emu \
  -p 127.0.0.1:9297:9297 \
  -v "$HOME/.aws/emulator:/home/emulator/.aws/emulator" \
  -e EMULATOR_TELEMETRY=off \
  ghcr.io/aws/aws-emulator -a off

# 2. Esperar ready
until curl -sk https://127.0.0.1:9297 -o /dev/null 2>&1; do sleep 1; done

# 3. Variables
export AWS_ENDPOINT_URL=https://127.0.0.1:9297
export AWS_SHARED_CREDENTIALS_FILE="$HOME/.aws/emulator/9297/emulator_credentials"
export AWS_CONFIG_FILE="$HOME/.aws/emulator/9297/config"
export AWS_CA_BUNDLE="$HOME/.aws/emulator/9297/ca.pem"
export AWS_EC2_METADATA_DISABLED=true
export AWS_REGION=us-east-1

# 4. Terraform
terraform init -upgrade
terraform apply -auto-approve
```

Al terminar: `docker rm -f aws-emu && terraform destroy -auto-approve` (o simplemente `terraform destroy` antes de borrar el contenedor).

