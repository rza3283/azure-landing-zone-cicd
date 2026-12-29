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

resource "azurerm_virtual_network" "dev" {
  name                = "vnet-alz-dev-eastus"
  resource_group_name = azurerm_resource_group.dev.name
  location            = azurerm_resource_group.dev.location
  address_space       = ["10.10.0.0/16"]
  tags                = azurerm_resource_group.dev.tags
}

resource "azurerm_subnet" "dev" {
  name                 = "snet-workload-alz-dev-eastus"
  resource_group_name  = azurerm_resource_group.dev.name
  virtual_network_name = azurerm_virtual_network.dev.name
  address_prefixes     = ["10.10.1.0/24"]
}

resource "azurerm_network_security_group" "dev" {
  name                = "nsg-alz-dev-eastus"
  resource_group_name = azurerm_resource_group.dev.name
  location            = azurerm_resource_group.dev.location
  tags                = azurerm_resource_group.dev.tags

  security_rule {
    name                       = "DenyInternetInbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "dev" {
  subnet_id                 = azurerm_subnet.dev.id
  network_security_group_id = azurerm_network_security_group.dev.id
}
