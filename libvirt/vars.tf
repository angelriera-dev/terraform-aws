variable "ssh_public_key_path" {
  description = "Path to the SSH public key to authorize for the Debian admin user."
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

locals {
  ssh_public_key = trimspace(file(pathexpand(var.ssh_public_key_path)))
}


variable "deploy_vm_ubuntu" {
  type    = bool
  default = false
}
variable "deploy_vm_debian" {
  type    = bool
  default = true
}

variable "deploy_vm_alpine" {
  type    = bool
  default = false
}
