
resource "libvirt_volume" "debian_cloud_base" {
  name   = "debian_cloud_base.qcow2"
  pool   = var.libvirt_pool
  target = { format = { type = "qcow2" } }

  create = {
    content = {
      url = "https://cloud.debian.org/images/cloud/trixie/latest/debian-13-generic-amd64.qcow2"
      // url = "https://cdimage.debian.org/debian-cd/current/amd64/iso-cd/debian-13.8.0-amd64-netinst.iso"
    }
  }
}


resource "libvirt_volume" "debian_base" {
  name   = "debian-base.qcow2"
  pool   = var.libvirt_pool
  target = { format = { type = "qcow2" } }

  create = {
    content = {
      url = "https://cloud.debian.org/images/cloud/trixie/latest/debian-13-generic-amd64.qcow2"
    }
  }
}






resource "libvirt_volume" "debian_disk" {
  name     = "debian.qcow2"
  pool     = var.libvirt_pool
  capacity = 2147483648
  target   = { format = { type = "qcow2" } }

  backing_store = {
    path   = libvirt_volume.debian_base.path
    format = { type = "qcow2" }
  }
}


