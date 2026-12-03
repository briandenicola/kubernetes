variable "region" {
  description = "Azure region to deploy to"
  default     = "southcentralus"
}

variable "authorized_ip_ranges" {
  description = "Authorized IP ranges for accessing the cluster"
  default     = null
}

variable "resource_name" {
  description = "The root value to use for naming resources"
}

variable "public_key_openssh" {
  description = "The public key to use for SSH access to the cluster"
  type        = string
  default     = null
}

variable "vm_sku" {
  description = "The value for the VM SKU"
  default     = "Standard_D4ads_v5"
}

variable "vm_os" {
  description = "The value for the VM OS"
  default     = "AzureLinux"
}

variable "sdlc_environment" {
  description = "The value for the sdlc environment"
}

variable "kubernetes_version" {
  description = "The version of Kubernetes to deploy"
  type        = string
  default     = null
}

variable "istio_version" {
  description = "The version of the managed Azure Service Mesh to deploy"
  type        = list(string)
  default     = ["asm-1-28"]
}

variable "automatic_channel_upgrade" {
  default     = "patch"
  description = "The value for the automatic channel upgrade"
}

variable "node_os_channel_upgrade" {
  default     = "NodeImage"
  description = "The value for the node OS channel upgrade"
}

variable "tags" {
  description = "Tags to apply for this resource"
}

variable "enable_mesh" {
  description = "Enable service mesh"
  default     = true
}

variable "enable_csi_drivers" {
  description = "Enable CSI drivers"
  default     = true
}

variable "node_labels" {
  description = "The labels to apply to the nodes"
  type        = map(string)
  default     = {}
}

variable "node_count" {
  description = "The node count for the default node pool"
  default     = 1
}

variable "zones" {
  description = "The zones to deploy the cluster to"
  type        = list(string)
  default     = ["1", "2", "3"]
}

variable "only_critical_addons_enabled" {
  description = "Enable only critical addons for default system pool"
  default     = false
}

variable "msi_auth_for_monitoring_enabled" {
  description = "Enable MSI auth for monitoring"
  default     = true
}

variable "azurerm_log_analytics_workspace_id" {
  description = "The resource id for the log analytics workspace"
  type        = string
  default     = null
}

variable "cni_plugin_mode" {
  description = "The CNI plugin mode to use"
  default     = "overlay"
}

variable "enable_addons" {
  description = "Deprecated compatibility input; upgrade settings and networking are now managed natively."
  default     = false
}

variable "network_policy_engine" {
  description = "The network policy engine to use"
  default     = "cilium"

}

variable "sku_tier" {
  description = "AKS control-plane tier"
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Free", "Standard", "Premium"], var.sku_tier)
    error_message = "sku_tier must be Free, Standard, or Premium."
  }
}

variable "os_disk_type" {
  description = "Node OS disk type; Ephemeral requires a VM with sufficient local storage."
  type        = string
  default     = "Managed"
}

variable "enable_nat_gateway" {
  description = "Use a dedicated NAT gateway; otherwise use Standard Load Balancer egress."
  type        = bool
  default     = true
}

variable "enable_advanced_networking" {
  description = "Enable paid Advanced Container Networking Services."
  type        = bool
  default     = true
}

variable "enable_container_insights" {
  description = "Enable Container Insights; requires a Log Analytics workspace."
  type        = bool
  default     = true
}

variable "enable_monitor_metrics" {
  description = "Enable the Managed Prometheus collection addon."
  type        = bool
  default     = true
}

variable "enable_diagnostics" {
  description = "Send control-plane diagnostics to Log Analytics."
  type        = bool
  default     = true
}

variable "enable_defender" {
  description = "Enable paid Defender for Containers integration."
  type        = bool
  default     = true
}
