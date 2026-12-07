variable "ssh_public_key_path" {
  description = "Path to the SSH public key to authorize for the Debian admin user."
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

locals {
  ssh_public_key = trimspace(file(pathexpand(var.ssh_public_key_path)))
}

resource "libvirt_cloudinit_disk" "debian_init" {
  name = "debian-vm-init"

  meta_data = yamlencode({
    instance-id    = "debian001"
    local-hostname = "debian-vm"
  })

  user_data = yamlencode({
    hostname = "debian-vm"
    users = [
      {
        name   = "admin"
        groups = ["sudo"]
        shell  = "/bin/bash"
        sudo   = "ALL=(ALL) NOPASSWD:ALL"
        //lock_passwd         = true
        //ssh_authorized_keys = [local.ssh_public_key]
      }
    ]
    ssh_pwauth = false
    write_files = [
      {
        path        = "/usr/local/sbin/first-boot-network-check.sh"
        permissions = "0750"
        owner       = "root:root"
        content     = file("${path.module}/scripts/first-boot-network-check.sh")
      }
    ]
    runcmd = [["/usr/local/sbin/first-boot-network-check.sh"]]
  })

  network_config = yamlencode({
    version = 2
    ethernets = {
      wan = {
        match = { name = "en*" }
        dhcp4 = true
      }
    }
  })
}







resource "libvirt_cloudinit_disk" "alpine_init" {
  name = "alpine-cloudinit"

  #cloud-config
  user_data = yamlencode({
    users = [
      {
        name   = "admin"
        groups = ["sudo"]
        shell  = "/bin/bash"
        sudo   = "ALL=(ALL) NOPASSWD:ALL"
        //lock_passwd         = true
        //ssh_authorized_keys = [local.ssh_public_key]
      }
    ]
    ssh_pwauth = true
    packages = [
      "openssh-server",
      "pciutils",
    ]
    runcmd = [
      "printf 'virtio_pci\\nvirtio_blk\\nvirtio_net\\n' > /etc/modules-load.d/virtio.conf",
      "depmod -a",
      "modprobe virtio_pci",
      "modprobe virtio_blk",
      "modprobe virtio_net"
    ]

  })

  meta_data = yamlencode({
    instance-id    = "alpine-001"
    local-hostname = "alpine-vm"

  })

  network_config = yamlencode({
    version = 2
    ethernets = {
      eth0 = {
        dhcp4 = true
      }
    }
  })
}

