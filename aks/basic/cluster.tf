module "cluster" {
  source                             = "../modules/aks.v4"
  region                             = var.region
  authorized_ip_ranges               = local.authorized_ip_ranges
  resource_name                      = local.resource_name
  tags                               = var.tags
  kubernetes_version                 = null
  sdlc_environment                   = local.environment_type
  vm_sku                             = var.vm_size
  vm_os                              = "AzureLinux"
  os_disk_type                       = "Ephemeral"
  node_count                         = var.node_count
  zones                              = []
  enable_mesh                        = false
  sku_tier                           = "Free"
  enable_nat_gateway                 = false
  enable_advanced_networking         = false
  enable_container_insights          = var.enable_managed_offerings
  enable_monitor_metrics             = var.enable_managed_offerings
  enable_diagnostics                 = var.enable_managed_offerings
  enable_defender                    = false
  automatic_channel_upgrade          = "stable"
  node_os_channel_upgrade            = "NodeImage"
  msi_auth_for_monitoring_enabled    = true
  azurerm_log_analytics_workspace_id = var.enable_managed_offerings ? azurerm_log_analytics_workspace.this[0].id : null
}

resource "azurerm_role_assignment" "cluster_admin" {
  scope                = module.cluster.AKS_CLUSTER_ID
  role_definition_name = "Azure Kubernetes Service RBAC Cluster Admin"
  principal_id         = data.azurerm_client_config.current.object_id
}
