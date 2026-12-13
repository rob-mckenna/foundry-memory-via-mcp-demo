locals {
  storage_roles = {
    # Required identity-based host storage role; also covers deployment blobs.
    blob_owner = "b7e6dc6d-f1e8-4753-8033-0f276bb0955b"
  }
  project_roles = {
    foundry_user    = "53ca6127-db72-4b80-b1b0-d745d6d5456d"
    project_manager = "eadc314b-1a2d-4efa-be10-5d325db5065e"
  }
}

resource "azapi_resource" "storage_roles" {
  for_each  = local.storage_roles
  type      = "Microsoft.Authorization/roleAssignments@2022-04-01"
  name      = uuidv5("url", "${azapi_resource.storage.id}:${azapi_resource.function.identity[0].principal_id}:${each.value}")
  parent_id = azapi_resource.storage.id
  body = {
    properties = {
      principalId      = azapi_resource.function.identity[0].principal_id
      principalType    = "ServicePrincipal"
      roleDefinitionId = "${local.subscription_scope}/providers/Microsoft.Authorization/roleDefinitions/${each.value}"
    }
  }
  response_export_values = []
}

resource "azapi_resource" "metrics_role" {
  type      = "Microsoft.Authorization/roleAssignments@2022-04-01"
  name      = uuidv5("url", "${azapi_resource.insights.id}:${azapi_resource.function.identity[0].principal_id}:metrics")
  parent_id = azapi_resource.insights.id
  body = {
    properties = {
      principalId      = azapi_resource.function.identity[0].principal_id
      principalType    = "ServicePrincipal"
      roleDefinitionId = "${local.subscription_scope}/providers/Microsoft.Authorization/roleDefinitions/3913510d-42f4-4e42-8a64-420c390055eb"
    }
  }
  response_export_values = []
}

resource "azapi_resource" "cosmos_data_role" {
  type      = "Microsoft.DocumentDB/databaseAccounts/sqlRoleAssignments@2026-03-15"
  name      = uuidv5("url", "${azapi_resource.database.id}:${azapi_resource.function.identity[0].principal_id}:data-contributor")
  parent_id = azapi_resource.cosmos.id
  body = {
    properties = {
      principalId      = azapi_resource.function.identity[0].principal_id
      roleDefinitionId = "${azapi_resource.cosmos.id}/sqlRoleDefinitions/00000000-0000-0000-0000-000000000002"
      scope            = "${azapi_resource.cosmos.id}/dbs/${azapi_resource.database.name}"
    }
  }
  response_export_values = []
}

resource "azapi_resource" "operator_project_roles" {
  for_each  = local.project_roles
  type      = "Microsoft.Authorization/roleAssignments@2022-04-01"
  name      = uuidv5("url", "${azapi_resource.project.id}:${data.azurerm_client_config.operator.object_id}:${each.value}")
  parent_id = azapi_resource.project.id
  body = {
    properties = {
      principalId      = data.azurerm_client_config.operator.object_id
      roleDefinitionId = "${local.subscription_scope}/providers/Microsoft.Authorization/roleDefinitions/${each.value}"
    }
  }
  response_export_values = []
}
