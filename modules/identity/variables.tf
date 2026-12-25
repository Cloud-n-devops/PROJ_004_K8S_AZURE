# Global Variables
variable "resource_group_name" {
  type = string
}
# variable "resource_group_id" {
#   type = string
# }
variable "location" {
  type = string
}

variable "project_name" {
  type = string
}
variable "environment" {
  type = string
}
variable "aks_oidc_issuer_url" {
  type = string
}
variable "aks_cluster_id" {
  type = string
}
variable "aks_admin_group_object_id" {
  type = string
}
variable "acr_id" {
  type = string
}

variable "key_vault_id"    { type = string }

variable "github_owner"    { type = string }
variable "github_owner_id" { type = string }
variable "github_repo"     { type = string }
variable "github_repo_id"  { type = string }