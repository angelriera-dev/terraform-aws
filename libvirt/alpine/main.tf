terraform {
  required_providers {
    libvirt = {
      source = "dmacvicar/libvirt"
    }
  }
}

provider "libvirt" {
  uri = "qemu:///system"
}

resource "libvirt_pool" "default" {
  name = "default"
  type = "dir"
  target = {
    path = "/var/lib/libvirt/images"
  }
}



resource "libvirt_network" "default" {
  name      = "default"
  autostart = true

  forward = {
    mode = "nat"
  }

  ips = [
    {
      address = "192.168.122.1"
      netmask = "255.255.255.0"
    }
  ]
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

resource "libvirt_cloudinit_disk" "alpine_seed" {
  name = "alpine-cloudinit"

  user_data = <<-EOF
    #cloud-config
    chpasswd:
      list: |
        root:password
      expire: false
    ssh_pwauth: true
    packages:
      - openssh-server
      - pciutils
    runcmd:
      - echo virtio_pci > /etc/modules-load.d/virtio.conf
      - echo virtio_net >> /etc/modules-load.d/virtio.conf
      - mkinitfs -f
    timezone: UTC
  EOF

  meta_data = <<-EOF
    instance-id: alpine-001
    local-hostname: alpine-vm
  EOF

  network_config = <<-EOF
    version: 2
    ethernets:
      eth0:
        dhcp4: true
  EOF
}

resource "libvirt_volume" "alpine_seed_volume" {
  name = "alpine-cloudinit.iso"
  pool = libvirt_pool.default.name
  create = {
    content = {
      url = libvirt_cloudinit_disk.alpine_seed.path
    }
  }
}

resource "libvirt_domain" "alpine" {
  name   = "alpine-vm"
  memory = 1048576
  vcpu   = 1
  type   = "kvm"

  os = {
    type         = "hvm"
    type_arch    = "x86_64"
    type_machine = "q35"
  }

  devices = {
    disks = [
      {
        source = {
          volume = {
            pool   = libvirt_pool.default.name
            volume = libvirt_volume.alpine_disk.name
          }
        }
        target = { dev = "vda", bus = "virtio" }
        driver = { type = "qcow2" }
      },
      {
        device = "cdrom"
        source = {
          volume = {
            pool   = libvirt_pool.default.name
            volume = libvirt_volume.alpine_seed_volume.name
          }
        }
        target = { dev = "sda", bus = "sata" }
      }
    ]

    interfaces = [
      {
        type  = "network"
        model = { type = "virtio" }
        source = {
          network = {
            network = libvirt_network.default.name
          }
        }
      }
    ]

    graphics = [
      {
        vnc = {
          auto_port = true
          listen    = "127.0.0.1"
        }
      }
    ]
  }

  running = true
}
