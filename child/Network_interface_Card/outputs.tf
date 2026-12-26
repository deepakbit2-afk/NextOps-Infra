output "nic_ids" {
  value = { for k, v in azurerm_network_interface.nic_details : k => v.id }
}
