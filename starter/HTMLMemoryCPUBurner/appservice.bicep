param serverfarms_myappplan_name string = 'myappplan'
param sites_mywebapp_evmlearning_name string = 'mywebapp-evmlearning'
param actionGroups_mywebapp_alerts_name string = 'mywebapp-alerts'
param metricAlerts_High_Memory_Alert_name string = 'High-Memory-Alert'
param actionGroups_mywebapp_evmlearning_cpuload_name string = 'mywebapp-evmlearning-cpuload'
param containerGroups_myaci_externalid string = '/subscriptions/<YOUR-SUBSCRIPTION-ID>/resourceGroups/my_rg/providers/Microsoft.ContainerInstance/containerGroups/myaci'

resource actionGroups_mywebapp_alerts_name_resource 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  name: actionGroups_mywebapp_alerts_name
  location: 'Global'
  properties: {
    groupShortName: 'CPU'
    enabled: true
    emailReceivers: [
      {
        name: 'Email0_-EmailAction-'
        emailAddress: '<YOUR-ALERT-EMAIL>'
        useCommonAlertSchema: true
      }
    ]
    smsReceivers: []
    webhookReceivers: []
    eventHubReceivers: []
    itsmReceivers: []
    azureAppPushReceivers: [
      {
        name: 'AzureApp0_-AzureAppAction-'
        emailAddress: '<YOUR-ALERT-EMAIL>'
      }
    ]
    automationRunbookReceivers: []
    voiceReceivers: []
    logicAppReceivers: []
    azureFunctionReceivers: []
    armRoleReceivers: []
  }
}

resource actionGroups_mywebapp_evmlearning_cpuload_name_resource 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  name: actionGroups_mywebapp_evmlearning_cpuload_name
  location: 'eastus'
  properties: {
    groupShortName: '90percentCPU'
    enabled: true
    emailReceivers: [
      {
        name: 'CPUalert_-EmailAction-'
        emailAddress: '<YOUR-ALERT-EMAIL>'
        useCommonAlertSchema: false
      }
    ]
    smsReceivers: []
    webhookReceivers: []
    eventHubReceivers: []
    itsmReceivers: []
    azureAppPushReceivers: []
    automationRunbookReceivers: []
    voiceReceivers: []
    logicAppReceivers: []
    azureFunctionReceivers: []
    armRoleReceivers: []
  }
}

resource metricAlerts_High_Memory_Alert_name_resource 'Microsoft.Insights/metricAlerts@2018-03-01' = {
  name: metricAlerts_High_Memory_Alert_name
  location: 'global'
  properties: {
    description: 'Alert when Memory exceeds 80%'
    severity: 2
    enabled: true
    scopes: [
      containerGroups_myaci_externalid
    ]
    evaluationFrequency: 'PT1M'
    windowSize: 'PT5M'
    criteria: {
      allOf: [
        {
          threshold: json('80')
          name: 'cond0'
          metricName: 'MemoryUsage'
          operator: 'GreaterThan'
          timeAggregation: 'Average'
          criterionType: 'StaticThresholdCriterion'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
    }
    actions: []
  }
}

resource serverfarms_myappplan_name_resource 'Microsoft.Web/serverfarms@2024-11-01' = {
  name: serverfarms_myappplan_name
  location: 'East US'
  sku: {
    name: 'P0v3'
    tier: 'Premium0V3'
    size: 'P0v3'
    family: 'Pv3'
    capacity: 1
  }
  kind: 'linux'
  properties: {
    perSiteScaling: false
    elasticScaleEnabled: false
    maximumElasticWorkerCount: 1
    isSpot: false
    reserved: true
    isXenon: false
    hyperV: false
    targetWorkerCount: 0
    targetWorkerSizeId: 0
    zoneRedundant: false
    asyncScalingEnabled: false
  }
}

resource sites_mywebapp_evmlearning_name_resource 'Microsoft.Web/sites@2024-11-01' = {
  name: sites_mywebapp_evmlearning_name
  location: 'East US'
  kind: 'app,linux,container'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    enabled: true
    hostNameSslStates: [
      {
        name: '${sites_mywebapp_evmlearning_name}.azurewebsites.net'
        sslState: 'Disabled'
        hostType: 'Standard'
      }
      {
        name: '${sites_mywebapp_evmlearning_name}.scm.azurewebsites.net'
        sslState: 'Disabled'
        hostType: 'Repository'
      }
    ]
    serverFarmId: serverfarms_myappplan_name_resource.id
    reserved: true
    isXenon: false
    hyperV: false
    dnsConfiguration: {}
    outboundVnetRouting: {
      allTraffic: false
      applicationTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
      backupRestoreTraffic: false
    }
    siteConfig: {
      numberOfWorkers: 1
      linuxFxVersion: 'DOCKER|evmlearning.azurecr.io/htmlmemorycpuburner:latest'
      acrUseManagedIdentityCreds: false
      alwaysOn: true
      http20Enabled: true
      functionAppScaleLimit: 0
      minimumElasticInstanceCount: 1
    }
    scmSiteAlsoStopped: false
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    hostNamesDisabled: false
    ipMode: 'IPv4'
    customDomainVerificationId: '<YOUR-DOMAIN-VERIFICATION-ID>'
    containerSize: 0
    dailyMemoryTimeQuota: 0
    httpsOnly: false
    endToEndEncryptionEnabled: false
    redundancyMode: 'None'
    publicNetworkAccess: 'Enabled'
    storageAccountRequired: false
    keyVaultReferenceIdentity: 'SystemAssigned'
  }
}

resource sites_mywebapp_evmlearning_name_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: sites_mywebapp_evmlearning_name_resource
  name: 'ftp'
  location: 'East US'
  properties: {
    allow: false
  }
}

