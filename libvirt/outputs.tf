//data "libvirt_domain_interface_addresses" "debian" {
//  domain = libvirt_domain.alpine.name
//  source = "lease"
//}
//
//locals {
//  vm_ipv4_addresses = flatten([
//    for interface in data.libvirt_domain_interface_addresses.alpine.interfaces : [
//      for address in interface.addrs : address.addr
//      if address.type == "ipv4"
//    ]
//  ])
//  vm_ipv4 = try(local.vm_ipv4_addresses[0], null)
//}
//
//output "vm_ip" {
//  description = "The DHCP-assigned IPv4 address, or null until the VM obtains a lease."
//  value       = local.vm_ipv4
//}
//
//output "ssh_connection" {
//  description = "SSH endpoint and command for the admin account."
//  value = {
//    host    = local.vm_ipv4
//    port    = 22
//    user    = "admin"
//    command = local.vm_ipv4 == null ? "IP pending: wait for the VM's DHCP lease, then rerun sudo terraform output ssh_connection" : "ssh admin@${local.vm_ipv4}"
//  }
//}
//
//output "vnc_connection" {
//  description = "VNC is bound to the host loopback and uses an automatically assigned display/port."
//  value = {
//    listen_address = "127.0.0.1"
//    port           = "dynamic"
//    find_display   = "sudo virsh vncdisplay debian-vm"
//    connect        = "Run vncviewer with the exact host:display returned by virsh on the libvirt host (for example, vncviewer 127.0.0.1:0)."
//  }
//}
