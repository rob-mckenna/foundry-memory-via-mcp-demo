resource "azurerm_resource_group" "demo" {
  name     = local.resource_group
  location = local.location
  tags     = local.tags
}

# AzAPI keeps documented API pins and avoids AzureRM's exported Storage/Cosmos
# account keys. Only explicit nonsecret response fields are retained.
resource "azapi_resource" "foundry" {
  type      = "Microsoft.CognitiveServices/accounts@2026-11-01"
  name      = "ai-pa-memory-${local.suffix}"
  parent_id = azurerm_resource_group.demo.id
  location  = local.location
  tags      = local.tags
  identity { type = "SystemAssigned" }
  body = {
    kind = "AIServices"
    sku  = { name = "S0" }
    properties = {
      allowProjectManagement        = true
      customSubDomainName           = "ai-pa-memory-${local.suffix}"
      disableLocalAuth              = true
      publicNetworkAccess           = "Enabled"
      restrictOutboundNetworkAccess = false
    }
  }
  response_export_values = ["properties.endpoint", "properties.provisioningState"]
}

resource "azapi_resource" "project" {
  type      = "Microsoft.CognitiveServices/accounts/projects@2026-11-01"
  name      = "pa-memory-project"
  parent_id = azapi_resource.foundry.id
  locks     = [azapi_resource.foundry.id]
  location  = local.location
  tags      = local.tags
  identity { type = "SystemAssigned" }
  body = {
    properties = {
      displayName = "PA memory synthetic demo"
      description = "Basic Microsoft-managed platform state; application memory lives only in dedicated Cosmos."
    }
  }
  response_export_values = ["properties.endpoints", "properties.provisioningState"]
}

resource "azapi_resource" "model" {
  type      = "Microsoft.CognitiveServices/accounts/deployments@2026-11-01"
  name      = "pa-memory-model"
  parent_id = azapi_resource.foundry.id
  locks     = [azapi_resource.foundry.id]
  body = {
    sku = { name = "Standard", capacity = 10 }
    properties = {
      model = {
        format  = "OpenAI"
        name    = "gpt-4.1-mini"
        version = "2025-04-14"
      }
      versionUpgradeOption = "NoAutoUpgrade"
    }
  }
  response_export_values = ["properties.provisioningState"]
}

resource "azapi_resource" "storage" {
  type      = "Microsoft.Storage/storageAccounts@2026-09-01"
  name      = "stpamem${local.suffix}"
  parent_id = azurerm_resource_group.demo.id
  location  = local.location
  tags      = local.tags
  body = {
    kind = "StorageV2"
    sku  = { name = "Standard_LRS" }
    properties = {
      accessTier                   = "Hot"
      allowBlobPublicAccess        = false
      allowSharedKeyAccess         = false
      defaultToOAuthAuthentication = true
      minimumTlsVersion            = "TLS1_2"
      supportsHttpsTrafficOnly     = true
      publicNetworkAccess          = "Enabled"
    }
  }
  response_export_values = ["properties.primaryEndpoints.blob", "properties.provisioningState"]
}

resource "azapi_update_resource" "blobs" {
  type        = "Microsoft.Storage/storageAccounts/blobServices@2026-09-01"
  resource_id = "${azapi_resource.storage.id}/blobServices/default"
  body = {
    properties = {
      deleteRetentionPolicy          = { enabled = false }
      containerDeleteRetentionPolicy = { enabled = false }
      isVersioningEnabled            = false
    }
  }
  response_export_values = []
}

resource "azapi_resource" "package" {
  type                   = "Microsoft.Storage/storageAccounts/blobServices/containers@2026-09-01"
  name                   = "deployment"
  parent_id              = azapi_update_resource.blobs.id
  body                   = { properties = { publicAccess = "None" } }
  response_export_values = []
}

resource "azapi_resource" "cosmos" {
  type      = "Microsoft.DocumentDB/databaseAccounts@2026-03-15"
  name      = "cos-pa-memory-${local.suffix}"
  parent_id = azurerm_resource_group.demo.id
  location  = local.location
  tags      = local.tags
  body = {
    kind = "GlobalDocumentDB"
    properties = {
      databaseAccountOfferType     = "Standard"
      disableLocalAuth             = true
      enableAutomaticFailover      = false
      enableMultipleWriteLocations = false
      publicNetworkAccess          = "Enabled"
      minimalTlsVersion            = "Tls12"
      consistencyPolicy            = { defaultConsistencyLevel = "Session" }
      locations                    = [{ locationName = "West US 3", failoverPriority = 0, isZoneRedundant = false }]
      capacity                     = { totalThroughputLimit = 400 }
      backupPolicy = {
        type = "Periodic"
        periodicModeProperties = {
          backupIntervalInMinutes        = 1440
          backupRetentionIntervalInHours = 48
          backupStorageRedundancy        = "Local"
        }
      }
    }
  }
  response_export_values = ["properties.documentEndpoint", "properties.provisioningState"]
  timeouts { create = "30m" }
}

