resource "azurerm_resource_group" "resource_group_details" {
  for_each = var.resource_group_details
  name     = each.value.name
  location = each.value.location
}

/*
resource "azurerm_resource_group" "resource_group_details" {
  name     = var.resource_group_details.name
  location = var.resource_group_details.location
}
*/