resource "azurerm_resource_group" "dev" {
  name     = "rg-alz-dev-eastus"
  location = "eastus"

  tags = {
    project     = "azure-landing-zone-cicd"
    environment = "dev"
    managed_by  = "terraform"
    owner       = "Mamba IT Services"
    cost_center = "portfolio-lab"
  }
}

module "network" {
  source              = "../../modules/networking"
  suffix              = "alz-dev-eastus"
  resource_group_name = azurerm_resource_group.dev.name
  location            = azurerm_resource_group.dev.location
  address_space       = "10.10.0.0/16"
  subnet_prefix       = "10.10.1.0/24"
  tags                = azurerm_resource_group.dev.tags
}

moved {
  from = azurerm_virtual_network.dev
  to   = module.network.azurerm_virtual_network.this
}
moved {
  from = azurerm_subnet.dev
  to   = module.network.azurerm_subnet.this
}
moved {
  from = azurerm_network_security_group.dev
  to   = module.network.azurerm_network_security_group.this
}
moved {
  from = azurerm_subnet_network_security_group_association.dev
  to   = module.network.azurerm_subnet_network_security_group_association.this
}
