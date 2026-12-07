resource "libvirt_pool" "default" {
  name = "default"
  type = "dir"

  target = {
    path = "/var/lib/libvirt/images"
  }
}

resource "libvirt_volume" "debian_base" {
  name   = "debian-base.qcow2"
  pool   = libvirt_pool.default.name
  target = { format = { type = "qcow2" } }

  create = {
    content = {
      url = "https://cloud.debian.org/images/cloud/trixie/latest/debian-13-generic-amd64.qcow2"
    }
  }
}

resource "libvirt_volume" "debian_disk" {
  name     = "debian.qcow2"
  pool     = libvirt_pool.default.name
  capacity = 2147483648
  target   = { format = { type = "qcow2" } }

  backing_store = {
    path   = libvirt_volume.debian_base.path
    format = { type = "qcow2" }
  }
}

resource "libvirt_volume" "debian_seed_volume" {
  name   = "debian-cloudinit.iso"
  pool   = libvirt_pool.default.name
  target = { format = { type = "iso" } }

  create = {
    content = {
      url = libvirt_cloudinit_disk.debian_init.path
    }
  }
}




resource "libvirt_volume" "alpine_base" {
  name   = "alpine-3.22-base.qcow2"
  pool   = libvirt_pool.default.name
  target = { format = { type = "qcow2" } }
  create = {
    content = {
      url = "https://dl-cdn.alpinelinux.org/alpine/v3.22/releases/cloud/generic_alpine-3.22.2-x86_64-bios-cloudinit-r0.qcow2"
    }
  }
}

resource "libvirt_volume" "alpine_disk" {
  name     = "alpine-vm.qcow2"
  pool     = libvirt_pool.default.name
  capacity = 2147483648
  target   = { format = { type = "qcow2" } }
  backing_store = {
    path   = libvirt_volume.alpine_base.path
    format = { type = "qcow2" }
  }
}

resource "libvirt_volume" "alpine_seed_volume" {
  name = "alpine-cloudinit.iso"
  pool = libvirt_pool.default.name
  create = {
    content = {
      url = libvirt_cloudinit_disk.alpine_init.path
    }
  }
}
