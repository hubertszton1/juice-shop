# Klucze mapy to nazwy środowisk GitHub.
locals {
  pipelines = {
    release = {
      registry_id = azurerm_container_registry.devsecops.id
      namespace   = "juice-shop"
    }
    baseline = {
      registry_id = azurerm_container_registry.baseline.id
      namespace   = "baseline"
    }
  }
}

resource "azurerm_user_assigned_identity" "pipeline" {
  for_each = local.pipelines

  name                = "id-mgr-${each.key}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags                = local.tags
}

resource "azurerm_federated_identity_credential" "pipeline" {
  for_each = local.pipelines

  name                      = "github-${each.key}"
  user_assigned_identity_id = azurerm_user_assigned_identity.pipeline[each.key].id
  issuer                    = "https://token.actions.githubusercontent.com"
  audience                  = ["api://AzureADTokenExchange"]
  subject                   = "${var.github_subject_prefix}:environment:${each.key}"
}

resource "azurerm_role_assignment" "pipeline_acr_push" {
  for_each = local.pipelines

  scope                            = each.value.registry_id
  role_definition_name             = "AcrPush"
  principal_id                     = azurerm_user_assigned_identity.pipeline[each.key].principal_id
  skip_service_principal_aad_check = true
}

resource "azurerm_role_assignment" "pipeline_aks_user" {
  for_each = local.pipelines

  scope                            = azurerm_kubernetes_cluster.main.id
  role_definition_name             = "Azure Kubernetes Service Cluster User Role"
  principal_id                     = azurerm_user_assigned_identity.pipeline[each.key].principal_id
  skip_service_principal_aad_check = true
}

resource "azurerm_role_assignment" "pipeline_aks_writer" {
  for_each = local.pipelines

  scope                            = "${azurerm_kubernetes_cluster.main.id}/namespaces/${each.value.namespace}"
  role_definition_name             = "Azure Kubernetes Service RBAC Writer"
  principal_id                     = azurerm_user_assigned_identity.pipeline[each.key].principal_id
  skip_service_principal_aad_check = true
}
