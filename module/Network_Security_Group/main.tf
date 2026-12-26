resource "azurerm_network_security_group" "nsg_details" {
  for_each            = var.nsg_details
  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
}
