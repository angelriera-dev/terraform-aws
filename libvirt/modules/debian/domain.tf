
resource "libvirt_domain" "debian" {
  name   = "debian-vm"
  memory = 262144
  vcpu   = 1
  type   = "kvm"

  os = {
    type         = "hvm"
    type_arch    = "x86_64"
    type_machine = "q35"
    // boot_devices = ["hd"]
  }

  devices = {
    disks = [
      {
        device = "cdrom"
        source = {
          volume = {
            pool   = var.libvirt_pool
            volume = libvirt_volume.debian_seed_volume.name
          }
        }
        target = { dev = "sda", bus = "sata" }
      },
      {
        source = {
          volume = {
            pool   = var.libvirt_pool
            volume = libvirt_volume.debian_disk.name
          }
        }
        target = { dev = "vda", bus = "virtio" }
        driver = { type = "qcow2" }
      }
    ]

    interfaces = [
      {
        type  = "network"
        model = { type = "virtio" }
        source = {
          network = {
            network = var.libvirt_network
          }
        }
      },
    ]

    graphics = [
      //  {
      //    vnc = {
      //      auto_port = true
      //      listen    = "127.0.0.1"
      //    }
      //  }
      {
        spice = {
          auto_port = true
        }
      }
    ]
  }

  running = true
}


