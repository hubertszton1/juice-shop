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
  #checkov:skip=CKV_AZURE_139:Sieć prywatna i reguły IP wymagają warstwy Premium
  #checkov:skip=CKV_AZURE_163:Obraz skanuje Trivy przed publikacją (bramka B3)
  #checkov:skip=CKV_AZURE_164:Docker Content Trust wymaga warstwy Premium i jest wycofywany
  #checkov:skip=CKV_AZURE_165:Replikacja geograficzna wymaga warstwy Premium
  #checkov:skip=CKV_AZURE_166:Kwarantanna wymaga warstwy Premium; obraz skanuje bramka B3
  #checkov:skip=CKV_AZURE_167:Zasady przechowywania wymagają warstwy Premium
  #checkov:skip=CKV_AZURE_233:Nadmiarowość strefowa jest włączona domyślnie we wszystkich warstwach
  #checkov:skip=CKV_AZURE_237:Dedykowane punkty końcowe danych wymagają warstwy Premium

  name                = var.acr_name
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  sku                 = "Basic"
  admin_enabled       = false
  tags                = local.tags
}

# Osobny rejestr dla wariantu bazowego: role ACR obejmują cały rejestr.
resource "azurerm_container_registry" "baseline" {
  #checkov:skip=CKV_AZURE_139:Sieć prywatna i reguły IP wymagają warstwy Premium
  #checkov:skip=CKV_AZURE_163:Wariant bazowy celowo nie skanuje obrazów
  #checkov:skip=CKV_AZURE_164:Docker Content Trust wymaga warstwy Premium i jest wycofywany
  #checkov:skip=CKV_AZURE_165:Replikacja geograficzna wymaga warstwy Premium
  #checkov:skip=CKV_AZURE_166:Kwarantanna wymaga warstwy Premium; wariant bazowy nie skanuje obrazów
  #checkov:skip=CKV_AZURE_167:Zasady przechowywania wymagają warstwy Premium
  #checkov:skip=CKV_AZURE_233:Nadmiarowość strefowa jest włączona domyślnie we wszystkich warstwach
  #checkov:skip=CKV_AZURE_237:Dedykowane punkty końcowe danych wymagają warstwy Premium

  name                = var.acr_baseline_name
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  sku                 = "Basic"
  admin_enabled       = false
  tags                = local.tags
}
