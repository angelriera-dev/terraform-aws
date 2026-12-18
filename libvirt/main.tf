# Terraform loads all *.tf files in this directory as one configuration.
# Resources are separated by responsibility: network.tf, volumes.tf,
# cloud_init.tf, domain.tf, and outputs.tf.





module "debian" {
  source            = "./modules/debian"
  count             = var.deploy_vm_debian != "" ? 1 : 0
  libvirt_pool      = libvirt_pool.default.name
  libvirt_network   = libvirt_network.NAT.name
  cloud_init_script = file("${path.module}/scripts/first-boot-network-check.sh")
}

module "alpine" {
  source = "./modules/alpine"
  count             = var.deploy_vm_alpine != "" ? 1 : 0
  libvirt_pool    = libvirt_pool.default.name
  libvirt_network = libvirt_network.NAT.name
}
