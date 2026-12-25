
data "azurerm_client_config" "current" {}

resource "random_string" "kv_suffix" {
  length  = 5
  upper   = false
  special = false
}

# --- Key Vault (RBAC mode, no access policies) ---
resource "azurerm_key_vault" "kv" {
  name                       = "kv-gradestar-${random_string.kv_suffix.result}" # globally unique, max 24 chars
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true   # on older azurerm 4.x use: enable_rbac_authorization = true
  purge_protection_enabled   = false  # lab only: lets terraform destroy fully remove it. Set true in real prod.
  soft_delete_retention_days = 7
}

resource "random_password" "mysql_admin_password" {
  length           = 24
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "random_bytes" "app_key" {
  length = 32
}

# Terraform's own identity may write secrets
resource "azurerm_role_assignment" "tf_kv_officer" {
  scope                = azurerm_key_vault.kv.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_key_vault_secret" "db_password" {
  name         = "database-password"
  value        = random_password.mysql_admin_password.result
  key_vault_id = azurerm_key_vault.kv.id
  depends_on   = [azurerm_role_assignment.tf_kv_officer]
}

resource "azurerm_key_vault_secret" "app_key" {
  name         = "app-key"
  value        = "base64:${random_bytes.app_key.base64}"
  key_vault_id = azurerm_key_vault.kv.id
  depends_on   = [azurerm_role_assignment.tf_kv_officer]
}