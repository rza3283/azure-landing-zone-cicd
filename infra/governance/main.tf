terraform {
  required_providers {
    azurerm = { source = "hashicorp/azurerm", version = "~> 5.16" }
  }
  backend "azurerm" {
    resource_group_name  = "rg-alz-tfstate-eastus"
    storage_account_name = "stalz3890fb8f"
    container_name       = "tfstate"
    key                  = "governance.tfstate"
    use_azuread_auth     = true
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

variable "subscription_id" { type = string }

resource "azurerm_policy_definition" "tags" {
  name         = "alz-required-tags"
  display_name = "Require environment and owner tags"
  policy_type  = "Custom"
  mode         = "Indexed"
  policy_rule  = file("${path.module}/../../policies/required-tags.json")
}

data "azurerm_resource_group" "env" {
  for_each = toset(["dev", "prod"])
  name     = "rg-alz-${each.key}-eastus"
}

resource "azurerm_resource_group_policy_assignment" "tags" {
  for_each             = data.azurerm_resource_group.env
  name                 = "required-tags"
  resource_group_id    = each.value.id
  policy_definition_id = azurerm_policy_definition.tags.id
}
