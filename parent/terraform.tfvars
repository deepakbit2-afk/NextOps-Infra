resource_group_details = {
  "dev" = {
    name     = "dev"
    location = "japanwest"
  }
}

virtual_network_details = {
  "dev" = {
    name                = "dev-vnet"
    location            = "japanwest"
    resource_group_name = "dev"
    address_space       = ["10.0.0.0/16"]
  }
}

subnet_details = {
  "dev" = {
    name                 = "dev-subnet"
    resource_group_name  = "dev"
    virtual_network_name = "dev-vnet"
    address_prefixes     = ["10.0.1.0/24"]
  }
}

public_ip_details = {
  "dev" = {
    name                = "dev-pip"
    resource_group_name = "dev"
    location            = "japanwest"
    allocation_method   = "Static"
  }
}

nsg_details = {
  "dev" = {
    name                = "dev-nsg"
    location            = "japanwest"
    resource_group_name = "dev"
  }
}

nsg_rule_details = {
  "dev-ssh" = {
    name                        = "AllowSSH"
    priority                    = 100
    direction                   = "Inbound"
    access                      = "Allow"
    protocol                    = "Tcp"
    source_port_range           = "*"
    destination_port_range      = "22"
    source_address_prefix       = "*"
    destination_address_prefix  = "*"
    resource_group_name         = "dev"
    network_security_group_name = "dev-nsg"
  }
  "dev-http" = {
    name                        = "AllowHTTP"
    priority                    = 110
    direction                   = "Inbound"
    access                      = "Allow"
    protocol                    = "Tcp"
    source_port_range           = "*"
    destination_port_range      = "80"
    source_address_prefix       = "*"
    destination_address_prefix  = "*"
    resource_group_name         = "dev"
    network_security_group_name = "dev-nsg"
  }
}

nic_details = {
  "dev" = {
    name                = "dev-nic"
    location            = "japanwest"
    resource_group_name = "dev"
    ip_configuration = {
      name                          = "internal"
      private_ip_address_allocation = "Dynamic"
    }
  }
}

linux_vm_details = {
  "dev" = {
    name                            = "dev-linux-vm"
    resource_group_name             = "dev"
    location                        = "japanwest"
    size                            = "Standard_D2as_v6"
    admin_username                  = "azureuser"
    admin_password                  = "P@ssword1234!" # Replace before apply
    disable_password_authentication = false
    custom_data                     = <<-EOF
      #cloud-config
      package_update: true
      packages:
        - nginx
      runcmd:
        - systemctl enable nginx
        - systemctl start nginx
    EOF
    os_disk = {
      caching              = "ReadWrite"
      storage_account_type = "Standard_LRS"
    }
    source_image_reference = {
      publisher = "Canonical"
      offer     = "0001-com-ubuntu-server-jammy"
      sku       = "22_04-lts-gen2"
      version   = "latest"
    }
  }
}
