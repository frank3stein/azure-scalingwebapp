param containerapps_mycontainerapp_name string
param managedEnvironments_myaca_env_externalid string

resource containerapps_mycontainerapp_name_resource 'Microsoft.App/containerapps@2025-10-02-preview' = {
  identity: {
    type: 'None'
  }
  location: 'East US'
  name: containerapps_mycontainerapp_name
  properties: {
    configuration: {
      activeRevisionsMode: 'Single'
      identitySettings: []
      ingress: {
        allowInsecure: false
        exposedPort: 0
        external: true
        targetPort: 80
        traffic: [
          {
            latestRevision: true
            weight: 100
          }
        ]
        transport: 'Auto'
      }
      registries: [
        {
          passwordSecretRef: 'evmlearningazurecrio-evmlearning'
          server: 'evmlearning.azurecr.io'
          username: 'evmlearning'
        }
      ]
      secrets: [
        {
          name: 'evmlearningazurecrio-evmlearning'
        }
      ]
    }
    environmentId: managedEnvironments_myaca_env_externalid
    managedEnvironmentId: managedEnvironments_myaca_env_externalid
    template: {
      containers: [
        {
          image: 'evmlearning.azurecr.io/htmlmemorycpuburner:latest'
          imageType: 'ContainerImage'
          name: containerapps_mycontainerapp_name
          resources: {
            cpu: json('0.5')
            memory: '1Gi'
          }
        }
      ]
      scale: {
        cooldownPeriod: 300
        maxReplicas: 4
        minReplicas: 0
        pollingInterval: 30
        rules: [
          {
            custom: {
              metadata: {
                type: 'Utilization'
                value: '50'
              }
              type: 'cpu'
            }
            name: 'cpu-scaling'
          }
        ]
      }
    }
    workloadProfileName: 'Consumption'
  }
}
