locals {
  # Immutable subject prefix: survives repo rename/transfer, blocks name-squatting
  gh_sub_prefix = "repo:${var.github_owner}@${var.github_owner_id}/${var.github_repo}@${var.github_repo_id}"
}

data "azurerm_client_config" "current" {}

################################Github identitySetup for OIDC federation with Azure AD (Entra) and AKS Workload Identity
# Github OIDC Federation for CI/CD (Optional but recommended for secure deployments without long-lived credentials)
# 1. The Identity GitHub will "wear"
resource "azurerm_user_assigned_identity" "github_actions" {
  name                = "id-github-actions-${var.project_name}"
  location            = var.location
  resource_group_name = var.resource_group_name
}

# 2. The Trust Relationship (The OIDC Link)
resource "azurerm_federated_identity_credential" "github_oidc" {
  name                      = "fed-github-main"
  user_assigned_identity_id = azurerm_user_assigned_identity.github_actions.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = "https://token.actions.githubusercontent.com"
  subject                   = "${local.gh_sub_prefix}:ref:refs/heads/main"
}

# Specofically for slot swap with env. variable production
resource "azurerm_federated_identity_credential" "github_oidc_production" {
  name                      = "fed-github-production"
  user_assigned_identity_id = azurerm_user_assigned_identity.github_actions.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = "https://token.actions.githubusercontent.com"
  subject                   = "${local.gh_sub_prefix}:environment:Production"
}

# 3. Grant the Identity "Contributor" access to the Resource Group
resource "azurerm_role_assignment" "github_acr_push" {
  scope                = var.acr_id
  role_definition_name = "AcrPush"
  principal_id         = azurerm_user_assigned_identity.github_actions.principal_id
}

# CI identity: fetch kubeconfig + deploy to the cluster through Entra (no admin cert)
resource "azurerm_role_assignment" "gha_aks_cluster_user" {
  scope                = var.aks_cluster_id
  role_definition_name = "Azure Kubernetes Service Cluster User Role"
  principal_id         = azurerm_user_assigned_identity.github_actions.principal_id
}
resource "azurerm_role_assignment" "gha_aks_rbac" {
  scope                = var.aks_cluster_id
  # Cluster Admin for now: the pipeline's helm upgrades of cert-manager / ingress-nginx /
  # kube-prometheus-stack create ClusterRoles, which "RBAC Writer" is not allowed to do.
  # Next hardening step: split into a platform pipeline (Cluster Admin) and an
  # app pipeline (RBAC Writer scoped to /namespaces/default).
  role_definition_name = "Azure Kubernetes Service RBAC Cluster Admin"
  principal_id         = azurerm_user_assigned_identity.github_actions.principal_id
}






# --- Identity for the Laravel pods (Workload Identity) ---
resource "azurerm_user_assigned_identity" "app" {
  name                = "id-gradestar-app"
  location            = var.location
  resource_group_name = var.resource_group_name
}

resource "azurerm_federated_identity_credential" "app" {
  name                      = "fed-aks-gradestar-sa"
  user_assigned_identity_id = azurerm_user_assigned_identity.app.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = var.aks_oidc_issuer_url
  subject                   = "system:serviceaccount:default:gradestar-sa" # exactly this namespace + service account
}

resource "azurerm_role_assignment" "app_kv_reader" {
  scope                = var.key_vault_id
  role_definition_name = "Key Vault Secrets User" # read-only, this vault only
  principal_id         = azurerm_user_assigned_identity.app.principal_id
}

# Human access: admin group can fetch kubeconfig and is cluster-admin via Azure RBAC
resource "azurerm_role_assignment" "aks_admins_cluster_user" {
  scope                = var.aks_cluster_id
  role_definition_name = "Azure Kubernetes Service Cluster User Role"
  principal_id         = var.aks_admin_group_object_id
}
resource "azurerm_role_assignment" "aks_admins_rbac_cluster_admin" {
  scope                = var.aks_cluster_id
  role_definition_name = "Azure Kubernetes Service RBAC Cluster Admin"
  principal_id         = var.aks_admin_group_object_id
}