resource sites_mywebapp_evmlearning_name_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: sites_mywebapp_evmlearning_name_resource
  name: 'scm'
  location: 'East US'
  properties: {
    allow: false
  }
}

resource sites_mywebapp_evmlearning_name_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: sites_mywebapp_evmlearning_name_resource
  name: 'web'
  location: 'East US'
  properties: {
    numberOfWorkers: 1
    defaultDocuments: [
      'Default.htm'
      'Default.html'
      'Default.asp'
      'index.htm'
      'index.html'
      'iisstart.htm'
      'default.aspx'
      'index.php'
      'hostingstart.html'
    ]
    netFrameworkVersion: 'v4.0'
    linuxFxVersion: 'DOCKER|evmlearning.azurecr.io/htmlmemorycpuburner:latest'
    requestTracingEnabled: false
    remoteDebuggingEnabled: false
    remoteDebuggingVersion: 'VS2022'
    httpLoggingEnabled: false
    acrUseManagedIdentityCreds: false
    logsDirectorySizeLimit: 35
    detailedErrorLoggingEnabled: false
    publishingUsername: 'REDACTED'
    scmType: 'None'
    use32BitWorkerProcess: true
    webSocketsEnabled: false
    alwaysOn: true
    managedPipelineMode: 'Integrated'
    virtualApplications: [
      {
        virtualPath: '/'
        physicalPath: 'site\\wwwroot'
        preloadEnabled: true
      }
    ]
    loadBalancing: 'LeastRequests'
    experiments: {
      rampUpRules: [
        {
          actionHostName: 'mywebapp-evmlearning-staging.azurewebsites.net'
          reroutePercentage: json('20')
          name: 'staging'
        }
      ]
    }
    autoHealEnabled: false
    vnetRouteAllEnabled: false
    vnetPrivatePortsCount: 0
    publicNetworkAccess: 'Enabled'
    localMySqlEnabled: false
    managedServiceIdentityId: 30277
    ipSecurityRestrictions: [
      {
        ipAddress: 'Any'
        action: 'Allow'
        priority: 2147483647
        name: 'Allow all'
        description: 'Allow all access'
      }
    ]
    scmIpSecurityRestrictions: [
      {
        ipAddress: 'Any'
        action: 'Allow'
        priority: 2147483647
        name: 'Allow all'
        description: 'Allow all access'
      }
    ]
    scmIpSecurityRestrictionsUseMain: false
    http20Enabled: true
    minTlsVersion: '1.2'
    scmMinTlsVersion: '1.2'
    ftpsState: 'FtpsOnly'
    preWarmedInstanceCount: 0
    elasticWebAppScaleLimit: 0
    functionsRuntimeScaleMonitoringEnabled: false
    minimumElasticInstanceCount: 1
    azureStorageAccounts: {}
    http20ProxyFlag: 0
  }
}

resource sites_mywebapp_evmlearning_name_sites_mywebapp_evmlearning_name_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: sites_mywebapp_evmlearning_name_resource
  name: '${sites_mywebapp_evmlearning_name}.azurewebsites.net'
  location: 'East US'
  properties: {
    siteName: 'mywebapp-evmlearning'
    hostNameType: 'Verified'
  }
}

