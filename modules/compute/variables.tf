# Root variables
variable "project_name" {
  type = string
}
variable "environment" {
  type = string
}
variable "resource_group_name" {
  type = string
}
variable "resource_group_id" {
  type = string
}
variable "location" {
  type = string
}

variable "aks_vm_size" {
  type = string
}
variable "aks_node_count" {
  type = string
}
variable "log_analytics_workspace_id" {
  type = string
}
variable "aks_admin_group_object_id" {
  type = string
}
variable "tenant_id" {
  type = string
}



