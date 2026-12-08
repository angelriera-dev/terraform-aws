terraform {
  required_providers {
    libvirt = {
      source = "dmacvicar/libvirt"
    }
  }
}

variable "libvirt_pool" {
  type = string
}

variable "libvirt_network" {
  type = string
}