resource sites_mywebapp_evmlearning_name_staging 'Microsoft.Web/sites/slots@2024-11-01' = {
  parent: sites_mywebapp_evmlearning_name_resource
  name: 'staging'
  location: 'East US'
  kind: 'app,linux,container'
  properties: {
    enabled: true
    hostNameSslStates: [
      {
        name: 'mywebapp-evmlearning-staging.azurewebsites.net'
        sslState: 'Disabled'
        hostType: 'Standard'
      }
      {
        name: 'mywebapp-evmlearning-staging.scm.azurewebsites.net'
        sslState: 'Disabled'
        hostType: 'Repository'
      }
    ]
    serverFarmId: serverfarms_myappplan_name_resource.id
    reserved: true
    isXenon: false
    hyperV: false
    dnsConfiguration: {}
    outboundVnetRouting: {
      allTraffic: false
      applicationTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
      backupRestoreTraffic: false
    }
    siteConfig: {
      numberOfWorkers: 1
      linuxFxVersion: 'DOCKER|evmlearning.azurecr.io/htmlmemorycpuburner:latest'
      acrUseManagedIdentityCreds: false
      alwaysOn: true
      http20Enabled: true
      functionAppScaleLimit: 0
      minimumElasticInstanceCount: 1
    }
    scmSiteAlsoStopped: false
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    hostNamesDisabled: false
    ipMode: 'IPv4'
    customDomainVerificationId: '<YOUR-DOMAIN-VERIFICATION-ID>'
    containerSize: 0
    dailyMemoryTimeQuota: 0
    httpsOnly: false
    endToEndEncryptionEnabled: false
    redundancyMode: 'None'
    publicNetworkAccess: 'Enabled'
    storageAccountRequired: false
    keyVaultReferenceIdentity: 'SystemAssigned'
  }
}

resource sites_mywebapp_evmlearning_name_staging_ftp 'Microsoft.Web/sites/slots/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: sites_mywebapp_evmlearning_name_staging
  name: 'ftp'
  location: 'East US'
  properties: {
    allow: false
  }
  dependsOn: [
    sites_mywebapp_evmlearning_name_resource
  ]
}

resource sites_mywebapp_evmlearning_name_staging_scm 'Microsoft.Web/sites/slots/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: sites_mywebapp_evmlearning_name_staging
  name: 'scm'
  location: 'East US'
  properties: {
    allow: false
  }
  dependsOn: [
    sites_mywebapp_evmlearning_name_resource
  ]
}

resource sites_mywebapp_evmlearning_name_staging_web 'Microsoft.Web/sites/slots/config@2024-11-01' = {
  parent: sites_mywebapp_evmlearning_name_staging
  name: 'web'
  location: 'East US'
  properties: {
    numberOfWorkers: 1
    defaultDocuments: [
      'Default.htm'
      'Default.html'
      'Default.asp'
      'index.htm'
      'index.html'
      'iisstart.htm'
      'default.aspx'
      'index.php'
      'hostingstart.html'
    ]
    netFrameworkVersion: 'v4.0'
    linuxFxVersion: 'DOCKER|evmlearning.azurecr.io/htmlmemorycpuburner:latest'
    requestTracingEnabled: false
    remoteDebuggingEnabled: false
    remoteDebuggingVersion: 'VS2022'
    httpLoggingEnabled: false
    acrUseManagedIdentityCreds: false
    logsDirectorySizeLimit: 35
    detailedErrorLoggingEnabled: false
    publishingUsername: 'REDACTED'
    scmType: 'None'
    use32BitWorkerProcess: true
    webSocketsEnabled: false
    alwaysOn: true
    managedPipelineMode: 'Integrated'
    virtualApplications: [
      {
        virtualPath: '/'
        physicalPath: 'site\\wwwroot'
        preloadEnabled: true
      }
    ]
    loadBalancing: 'LeastRequests'
    experiments: {
      rampUpRules: []
    }
    autoHealEnabled: false
    vnetRouteAllEnabled: false
    vnetPrivatePortsCount: 0
    publicNetworkAccess: 'Enabled'
    localMySqlEnabled: false
    ipSecurityRestrictions: [
      {
        ipAddress: 'Any'
        action: 'Allow'
        priority: 2147483647
        name: 'Allow all'
        description: 'Allow all access'
      }
    ]
    scmIpSecurityRestrictions: [
      {
        ipAddress: 'Any'
        action: 'Allow'
        priority: 2147483647
        name: 'Allow all'
        description: 'Allow all access'
      }
    ]
    scmIpSecurityRestrictionsUseMain: false
    http20Enabled: true
    minTlsVersion: '1.2'
    scmMinTlsVersion: '1.2'
    ftpsState: 'FtpsOnly'
    preWarmedInstanceCount: 0
    elasticWebAppScaleLimit: 0
    functionsRuntimeScaleMonitoringEnabled: false
    minimumElasticInstanceCount: 1
    azureStorageAccounts: {}
    http20ProxyFlag: 0
  }
  dependsOn: [
    sites_mywebapp_evmlearning_name_resource
  ]
}

resource sites_mywebapp_evmlearning_name_staging_sites_mywebapp_evmlearning_name_staging_azurewebsites_net 'Microsoft.Web/sites/slots/hostNameBindings@2024-11-01' = {
  parent: sites_mywebapp_evmlearning_name_staging
  name: '${sites_mywebapp_evmlearning_name}-staging.azurewebsites.net'
  location: 'East US'
  properties: {
    siteName: 'mywebapp-evmlearning(staging)'
    hostNameType: 'Verified'
  }
  dependsOn: [
    sites_mywebapp_evmlearning_name_resource
  ]
}
