terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.30"
    }
  }
}

provider "kubernetes" {
  config_path = "~/.kube/config"
}

data "kubernetes_all_namespaces" "all" {}

output "namespaces" {
  value = data.kubernetes_all_namespaces.all.namespaces
}