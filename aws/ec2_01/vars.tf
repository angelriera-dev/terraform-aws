

variable "pub_file" {
  type        = string
  description = " ~/.ssh/id_ed25519.pub"
  default     = "~/.ssh/id_ed25519.pub"
}



// prvider aws
variable "aws_endpoint" {
  type        = string
  description = "endpoint aws emulador"
  default     = "https://127.0.0.1:9297"


}


variable "aws_region" {

  type    = string
  default = "us-east-1"
}


