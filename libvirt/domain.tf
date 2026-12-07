
//resource "libvirt_domain" "debian" {
//  name   = "debian-vm"
//  memory = 262144
//  vcpu   = 1
//  type   = "kvm"
//
//  os = {
//    type         = "hvm"
//    type_arch    = "x86_64"
//    type_machine = "pc-q35-5.2" //"q35"
//  }
//
//  devices = {
//    disks = [
//      {
//        source = {
//          volume = {
//            pool   = libvirt_pool.default.name
//            volume = libvirt_volume.debian_disk.name
//          }
//        }
//        target = { dev = "vda", bus = "virtio" }
//        driver = { type = "qcow2" }
//      },
//      {
//        device = "cdrom"
//        source = {
//          volume = {
//            pool   = libvirt_pool.default.name
//            volume = libvirt_volume.debian_seed_volume.name
//          }
//        }
//        target = { dev = "sda", bus = "sata" }
//      }
//    ]
//
//    interfaces = [
//      {
//        type  = "network"
//        model = { type = "virtio" }
//        source = {
//          network = {
//            network = libvirt_network.NAT.name
//          }
//        }
//      },
//    ]
//
//    graphics = [
//      {
//        vnc = {
//          auto_port = true
//          listen    = "127.0.0.1"
//        }
//      }
//    ]
//  }
//
//  running = true
//}



resource "libvirt_domain" "alpine" {
  name   = "alpine-vm"
  memory = 131072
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
