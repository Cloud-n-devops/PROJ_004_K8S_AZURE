output "debug_tenant_id" {
  value = data.azurerm_client_config.current.tenant_id
}

output "debug_subscription_id" {
  value = data.azurerm_client_config.current.subscription_id
}

output "mysql_host_endpoint" {
  value       = module.db.mysql_host_endpoint
  description = "Inject this string directly into your central ConfigMap under DB_HOST"
}

output "mysql_random_db_password" {
  value     = module.security.random_db_password
  sensitive = true # Tells Terraform to hide it from standard terminal logs
}

# output "storage_account_name" {
#   value       = module.storage.storage_account_name
#   description = "Inject this into your Laravel .env under AZURE_STORAGE_NAME"
# }

output "app_identity_client_id" {
  value       = module.identity.app_identity_client_id
  description = "The client ID of the user-assigned managed identity created for the app (Pod workload identity)"
}
output "key_vault_name" {
  value       = module.security.key_vault_name
  description = "The name of the Key Vault created for the project"
}
output "github_action_identity_client_id" {
  value       = module.identity.github_action_identity_client_id
  description = "The client ID of the user-assigned managed identity created for GitHub Actions"
}
output "debug_tf_client_id" {
  value = data.azurerm_client_config.current.client_id
}

output "debug_tf_object_id" {
  value = data.azurerm_client_config.current.object_id
}
