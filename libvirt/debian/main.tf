

resource "libvirt_pool" "default" {
  name = "default"
  type = "dir"
  target = {
    path = "/var/lib/libvirt/images"
  }
}



resource "libvirt_network" "NAT" {
  name      = "red NAT"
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

resource "libvirt_volume" "disk" {
  name     = "debian.qcow2"
  pool     = libvirt_pool.default.name
  capacity = 2147483648
  target   = { format = { type = "qcow2" } }
  backing_store = {
    path   = libvirt_volume.debian_base.path
    format = { type = "qcow2" }
  }
} 



/// SEED CONFIG
resource "libvirt_cloudinit_disk" "init" {
  name   = "myvm-init.iso"

  meta_data = <<-EOF
    instance-id: debian001
    local-hostname: debian-vm
  EOF

  user_data = <<-EOF
    #cloud-config
    hostname: myvm
    users:
      - name: admin
        sudo: ALL=(ALL) NOPASSWD:ALL
        ssh_authorized_keys:
          - $(cat ~/.ssh/id_ed25519.pub)
  EOF
  network_config = <<-EOF
    version: 2
    ethernets:
      eth0:
        dhcp4: true
  EOF
}

resource "libvirt_volume" "seed_volume" {
  name = "alpine-cloudinit.iso"
  pool = libvirt_pool.default.name
  create = {
    content = {
      url = libvirt_cloudinit_disk.init.path
    }
  }
}



resource "libvirt_domain" "debian" {
  name   = "debian-vm"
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
            volume = libvirt_volume.disk.name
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
            volume = libvirt_volume.seed_volume.name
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
            network = libvirt_network.NAT.name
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

output "vm_ip" {
  value = libvirt_domain.debian.devices.interfaces
}
