# Azure Terraform Infrastructure (Parent–Child Module Architecture)

This repository provisions an Azure environment using a **root (parent) module** that orchestrates **8 reusable child modules** under `./child/`, following a consistent `map(object({...}))` + `for_each` pattern.

---

## Project Structure

### Root (Parent) Module
- `provider.tf` — Configures the `hashicorp/azurerm` provider (`=5.0.0`).
- `main.tf` — Calls all 8 child modules and wires `module.network_interface_card.nic_ids` into `module.linux_virtual_machine`.
- `variable.tf` — Declares typed `map(object({...}))` input variables for each child module.
- `terraform.tfvars` — Provides `"dev"` environment values (including cloud-init `custom_data` to install/start Nginx and NSG rules for SSH/HTTP).

### Child Modules (`./child/`)
| Child Module | Azure Resource | Purpose |
|---|---|---|
| `child/resource_group` | `azurerm_resource_group` | Creates the Resource Group (`dev` in `eastus`). |
| `child/Virtual_Network` | `azurerm_virtual_network` | Creates the Virtual Network (`dev-vnet`, `10.0.0.0/16`). |
| `child/Subnet` | `azurerm_subnet` | Creates the Subnet (`dev-subnet`, `10.0.1.0/24`) inside `dev-vnet`. |
| `child/Public_IP` | `azurerm_public_ip` | Creates a Static Public IP (`dev-pip`). |
| `child/Network_Security_Group` | `azurerm_network_security_group` | Creates the Network Security Group (`dev-nsg`). |
| `child/Network_Security_Rules` | `azurerm_network_security_rule` | Creates Inbound rules: `AllowSSH` (port `22`) and `AllowHTTP` (port `80`). |
| `child/Network_interface_Card` | `azurerm_network_interface` | Creates the NIC (`dev-nic`) and exports `nic_ids` via `outputs.tf`. |
| `child/Linux_Virtual_Machine` | `azurerm_linux_virtual_machine` | Creates an Ubuntu 22.04 LTS VM (`dev-linux-vm`, `Standard_B1s`) and installs/starts Nginx on boot via base64-encoded `custom_data`. |

---

## Module Dependencies

1. **Implicit Terraform Dependency (Output-based):**
   - `linux_virtual_machine` → `network_interface_card`: Root `main.tf` passes `module.network_interface_card.nic_ids[k]` to `linux_vm_details`, ensuring the NIC is created before the VM.
2. **Configuration / Naming Dependencies (via `terraform.tfvars`):**
   - `Virtual_Network`, `Public_IP`, `Network_Security_Group`, `Network_interface_Card`, and `Linux_Virtual_Machine` all depend on the `dev` Resource Group (`resource_group_name = "dev"`).
   - `Subnet` depends on `Virtual_Network` (`virtual_network_name = "dev-vnet"`).
   - `Network_Security_Rules` depends on `Network_Security_Group` (`network_security_group_name = "dev-nsg"`).

---

## Prerequisites & Usage

1. Install **Terraform** and **Azure CLI**, then authenticate (`az login`).
2. Replace the placeholder `admin_password` in `terraform.tfvars` with a strong password before applying.
3. Run from the root directory:
   ```bash
   terraform init
   terraform validate
   terraform plan
   terraform apply
   ```
