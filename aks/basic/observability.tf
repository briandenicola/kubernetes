resource "azurerm_log_analytics_workspace" "this" {
  count = var.enable_managed_offerings ? 1 : 0

  name                = "${local.resource_name}-logs"
  location            = var.region
  resource_group_name = module.cluster.AKS_RESOURCE_GROUP
  sku                 = "PerGB2018"
  retention_in_days   = 30
  daily_quota_gb      = 1
}

resource "azurerm_monitor_workspace" "this" {
  count = var.enable_managed_offerings ? 1 : 0

  name                = "${local.resource_name}-prometheus"
  location            = var.region
  resource_group_name = module.cluster.AKS_RESOURCE_GROUP
}

resource "azurerm_monitor_data_collection_rule" "prometheus" {
  count = var.enable_managed_offerings ? 1 : 0

  name                        = "${local.resource_name}-prometheus"
  location                    = var.region
  resource_group_name         = module.cluster.AKS_RESOURCE_GROUP
  kind                        = "Linux"
  data_collection_endpoint_id = azurerm_monitor_workspace.this[0].default_data_collection_endpoint_id

  destinations {
    monitor_account {
      monitor_account_id = azurerm_monitor_workspace.this[0].id
      name               = "prometheus"
    }
  }

  data_flow {
    destinations = ["prometheus"]
    streams      = ["Microsoft-PrometheusMetrics"]
  }

  data_sources {
    prometheus_forwarder {
      name    = "prometheus"
      streams = ["Microsoft-PrometheusMetrics"]
    }
  }
}

resource "azurerm_monitor_data_collection_rule" "container_insights" {
  count = var.enable_managed_offerings ? 1 : 0

  name                = "${local.resource_name}-container-insights"
  location            = var.region
  resource_group_name = module.cluster.AKS_RESOURCE_GROUP
  kind                = "Linux"

  destinations {
    log_analytics {
      workspace_resource_id = azurerm_log_analytics_workspace.this[0].id
      name                  = "logs"
    }
  }

  data_flow {
    destinations = ["logs"]
    streams      = ["Microsoft-ContainerInsights-Group-Default"]
  }

  data_sources {
    extension {
      name           = "container-insights"
      extension_name = "ContainerInsights"
      streams        = ["Microsoft-ContainerInsights-Group-Default"]
      extension_json = jsonencode({
        dataCollectionSettings = {
          interval               = "5m"
          namespaceFilteringMode = "Off"
          enableContainerLogV2   = true
        }
      })
    }
  }
}

resource "azurerm_monitor_data_collection_rule_association" "prometheus" {
  count = var.enable_managed_offerings ? 1 : 0

  name                    = "${local.resource_name}-prometheus"
  target_resource_id      = module.cluster.AKS_CLUSTER_ID
  data_collection_rule_id = azurerm_monitor_data_collection_rule.prometheus[0].id
}

resource "azurerm_monitor_data_collection_rule_association" "container_insights" {
  count = var.enable_managed_offerings ? 1 : 0

  name                    = "${local.resource_name}-container-insights"
  target_resource_id      = module.cluster.AKS_CLUSTER_ID
  data_collection_rule_id = azurerm_monitor_data_collection_rule.container_insights[0].id
}
