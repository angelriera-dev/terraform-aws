variable "ssh_public_key_path" {
  description = "Path to the SSH public key to authorize for the Debian admin user."
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "MV" {
  type = string

  validation {
    condition     = contains(["1", "2", "3"], var.MV)
    error_message = "Elige una de las regiones permitidas: \n 1 : alpine \n 2 : debian \n 3 : ubuntu"
  }
  //default = 1
}

variable "deploy_vm_ubuntu" {
  type    = bool
  default = false
}
variable "deploy_vm_debian" {
  type    = bool
  default = false
}

variable "deploy_vm_alpine" {
  type    = bool
  default = false
}


locals {
  deploy_vm_ubuntu = var.MV == "3"
  deploy_vm_debian = var.MV == "2"
  deploy_vm_alpine = var.MV == "1"
}


locals {
  ssh_public_key = trimspace(file(pathexpand(var.ssh_public_key_path)))
}


