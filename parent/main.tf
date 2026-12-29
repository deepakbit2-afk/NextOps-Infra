module "resource_group" {
  source                 = "../module/resource_group"
  resource_group_details = var.resource_group_details
}

module "virtual_network_details" {
  source                  = "../module/Virtual_Network"
  virtual_network_details = var.virtual_network_details
  depends_on              = [module.resource_group]
}

module "subnet" {
  source         = "../module/Subnet"
  subnet_details = var.subnet_details
  depends_on     = [module.resource_group, module.virtual_network_details]
}

module "public_ip" {
  source            = "../module/Public_IP"
  public_ip_details = var.public_ip_details
  depends_on        = [module.resource_group]
}

module "network_security_group" {
  source      = "../module/Network_Security_Group"
  nsg_details = var.nsg_details
  depends_on  = [module.resource_group]
}

module "network_security_rules" {
  source           = "../module/Network_Security_Rules"
  nsg_rule_details = var.nsg_rule_details
  depends_on       = [module.resource_group, module.network_security_group]
}

module "network_interface_card" {
  source = "../module/Network_interface_Card"
  nic_details = {
    for k, v in var.nic_details : k => merge(v, {
      ip_configuration = merge(v.ip_configuration, {
        subnet_id = coalesce(v.ip_configuration.subnet_id, module.subnet.subnet_ids[k])
      })
    })
  }
  depends_on = [module.resource_group, module.subnet]
}

module "linux_virtual_machine" {
  source = "../module/Linux_Virtual_Machine"
  linux_vm_details = {
    for k, v in var.linux_vm_details : k => merge(v, {
      network_interface_ids = coalesce(v.network_interface_ids, [module.network_interface_card.nic_ids[k]])
    })
  }
  depends_on = [module.resource_group, module.network_interface_card]
}
