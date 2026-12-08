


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

