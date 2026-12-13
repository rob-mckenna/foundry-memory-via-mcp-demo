output "handoff" {
  description = "Only nonsecret infrastructure and package-owner contract; not an MCP readiness verdict."
  value = {
    resource_group = { name = azurerm_resource_group.demo.name, id = azurerm_resource_group.demo.id, location = local.location }
    foundry = {
      name             = azapi_resource.foundry.name
      id               = azapi_resource.foundry.id
      project_name     = azapi_resource.project.name
      project_id       = azapi_resource.project.id
      project_endpoint = "https://${azapi_resource.foundry.name}.services.ai.azure.com/api/projects/${azapi_resource.project.name}"
      deployment_name  = azapi_resource.model.name
      model            = "gpt-4.1-mini"
      model_version    = "2025-04-14"
      sku              = "Standard"
      capacity         = 10
    }
    function = {
      name             = azapi_resource.function.name
      id               = azapi_resource.function.id
      endpoint         = "https://${azapi_resource.function.output.properties.defaultHostName}"
      principal_id     = azapi_resource.function.identity[0].principal_id
      runtime          = "python|3.12"
      routes           = ["/mcp/phase1", "/mcp/phase2", "/mcp/phase3"]
      required_headers = ["x-functions-key", "x-memory-scope-key"]
      package_ready    = false
    }
    storage = {
      name                 = azapi_resource.storage.name
      id                   = azapi_resource.storage.id
      blob_endpoint        = azapi_resource.storage.output.properties.primaryEndpoints.blob
      deployment_container = azapi_resource.package.name
      deployment_auth      = "SystemAssignedIdentity"
    }
    cosmos = {
      name                     = azapi_resource.cosmos.name
      id                       = azapi_resource.cosmos.id
      endpoint                 = azapi_resource.cosmos.output.properties.documentEndpoint
      database                 = azapi_resource.database.name
      database_id              = azapi_resource.database.id
      containers               = sort(tolist(local.containers))
      partition_key            = "/demoRunId"
      data_scope               = "${azapi_resource.cosmos.id}/dbs/${azapi_resource.database.name}"
      throughput_ru_per_second = 400
    }
    monitoring = { workspace_id = azapi_resource.workspace.id, insights_id = azapi_resource.insights.id, retention_days = 30, daily_cap_gb = 0.1 }
  }
}
