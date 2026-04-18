param registries_evmlearning_name string

resource registries_evmlearning_name_resource 'Microsoft.ContainerRegistry/registries@2025-11-01' = {
  location: 'eastus'
  name: registries_evmlearning_name
  properties: {
    adminUserEnabled: false
    anonymousPullEnabled: false
    dataEndpointEnabled: false
    encryption: {
      status: 'disabled'
    }
    networkRuleBypassAllowedForTasks: false
    networkRuleBypassOptions: 'AzureServices'
    policies: {
      azureADAuthenticationAsArmPolicy: {
        status: 'enabled'
      }
      exportPolicy: {
        status: 'enabled'
      }
      quarantinePolicy: {
        status: 'disabled'
      }
      retentionPolicy: {
        days: 7
        status: 'disabled'
      }
      trustPolicy: {
        status: 'disabled'
        type: 'Notary'
      }
    }
    publicNetworkAccess: 'Enabled'
    roleAssignmentMode: 'LegacyRegistryPermissions'
    zoneRedundancy: 'Disabled'
  }
  sku: {
    name: 'Standard'
    tier: 'Standard'
  }
}

resource registries_evmlearning_name_repositories_admin 'Microsoft.ContainerRegistry/registries/scopeMaps@2025-11-01' = {
  parent: registries_evmlearning_name_resource
  name: '_repositories_admin'
  properties: {
    actions: [
      'repositories/*/metadata/read'
      'repositories/*/metadata/write'
      'repositories/*/content/read'
      'repositories/*/content/write'
      'repositories/*/content/delete'
    ]
    description: 'Can perform all read, write and delete operations on the registry'
  }
}

resource registries_evmlearning_name_repositories_pull 'Microsoft.ContainerRegistry/registries/scopeMaps@2025-11-01' = {
  parent: registries_evmlearning_name_resource
  name: '_repositories_pull'
  properties: {
    actions: [
      'repositories/*/content/read'
    ]
    description: 'Can pull any repository of the registry'
  }
}

resource registries_evmlearning_name_repositories_pull_metadata_read 'Microsoft.ContainerRegistry/registries/scopeMaps@2025-11-01' = {
  parent: registries_evmlearning_name_resource
  name: '_repositories_pull_metadata_read'
  properties: {
    actions: [
      'repositories/*/content/read'
      'repositories/*/metadata/read'
    ]
    description: 'Can perform all read operations on the registry'
  }
}

resource registries_evmlearning_name_repositories_push 'Microsoft.ContainerRegistry/registries/scopeMaps@2025-11-01' = {
  parent: registries_evmlearning_name_resource
  name: '_repositories_push'
  properties: {
    actions: [
      'repositories/*/content/read'
      'repositories/*/content/write'
    ]
    description: 'Can push to any repository of the registry'
  }
}

resource registries_evmlearning_name_repositories_push_metadata_write 'Microsoft.ContainerRegistry/registries/scopeMaps@2025-11-01' = {
  parent: registries_evmlearning_name_resource
  name: '_repositories_push_metadata_write'
  properties: {
    actions: [
      'repositories/*/metadata/read'
      'repositories/*/metadata/write'
      'repositories/*/content/read'
      'repositories/*/content/write'
    ]
    description: 'Can perform all read and write operations on the registry'
  }
}
