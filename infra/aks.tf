data "azurerm_client_config" "current" {}

resource "azurerm_kubernetes_cluster" "main" {
  #checkov:skip=CKV_AZURE_4:Monitorowanie w Log Analytics poza zakresem badania
  #checkov:skip=CKV_AZURE_6:Maszyny GitHub nie mają stałych adresów IP
  #checkov:skip=CKV_AZURE_115:Klaster prywatny byłby niedostępny dla maszyn GitHub
  #checkov:skip=CKV_AZURE_117:Klucze klienta w Key Vault poza zakresem badania
  #checkov:skip=CKV_AZURE_170:Gwarantowana dostępność (warstwa płatna) zbędna w badaniu
  #checkov:skip=CKV_AZURE_171:Wersja przypięta na czas badania, bez automatycznych aktualizacji
  #checkov:skip=CKV_AZURE_172:Sterownik Secrets Store CSI nie jest używany
  #checkov:skip=CKV_AZURE_226:D2as_v5 nie obsługuje dysków efemerycznych
  #checkov:skip=CKV_AZURE_227:Dyski zarządzane są szyfrowane domyślnie; szyfrowanie na hoście poza zakresem
  #checkov:skip=CKV_AZURE_232:Jedna pula węzłów dla podów systemowych i aplikacji

  name                    = var.aks_name
  location                = azurerm_resource_group.main.location
  resource_group_name     = azurerm_resource_group.main.name
  dns_prefix              = var.aks_name
  kubernetes_version      = var.kubernetes_version
  sku_tier                = "Free"
  local_account_disabled  = true
  azure_policy_enabled    = true
  node_os_upgrade_channel = "None"
  tags                    = local.tags

  default_node_pool {
    name                 = "system"
    vm_size              = var.node_vm_size
    node_count           = var.node_count
    max_pods             = 250
    orchestrator_version = var.kubernetes_version

    upgrade_settings {
      max_surge = "10%"
    }
  }

  identity {
    type = "SystemAssigned"
  }

  azure_active_directory_role_based_access_control {
    azure_rbac_enabled = true
    tenant_id          = data.azurerm_client_config.current.tenant_id
  }

  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    network_data_plane  = "cilium"
    network_policy      = "cilium"
  }

  node_provisioning_profile {
    mode = "Manual"
  }
}

resource "azurerm_role_assignment" "kubelet_acr_devsecops" {
  scope                            = azurerm_container_registry.devsecops.id
  role_definition_name             = "AcrPull"
  principal_id                     = azurerm_kubernetes_cluster.main.kubelet_identity[0].object_id
  skip_service_principal_aad_check = true
}

resource "azurerm_role_assignment" "kubelet_acr_baseline" {
  scope                            = azurerm_container_registry.baseline.id
  role_definition_name             = "AcrPull"
  principal_id                     = azurerm_kubernetes_cluster.main.kubelet_identity[0].object_id
  skip_service_principal_aad_check = true
}

resource "azurerm_role_assignment" "author_cluster_admin" {
  scope                = azurerm_kubernetes_cluster.main.id
  role_definition_name = "Azure Kubernetes Service RBAC Cluster Admin"
  principal_id         = data.azurerm_client_config.current.object_id
}
