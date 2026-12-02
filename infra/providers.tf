# Subskrypcja z ARM_SUBSCRIPTION_ID, logowanie przez Azure CLI.
provider "azurerm" {
  features {}

  resource_providers_to_register = [
    "Microsoft.Compute",
    "Microsoft.ContainerRegistry",
    "Microsoft.ContainerService",
    "Microsoft.ManagedIdentity",
    "Microsoft.Network",
    "Microsoft.PolicyInsights",
  ]
}
