variable "region" {
  description = "Azure region to deploy to"
  type        = string
  default     = "canadacentral"
}

variable "vm_size" {
  description = "The SKU for the default node pool"
  type        = string
  default     = "Standard_D4ads_v5"

  validation {
    condition     = !startswith(lower(var.vm_size), "standard_b")
    error_message = "B-series VMs are not supported for AKS system pools."
  }
}

variable "node_count" {
  description = "Maximum system pool nodes; the autoscaler can scale down to one."
  type        = number
  default     = 2

  validation {
    condition     = var.node_count >= 1 && var.node_count <= 1000 && floor(var.node_count) == var.node_count
    error_message = "node_count must be an integer between 1 and 1000."
  }
}

variable "tags" {
  description = "Application tag applied to the environment"
  type        = string
  default     = "Basic AKS Cluster"
}

variable "enable_managed_offerings" {
  description = "Enable paid Container Insights, control-plane logs, and Managed Prometheus (no Grafana)."
  type        = bool
  default     = false
}