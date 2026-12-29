resource "azurerm_resource_group_policy_assignment" "locations" {
  name                 = "allowed-locations"
  resource_group_id    = azurerm_resource_group.prod.id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/e56962a6-4747-49cd-b67b-bf8b01975c4c"

  parameters = jsonencode({
    listOfAllowedLocations = { value = ["eastus"] }
  })
}