resource "azapi_resource" "database" {
  type      = "Microsoft.DocumentDB/databaseAccounts/sqlDatabases@2026-03-15"
  name      = local.database
  parent_id = azapi_resource.cosmos.id
  body = {
    properties = {
      resource = { id = local.database }
      options  = { throughput = 400 }
    }
  }
  response_export_values = []
}

resource "azapi_resource" "containers" {
  for_each  = local.containers
  type      = "Microsoft.DocumentDB/databaseAccounts/sqlDatabases/containers@2026-03-15"
  name      = each.key
  parent_id = azapi_resource.database.id
  body = {
    properties = {
      resource = {
        id           = each.key
        partitionKey = { paths = ["/demoRunId"], kind = "Hash", version = 2 }
        indexingPolicy = {
          indexingMode  = "consistent"
          automatic     = true
          includedPaths = [{ path = "/*" }]
          excludedPaths = [{ path = "/\"_etag\"/?" }]
        }
      }
      options = {}
    }
  }
  response_export_values = []
}

resource "azapi_resource" "workspace" {
  type      = "Microsoft.OperationalInsights/workspaces@2026-03-01"
  name      = "log-pa-memory-${local.suffix}"
  parent_id = azurerm_resource_group.demo.id
  location  = local.location
  tags      = local.tags
  body = {
    properties = {
      sku              = { name = "PerGB2018" }
      retentionInDays  = 30
      workspaceCapping = { dailyQuotaGb = 0.1 }
    }
  }
  response_export_values = ["properties.provisioningState"]
}

resource "azapi_resource" "insights" {
  type      = "Microsoft.Insights/components@2020-02-02"
  name      = "appi-pa-memory-${local.suffix}"
  parent_id = azurerm_resource_group.demo.id
  location  = local.location
  tags      = local.tags
  body = {
    kind = "web"
    properties = {
      Application_Type    = "web"
      WorkspaceResourceId = azapi_resource.workspace.id
      RetentionInDays     = 30
      DisableLocalAuth    = true
      IngestionMode       = "LogAnalytics"
    }
  }
  response_export_values = ["properties.ConnectionString"]
}

resource "azapi_resource" "plan" {
  type      = "Microsoft.Web/serverfarms@2025-03-01"
  name      = "plan-pa-memory-${local.suffix}"
  parent_id = azurerm_resource_group.demo.id
  location  = local.location
  tags      = local.tags
  body = {
    kind       = "functionapp"
    sku        = { name = "FC1", tier = "FlexConsumption" }
    properties = { reserved = true }
  }
  response_export_values = []
}

resource "azapi_resource" "function" {
  type      = "Microsoft.Web/sites@2025-03-01"
  name      = "func-pa-memory-${local.suffix}"
  parent_id = azurerm_resource_group.demo.id
  location  = local.location
  tags      = local.tags
  identity { type = "SystemAssigned" }
  body = {
    kind = "functionapp,linux"
    properties = {
      serverFarmId        = azapi_resource.plan.id
      httpsOnly           = true
      publicNetworkAccess = "Enabled"
      functionAppConfig = {
        runtime = { name = "python", version = "3.12" }
        deployment = {
          storage = {
            type           = "blobContainer"
            value          = "https://${azapi_resource.storage.name}.blob.core.windows.net/${azapi_resource.package.name}"
            authentication = { type = "SystemAssignedIdentity" }
          }
        }
        scaleAndConcurrency = {
          instanceMemoryMB     = 2048
          maximumInstanceCount = 2
          triggers             = { http = { perInstanceConcurrency = 1 } }
        }
      }
      siteConfig = {
        alwaysOn         = false
        minTlsVersion    = "1.2"
        scmMinTlsVersion = "1.2"
        ftpsState        = "Disabled"
        appSettings = [
          { name = "AzureWebJobsStorage__accountName", value = azapi_resource.storage.name },
          { name = "AzureWebJobsStorage__credential", value = "managedidentity" },
          { name = "AzureWebJobsFeatureFlags", value = "EnableMcpCustomHandlerPreview" },
          { name = "PYTHONPATH", value = "/home/site/wwwroot/.python_packages/lib/site-packages" },
          { name = "APPLICATIONINSIGHTS_CONNECTION_STRING", value = azapi_resource.insights.output.properties.ConnectionString },
          { name = "APPLICATIONINSIGHTS_AUTHENTICATION_STRING", value = "Authorization=AAD" },
          { name = "COSMOS_ENDPOINT", value = "https://${azapi_resource.cosmos.name}.documents.azure.com:443/" },
          { name = "COSMOS_DATABASE", value = local.database },
          { name = "MEMORY_AUTH_REQUIRED", value = "true" }
        ]
      }
    }
  }
  response_export_values = ["properties.defaultHostName", "properties.state"]
}
