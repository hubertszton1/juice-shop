output "pipeline_client_ids" {
  description = "Identyfikatory klienta tożsamości potoków (AZURE_CLIENT_ID w środowiskach GitHub)."
  value       = { for k, v in azurerm_user_assigned_identity.pipeline : k => v.client_id }
}

output "acr_login_servers" {
  description = "Adresy logowania rejestrów obu wariantów."
  value = {
    release  = azurerm_container_registry.devsecops.login_server
    baseline = azurerm_container_registry.baseline.login_server
  }
}
