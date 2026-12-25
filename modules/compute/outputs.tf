output "aks_cluster_id" {
  value = azurerm_kubernetes_cluster.aks.id
}
output "aks_oidc_issuer_url" {
  value = azurerm_kubernetes_cluster.aks.oidc_issuer_url
}
output "acr_id" {
  value = azurerm_container_registry.acr.id
}