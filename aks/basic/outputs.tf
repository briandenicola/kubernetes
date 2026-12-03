output "AKS_RESOURCE_GROUP" {
  description = "Resource group containing the cluster"
  value       = module.cluster.AKS_RESOURCE_GROUP
  sensitive   = false
}

output "AKS_CLUSTER_NAME" {
  description = "AKS cluster name"
  value       = module.cluster.AKS_CLUSTER_NAME
  sensitive   = false
}

output "AKS_CLUSTER_ID" {
  description = "AKS resource ID"
  value       = module.cluster.AKS_CLUSTER_ID
  sensitive   = false
}

output "AKS_OIDC_ISSUER_URL" {
  description = "OIDC issuer for workload identity federation"
  value       = module.cluster.AKS_OIDC_ISSUER_URL
}