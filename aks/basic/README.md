# Basic AKS environment

Low-cost dev/demo cluster using the shared `../modules/aks.v4` module.
This refresh targets fresh deployments, not an in-place migration of old state.

## Defaults

- Free control plane with one shared system/workload pool: initially two
  `Standard_D4ads_v5` nodes, autoscaling between one and two.
- Azure Linux, ephemeral OS disks, Azure CNI Overlay with Cilium, and
  Standard Load Balancer egress instead of a dedicated NAT gateway.
- Public API restricted to your current public IPv4 and cluster egress.
  `0.0.0.0/32` is AKS's special value for load-balancer egress, not unrestricted access.
- Entra Azure RBAC, local accounts disabled, OIDC/workload identity,
  Azure Policy, and Key Vault CSI secret rotation. No Terraform-generated SSH key.
- Stable Kubernetes upgrades and NodeImage OS upgrades, with four-hour
  maintenance windows Friday/Saturday at 20:00 UTC-06:00, respectively.
  AKS chooses its recommended regional Kubernetes version at creation.
- Paid monitoring, Defender, Advanced Container Networking Services, and
  managed Grafana are not enabled by default.

The shared pool and Free tier are deliberate dev/demo compromises, not a
production availability baseline. AKS Standard (manual pools) keeps node sizing
and maximum cost explicit rather than using AKS Automatic.

## Run

Requires Terraform >= 1.7, Task v3, Azure CLI, and kubelogin. Sign in with an
identity allowed to create resources, register resource providers, and assign
Azure roles. Resource names are generated from `random_pet` and `random_id`.

```bash
az login
task validate
task test
task plan
task up
```

Tasks use your active Azure subscription and a Terraform workspace per region.
`task up` generates a fresh plan, asks for approval, applies it, then fetches
Entra-authenticated credentials. `task apply` omits credential retrieval.
`task plan` saves a preview; it does not deploy. The `tfplan` file and local
state may contain sensitive data; do not commit them.

```bash
task up REGION=southcentralus
task up COUNT=3
task up DEPLOY_PROMETHEUS=true
```

`REGION`, `SKU`, `COUNT`, `TAGS`, and `DEPLOY_PROMETHEUS` can be overridden.
Keep the same overrides on subsequent runs. Alternate VM sizes must support
127 GiB ephemeral OS disks and AKS system pools; B-series is rejected.
`COUNT` is the autoscaler maximum, not a fixed running node count.

Monitoring opt-in provisions Log Analytics (30-day retention, 1 GiB daily
ingestion cap), Container Insights, control-plane diagnostics, and Managed
Prometheus. It does not provision managed Grafana. The ingestion cap is not a
total spending limit. Disabling monitoring later removes its workspaces and data.

If your public IP changes, rerun `task apply` to refresh API authorization.
The deployment identity receives cluster-scoped AKS RBAC Cluster Admin.
Role propagation may take a few minutes after the first deployment.

```bash
task creds
kubectl get nodes
```

## Cleanup

```bash
task down
task down REGION=southcentralus
```

Destruction requires confirmation and only uses the selected workspace's
Terraform state. State and lockfiles are retained. Nothing directly edits or
deletes resources in the AKS-managed node resource group.

## Shared module compatibility

The module accepts AzureRM >= 4.81 and < 6; this environment selects AzureRM
5.x, with a minimum of 5.15. Other environments retain their own provider constraints and existing
NAT/monitoring/tier defaults. Older callers pinned to AzureRM 3.x must upgrade
before using this module. State moves preserve existing NAT and diagnostic
resource addresses when optional counts are introduced. Preview AzAPI patches
are replaced by native upgrade/networking settings.

## References

- [AzureRM AKS resource](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/kubernetes_cluster)
- [AzureRM 5 upgrade guide](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/guides/5.0-upgrade-guide)
- [AKS system pools](https://learn.microsoft.com/azure/aks/use-system-pools)
- [API authorized IP ranges](https://learn.microsoft.com/azure/aks/api-server-authorized-ip-ranges)
- [Azure CNI Overlay](https://learn.microsoft.com/azure/aks/azure-cni-overlay)
