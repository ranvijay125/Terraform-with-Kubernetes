# versions.tf + providers.tf + main.tf + outputs.tf — all in one file

terraform {
  required_version = ">= 1.3.0"

  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.35"
    }
  }
}

# ── Provider ──────────────────────────────────────────────
provider "kubernetes" {
  config_path    = "~/.kube/config"
  config_context = "my-cluster-context"  # run: kubectl config get-contexts
}

# ── Data Sources ──────────────────────────────────────────

# Fetch a single namespace by name
data "kubernetes_namespace_v1" "my_app" {
  metadata {
    name = "my-app"   # must already exist in your cluster
  }
}

# Fetch ALL namespaces at once
data "kubernetes_all_namespaces" "all" {}

# ── Locals (reusable derived values) ─────────────────────
locals {
  ns_name        = data.kubernetes_namespace_v1.my_app.metadata[0].name
  ns_labels      = data.kubernetes_namespace_v1.my_app.metadata[0].labels
  ns_annotations = data.kubernetes_namespace_v1.my_app.metadata[0].annotations
  ns_uid         = data.kubernetes_namespace_v1.my_app.metadata[0].uid
  all_ns_list    = data.kubernetes_all_namespaces.all.namespaces
}

# ── Outputs ───────────────────────────────────────────────
output "ns_name" {
  description = "Namespace name"
  value       = local.ns_name
}

output "ns_labels" {
  description = "Labels on the namespace"
  value       = local.ns_labels
}

output "ns_annotations" {
  description = "Annotations on the namespace"
  value       = local.ns_annotations
}

output "ns_uid" {
  description = "Kubernetes UID of the namespace"
  value       = local.ns_uid
}

output "all_namespaces" {
  description = "Every namespace in the cluster"
  value       = local.all_ns_list
}