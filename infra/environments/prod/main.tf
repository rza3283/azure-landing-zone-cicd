terraform {
  required_providers {
    azurerm = { source = "hashicorp/azurerm", version = "~> 5.16" }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

variable "subscription_id" { type = string }

resource "azurerm_resource_group" "prod" {
  name     = "rg-alz-prod-eastus"
  location = "eastus"
  tags = {
    environment = "prod"
    owner       = "Mamba IT Services"
    project     = "azure-landing-zone-cicd"
    cost_center = "portfolio-lab"
    managed_by  = "terraform"
  }
}

import {
  to = azurerm_resource_group.prod
  id = "/subscriptions/${var.subscription_id}/resourceGroups/rg-alz-prod-eastus"
}

module "network" {
  source              = "../../modules/networking"
  suffix              = "alz-prod-eastus"
  resource_group_name = azurerm_resource_group.prod.name
  location            = azurerm_resource_group.prod.location
  address_space       = "10.20.0.0/16"
  subnet_prefix       = "10.20.1.0/24"
  tags                = azurerm_resource_group.prod.tags
}
