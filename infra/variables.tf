variable "subscription_id" {
  description = "Explicit authorized subscription, supplied from Azure CLI; never stored in tracked tfvars."
  type        = string
}

locals {
  location       = "westus3"
  resource_group = "rg-pa-memory-demo-wus3"
  suffix         = substr(sha256("${var.subscription_id}:${local.resource_group}"), 0, 8)
  database       = "pa_memory"
  containers     = toset(["case_memories", "memory_history", "procedures"])
  tags = {
    workload     = "pa-memory-demo"
    environment  = "synthetic-demo"
    managed-by   = "terraform"
    teardown     = "scripts-teardown"
    review-after = "2026-12-14"
  }
  subscription_scope = "/subscriptions/${var.subscription_id}"
}
