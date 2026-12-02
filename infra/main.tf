locals {
  tags = {
    projekt      = "mgr-devsecops"
    zarzadzanie  = "terraform"
    repozytorium = "github.com/hubertszton1/juice-shop"
  }
}

resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.tags
}

resource "azurerm_container_registry" "devsecops" {
  name                = var.acr_name
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  sku                 = "Basic"
  admin_enabled       = false
  tags                = local.tags
}

# Osobny rejestr dla wariantu bazowego: role ACR obejmują cały rejestr.
resource "azurerm_container_registry" "baseline" {
  name                = var.acr_baseline_name
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  sku                 = "Basic"
  admin_enabled       = false
  tags                = local.tags
}
