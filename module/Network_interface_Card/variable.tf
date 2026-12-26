variable "nic_details" {
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    ip_configuration = object({
      name                          = string
      subnet_id                     = optional(string)
      private_ip_address_allocation = string
    })
  }))
}
