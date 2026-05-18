terraform {
  required_version = ">= 1.0"
}

locals {
  pods = jsondecode(file("${path.module}/pods.json"))
}

output "pod_names" {
  value = [
    for p in local.pods.items :
    p.metadata.name
  ]
}

output "pod_phases" {
  value = {
    for p in local.pods.items :
    p.metadata.name => p.status.phase
  }
}

output "pod_ips" {
  value = {
    for p in local.pods.items :
    p.metadata.name => p.status.podIP
  }
}

output "running_pods" {
  value = [
    for p in local.pods.items :
    p.metadata.name
    if p.status.phase == "Running"
  ]
}
