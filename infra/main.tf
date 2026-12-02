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

# Rejestr wariantu DevSecOps. Obrazy publikuje w nim wyłącznie potok wydania i tylko z niego
# zasada dozwolonych obrazów przyjmuje obrazy w przestrzeni juice-shop.
resource "azurerm_container_registry" "devsecops" {
  name                = var.acr_name
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  sku                 = "Basic"
  admin_enabled       = false
  tags                = local.tags
}

# Rejestr wariantu bazowego. Osobny, ponieważ role Azure RBAC rejestru obejmują wszystkie jego
# repozytoria; tożsamość potoku bazowego otrzyma prawo wypychania wyłącznie do tego rejestru.
resource "azurerm_container_registry" "baseline" {
  name                = var.acr_baseline_name
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  sku                 = "Basic"
  admin_enabled       = false
  tags                = local.tags
}
