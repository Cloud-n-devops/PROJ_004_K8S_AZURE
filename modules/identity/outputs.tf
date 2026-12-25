output "app_identity_client_id" { value = azurerm_user_assigned_identity.app.client_id }
# output "tenant_id"              { value = data.azurerm_client_config.current.tenant_id }
# output "subscription_id"        { value = data.azurerm_client_config.current.subscription_id }
output "github_action_identity_client_id" { value = azurerm_user_assigned_identity.github_actions.client_id }