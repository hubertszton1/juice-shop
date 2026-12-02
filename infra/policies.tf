locals {
  # Lista zastępuje domyślną, więc powtarza jej cztery przestrzenie systemowe i dodaje baseline.
  policy_excluded_namespaces = ["kube-system", "gatekeeper-system", "azure-arc", "azure-extensions-usage-system", "baseline"]
}

resource "azurerm_resource_group_policy_assignment" "pod_security" {
  name                 = "mgr-pss-restricted"
  display_name         = "Pod Security Restricted (odmowa)"
  resource_group_id    = azurerm_resource_group.main.id
  policy_definition_id = "/providers/Microsoft.Authorization/policySetDefinitions/42b8ef37-b724-4e24-bbc8-7a7708edfe00"

  parameters = jsonencode({
    effect                   = { value = "Deny" }
    excludedNamespaces       = { value = local.policy_excluded_namespaces }
    allowedCapabilities      = { value = ["NET_BIND_SERVICE"] }
    requiredDropCapabilities = { value = ["ALL"] }
  })
}

resource "azurerm_resource_group_policy_assignment" "allowed_images" {
  name                 = "mgr-allowed-images"
  display_name         = "Dozwolone obrazy z rejestru projektu (odmowa)"
  resource_group_id    = azurerm_resource_group.main.id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/febd0533-8e55-448f-b837-bd0e06f16469"

  parameters = jsonencode({
    effect                      = { value = "Deny" }
    excludedNamespaces          = { value = local.policy_excluded_namespaces }
    allowedContainerImagesRegex = { value = "^${lower(var.acr_name)}\\.azurecr\\.io/juice-shop@sha256:[a-f0-9]{64}$" }
  })
}
