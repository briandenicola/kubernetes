mock_provider "azurerm" {
  mock_data "azurerm_client_config" {
    defaults = {
      tenant_id       = "00000000-0000-0000-0000-000000000001"
      object_id       = "00000000-0000-0000-0000-000000000002"
      subscription_id = "00000000-0000-0000-0000-000000000003"
    }
  }
}

mock_provider "http" {
  mock_data "http" {
    defaults = {
      response_body = "203.0.113.10\n"
      status_code   = 200
    }
  }
}

mock_provider "random" {}

run "basic_without_monitoring" {
  command = plan

  assert {
    condition     = length(azurerm_log_analytics_workspace.this) == 0 && length(azurerm_monitor_workspace.this) == 0
    error_message = "The basic environment must not provision paid monitoring by default."
  }

  assert {
    condition     = local.authorized_ip_ranges == ["203.0.113.10/32"]
    error_message = "API access must use the discovered public IPv4 address."
  }
}

run "basic_with_monitoring" {
  command = plan

  variables {
    enable_managed_offerings = true
  }

  assert {
    condition = (
      length(azurerm_log_analytics_workspace.this) == 1 &&
      length(azurerm_monitor_workspace.this) == 1 &&
      length(azurerm_monitor_data_collection_rule_association.prometheus) == 1 &&
      length(azurerm_monitor_data_collection_rule_association.container_insights) == 1
    )
    error_message = "Opt-in monitoring must provision both workspaces and connect both collection rules."
  }
}

run "reject_failed_ip_discovery" {
  command = plan

  override_data {
    target = data.http.myip
    values = {
      response_body = "Service unavailable"
      status_code   = 503
    }
  }

  expect_failures = [data.http.myip]
}

run "reject_burstable_system_pool" {
  command = plan

  variables {
    vm_size = "Standard_B4ms"
  }

  expect_failures = [var.vm_size]
}

run "reject_fractional_node_count" {
  command = plan

  variables {
    node_count = 1.5
  }

  expect_failures = [var.node_count]
}

run "module_low_cost" {
  command = plan

  module {
    source = "../modules/aks.v4"
  }

  variables {
    resource_name              = "test-basic"
    region                     = "canadacentral"
    tags                       = "Basic AKS Cluster"
    sdlc_environment           = "dev"
    node_count                 = 2
    zones                      = []
    authorized_ip_ranges       = ["203.0.113.10/32"]
    enable_mesh                = false
    sku_tier                   = "Free"
    enable_nat_gateway         = false
    enable_advanced_networking = false
    enable_container_insights  = false
    enable_monitor_metrics     = false
    enable_diagnostics         = false
    enable_defender            = false
    automatic_channel_upgrade  = "stable"
    node_os_channel_upgrade    = "NodeImage"
  }

  assert {
    condition     = length(coalesce(azurerm_kubernetes_cluster.this.default_node_pool[0].zones, [])) == 0
    error_message = "The basic pool must not request availability zones unsupported by its regional VM SKU."
  }

  assert {
    condition = (
      length(azurerm_nat_gateway.this) == 0 &&
      length(azurerm_public_ip.this) == 0 &&
      length(azurerm_public_ip_prefix.this) == 0 &&
      azurerm_kubernetes_cluster.this.network_profile[0].outbound_type == "loadBalancer"
    )
    error_message = "Low-cost mode must use load-balancer egress without paid NAT resources."
  }

  assert {
    condition = (
      length(azurerm_kubernetes_cluster.this.oms_agent) == 0 &&
      length(azurerm_kubernetes_cluster.this.monitor_metrics) == 0 &&
      length(azurerm_kubernetes_cluster.this.microsoft_defender) == 0 &&
      length(azurerm_kubernetes_cluster.this.network_profile[0].advanced_networking) == 0 &&
      length(azurerm_monitor_diagnostic_setting.aks) == 0
    )
    error_message = "Disabled monitoring and paid networking must not leave enabled addons."
  }

  assert {
    condition = (
      azurerm_kubernetes_cluster.this.local_account_disabled &&
      azurerm_kubernetes_cluster.this.workload_identity_enabled &&
      azurerm_kubernetes_cluster.this.azure_active_directory_role_based_access_control[0].azure_rbac_enabled &&
      azurerm_kubernetes_cluster.this.api_server_access_profile[0].authorized_ip_ranges == toset(["203.0.113.10/32", "0.0.0.0/32"])
    )
    error_message = "Entra RBAC, workload identity, and restricted API access must remain enabled."
  }

  assert {
    condition = (
      azurerm_kubernetes_cluster.this.automatic_upgrade_channel == "stable" &&
      azurerm_kubernetes_cluster.this.node_os_upgrade_channel == "NodeImage" &&
      length(azurerm_kubernetes_cluster.this.linux_profile) == 0
    )
    error_message = "Upgrade channel inputs must be honored without requiring SSH keys."
  }
}

run "module_existing_defaults" {
  command = plan

  module {
    source = "../modules/aks.v4"
  }

  variables {
    resource_name                      = "test-existing"
    region                             = "canadacentral"
    tags                               = "Existing AKS Cluster"
    sdlc_environment                   = "dev"
    authorized_ip_ranges               = ["203.0.113.10/32"]
    azurerm_log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/test/providers/Microsoft.OperationalInsights/workspaces/test"
  }

  assert {
    condition = (
      length(azurerm_nat_gateway.this) == 1 &&
      azurerm_kubernetes_cluster.this.sku_tier == "Standard" &&
      length(azurerm_kubernetes_cluster.this.oms_agent) == 1 &&
      length(azurerm_kubernetes_cluster.this.microsoft_defender) == 1 &&
      length(azurerm_monitor_diagnostic_setting.aks) == 1
    )
    error_message = "Existing module callers must retain NAT, Standard tier, and monitoring defaults."
  }
}

run "reject_missing_monitoring_workspace" {
  command = plan

  module {
    source = "../modules/aks.v4"
  }

  variables {
    resource_name        = "test-invalid"
    tags                 = "Invalid AKS Cluster"
    sdlc_environment     = "dev"
    authorized_ip_ranges = ["203.0.113.10/32"]
  }

  expect_failures = [azurerm_kubernetes_cluster.this]
}

run "reject_invalid_tier" {
  command = plan

  module {
    source = "../modules/aks.v4"
  }

  variables {
    resource_name                      = "test-invalid"
    tags                               = "Invalid AKS Cluster"
    sdlc_environment                   = "dev"
    authorized_ip_ranges               = ["203.0.113.10/32"]
    azurerm_log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/test/providers/Microsoft.OperationalInsights/workspaces/test"
    sku_tier                           = "Invalid"
  }

  expect_failures = [var.sku_tier]
}
