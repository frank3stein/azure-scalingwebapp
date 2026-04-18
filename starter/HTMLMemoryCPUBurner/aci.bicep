@description('Name of the container group')
param containerGroupName string = 'myaci'

@description('Location for the container group')
param location string = 'eastus'

@description('ACR login server')
param acrLoginServer string = 'evmlearning.azurecr.io'

@description('ACR username')
param acrUsername string = 'evmlearning'

@description('ACR password')
@secure()
param acrPassword string

@description('Container image')
param containerImage string = 'evmlearning.azurecr.io/htmlmemorycpuburner:latest'

@description('Log Analytics Workspace ID')
param logAnalyticsWorkspaceId string

@description('Log Analytics Workspace Key')
@secure()
param logAnalyticsWorkspaceKey string

@description('Number of CPU cores')
param cpuCores int = 1

@description('Memory in GB')
param memoryInGb string = '1.5'

resource containerGroup 'Microsoft.ContainerInstance/containerGroups@2023-05-01' = {
  name: containerGroupName
  location: location
  properties: {
    containers: [
      {
        name: containerGroupName
        properties: {
          image: containerImage
          ports: [
            {
              port: 80
              protocol: 'TCP'
            }
          ]
          resources: {
            requests: {
              cpu: cpuCores
              memoryInGB: json(memoryInGb)
            }
            limits: {
              cpu: cpuCores
              memoryInGB: json(memoryInGb)
            }
          }
        }
      }
    ]
    imageRegistryCredentials: [
      {
        server: acrLoginServer
        username: acrUsername
        password: acrPassword
      }
    ]
    osType: 'Linux'
    restartPolicy: 'Always'
    ipAddress: {
      type: 'Public'
      ports: [
        {
          port: 80
          protocol: 'TCP'
        }
      ]
    }
    diagnostics: {
      logAnalytics: {
        workspaceId: logAnalyticsWorkspaceId
        workspaceKey: logAnalyticsWorkspaceKey
      }
    }
  }
}

output containerGroupId string = containerGroup.id
output containerPublicIP string = containerGroup.properties.ipAddress.ip
