resource "libvirt_network" "NAT" {
  name      = "NAT"
  autostart = true

  forward = {
    mode = "nat"
  }

  ips = [
    {
      address = "20.0.0.1"
      netmask = "255.255.255.0"
      dhcp = {
        ranges = [
          {
            start = "20.0.0.100"
            end   = "20.0.0.200"
          }
        ]
      }
    }
  ]
}



