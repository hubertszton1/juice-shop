# Subskrypcja: zmienna środowiskowa ARM_SUBSCRIPTION_ID, aby jej identyfikator nie trafił do publicznego repozytorium.
# Uwierzytelnianie: Azure CLI (az login); kod uruchamia lokalnie autor projektu.
provider "azurerm" {
  features {}

  # azurerm 5.x domyślnie nie rejestruje dostawców zasobów; lista obejmuje tylko dostawców używanych w tym kodzie.
  resource_providers_to_register = [
    "Microsoft.Compute",
    "Microsoft.ContainerRegistry",
    "Microsoft.ContainerService",
    "Microsoft.ManagedIdentity",
    "Microsoft.Network",
    "Microsoft.PolicyInsights",
  ]
}
