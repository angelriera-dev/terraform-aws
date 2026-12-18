
resource "libvirt_cloudinit_disk" "debian_init" {
  name = "debian-vm-init"

  meta_data = yamlencode({
    instance-id    = "debian001"
    local-hostname = "debian-vm"
  })

  user_data = <<-EOF
    #cloud-config
    chpasswd:
      list: |
        root:password
      expire: false

    ssh_pwauth: true

    packages:
      - openssh-server

    timezone: UTC
  EOF

  network_config = <<-EOF
    version: 2
    ethernets:
      enp1s0:
        dhcp4: true
  EOF



  //user_data = yamlencode({
  //  hostname = "debian-vm"
  //  users = [
  //    {
  //      name   = "admin"
  //      groups = ["sudo"]
  //      shell  = "/bin/bash"
  //      sudo   = "ALL=(ALL) NOPASSWD:ALL"
  //      //lock_passwd         = true
  //      //ssh_authorized_keys = [local.ssh_public_key]
  //    }
  //  ]
  //  ssh_pwauth = false
  //  write_files = [
  //    {
  //      path        = "/usr/local/sbin/first-boot-network-check.sh"
  //      permissions = "0750"
  //      owner       = "root:root"
  //      // content     = file("${path.module}/scripts/first-boot-network-check.sh")
  //      content = var.cloud_init_script
  //    }
  //  ]
  //  runcmd = [["/usr/local/sbin/first-boot-network-check.sh"]]
  //})

  //network_config = yamlencode({
  //  version = 2
  //  ethernets = {
  //    enp1s0 = {
  //      dhcp4 = true
  //    }
  //  }
  //})
}



resource "libvirt_volume" "debian_seed_volume" {
  name   = "debian-cloudinit.iso"
  pool   = var.libvirt_pool
  target = { format = { type = "iso" } }

  create = {
    content = {
      url = libvirt_cloudinit_disk.debian_init.path
    }
  }
}



