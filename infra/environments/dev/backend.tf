terraform {
  backend "azurerm" {
    resource_group_name  = "rg-alz-tfstate-eastus"
    storage_account_name = "stalz3890fb8f"
    container_name       = "tfstate"
    key                  = "dev.tfstate"
    use_azuread_auth     = true
  }
}
