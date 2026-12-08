

resource "libvirt_volume" "alpine_base" {
  name   = "alpine-3.22-base.qcow2"
  pool   = var.libvirt_pool
  target = { format = { type = "qcow2" } }
  create = {
    content = {
      url = "https://dl-cdn.alpinelinux.org/alpine/v3.22/releases/cloud/generic_alpine-3.22.2-x86_64-bios-cloudinit-r0.qcow2"
    }
  }
}

resource "libvirt_volume" "alpine_disk" {
  name     = "alpine-vm.qcow2"
  pool     = var.libvirt_pool
  capacity = 2147483648
  target   = { format = { type = "qcow2" } }
  backing_store = {
    path   = libvirt_volume.alpine_base.path
    format = { type = "qcow2" }
  }
}

resource "libvirt_volume" "alpine_seed_volume" {
  name = "alpine-cloudinit.iso"
  pool = var.libvirt_pool
  create = {
    content = {
      url = libvirt_cloudinit_disk.alpine_init.path
    }
  }
}
