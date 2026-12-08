terraform {
  required_providers {
    libvirt = {
      source = "dmacvicar/libvirt"
    }
  }
}


variable "cloud_init_script" {
  type = string
}

variable "libvirt_pool" {
  type = string
}

variable "libvirt_network" {
  type = string
}
