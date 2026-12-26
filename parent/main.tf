module "resource_group" {
  source                 = "./child/resource_group"
  resource_group_details = var.resource_group_details
}

module "virtual_network_details" {
  source                  = "./child/Virtual_Network"
  virtual_network_details = var.virtual_network_details
}

module "subnet" {
  source         = "./child/Subnet"
  subnet_details = var.subnet_details
}

module "public_ip" {
  source            = "./child/Public_IP"
  public_ip_details = var.public_ip_details
}

module "network_security_group" {
  source      = "./child/Network_Security_Group"
  nsg_details = var.nsg_details
}

module "network_security_rules" {
  source           = "./child/Network_Security_Rules"
  nsg_rule_details = var.nsg_rule_details
}

module "network_interface_card" {
  source      = "./child/Network_interface_Card"
  nic_details = var.nic_details
}

module "linux_virtual_machine" {
  source = "./child/Linux_Virtual_Machine"
  linux_vm_details = {
    for k, v in var.linux_vm_details : k => merge(v, {
      network_interface_ids = coalesce(v.network_interface_ids, [module.network_interface_card.nic_ids[k]])
    })
  }
}