param galleries_myGallery_name string = 'myGallery'
param loadBalancers_myvmss_lb_name string = 'myvmss-lb'
param publicIPAddresses_myvmss_pip_name string = 'myvmss-pip'
param virtualMachineScaleSets_myvmss_name string = 'myvmss'
param vaults_mykeyvault_evmlearning_name string = 'mykeyvault-evmlearning'
param diskEncryptionSets_mydiskencset_name string = 'mydiskencset'
param networkSecurityGroups_myvmssNSG_name string = 'myvmssNSG'
param virtualMachines_mylinuxvm_externalid string = '/subscriptions/<YOUR-SUBSCRIPTION-ID>/resourceGroups/my_rg_new/providers/Microsoft.Compute/virtualMachines/mylinuxvm'
param virtualNetworks_myvmssVNET_externalid string = '/subscriptions/<YOUR-SUBSCRIPTION-ID>/resourceGroups/my_rg_new/providers/Microsoft.Network/virtualNetworks/myvmssVNET'
param disks_myvmss_myvmss_0_OsDisk_1_5d98a25437434c828bd43f7737f33adc_externalid string = '/subscriptions/<YOUR-SUBSCRIPTION-ID>/resourceGroups/my_rg_new/providers/Microsoft.Compute/disks/myvmss_myvmss_0_OsDisk_1_5d98a25437434c828bd43f7737f33adc'
param disks_myvmss_myvmss_0_lun_0_2_066cf68957da4e45a8487a465adf3ba5_externalid string = '/subscriptions/<YOUR-SUBSCRIPTION-ID>/resourceGroups/my_rg_new/providers/Microsoft.Compute/disks/myvmss_myvmss_0_lun_0_2_066cf68957da4e45a8487a465adf3ba5'

resource galleries_myGallery_name_resource 'Microsoft.Compute/galleries@2025-03-03' = {
  name: galleries_myGallery_name
  location: 'eastus'
  properties: {
    identifier: {}
  }
}

resource vaults_mykeyvault_evmlearning_name_resource 'Microsoft.KeyVault/vaults@2025-05-01' = {
  name: vaults_mykeyvault_evmlearning_name
  location: 'eastus'
  properties: {
    sku: {
      family: 'A'
      name: 'standard'
    }
    tenantId: '00000000-0000-0000-0000-000000000000' // replace with your tenant ID
    accessPolicies: []
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: false
    enableSoftDelete: true
    softDeleteRetentionInDays: 7
    enableRbacAuthorization: true
    enablePurgeProtection: true
    vaultUri: 'https://${vaults_mykeyvault_evmlearning_name}.vault.azure.net/'
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
  }
}

resource networkSecurityGroups_myvmssNSG_name_resource 'Microsoft.Network/networkSecurityGroups@2025-05-01' = {
  name: networkSecurityGroups_myvmssNSG_name
  location: 'eastus'
  properties: {
    securityRules: [
      {
        name: 'default-allow-ssh'
        id: networkSecurityGroups_myvmssNSG_name_default_allow_ssh.id
        type: 'Microsoft.Network/networkSecurityGroups/securityRules'
        properties: {
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '22'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
          access: 'Allow'
          priority: 1000
          direction: 'Inbound'
          sourcePortRanges: []
          destinationPortRanges: []
          sourceAddressPrefixes: []
          destinationAddressPrefixes: []
        }
      }
      {
        name: 'Allow8000'
        id: networkSecurityGroups_myvmssNSG_name_Allow8000.id
        type: 'Microsoft.Network/networkSecurityGroups/securityRules'
        properties: {
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '8000'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
          access: 'Allow'
          priority: 1010
          direction: 'Inbound'
          sourcePortRanges: []
          destinationPortRanges: []
          sourceAddressPrefixes: []
          destinationAddressPrefixes: []
        }
      }
      {
        name: 'Allow80'
        id: networkSecurityGroups_myvmssNSG_name_Allow80.id
        type: 'Microsoft.Network/networkSecurityGroups/securityRules'
        properties: {
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '80'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
          access: 'Allow'
          priority: 1020
          direction: 'Inbound'
          sourcePortRanges: []
          destinationPortRanges: []
          sourceAddressPrefixes: []
          destinationAddressPrefixes: []
        }
      }
    ]
  }
}

resource publicIPAddresses_myvmss_pip_name_resource 'Microsoft.Network/publicIPAddresses@2025-05-01' = {
  name: publicIPAddresses_myvmss_pip_name
  location: 'eastus'
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  properties: {
    ipAddress: '' // assigned at deployment time
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
    idleTimeoutInMinutes: 4
    ipTags: []
  }
}

resource diskEncryptionSets_mydiskencset_name_resource 'Microsoft.Compute/diskEncryptionSets@2025-01-02' = {
  name: diskEncryptionSets_mydiskencset_name
  location: 'eastus'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    activeKey: {
      sourceVault: {
        id: vaults_mykeyvault_evmlearning_name_resource.id
      }
      keyUrl: 'https://mykeyvault-evmlearning.vault.azure.net/keys/mydiskkey' // key version omitted — use current version
    }
    encryptionType: 'EncryptionAtRestWithCustomerKey'
  }
}

resource galleries_myGallery_name_myAppImage 'Microsoft.Compute/galleries/images@2025-03-03' = {
  parent: galleries_myGallery_name_resource
  name: 'myAppImage'
  location: 'eastus'
  properties: {
    hyperVGeneration: 'V2'
    architecture: 'x64'
    features: [
      {
        name: 'SecurityType'
        value: 'TrustedLaunch'
      }
    ]
    osType: 'Linux'
    osState: 'Generalized'
    identifier: {
      publisher: 'myPublisher'
      offer: 'myOffer'
      sku: 'mySku'
    }
  }
}

resource vaults_mykeyvault_evmlearning_name_mydiskkey 'Microsoft.KeyVault/vaults/keys@2025-05-01' = {
  parent: vaults_mykeyvault_evmlearning_name_resource
  name: 'mydiskkey'
  location: 'eastus'
  properties: {
    attributes: {
      enabled: true
      exportable: false
    }
  }
}

resource loadBalancers_myvmss_lb_name_resource 'Microsoft.Network/loadBalancers@2025-05-01' = {
  name: loadBalancers_myvmss_lb_name
  location: 'eastus'
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  properties: {
    frontendIPConfigurations: [
      {
        name: 'loadBalancerFrontEnd'
        id: '${loadBalancers_myvmss_lb_name_resource.id}/frontendIPConfigurations/loadBalancerFrontEnd'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          publicIPAddress: {
            id: publicIPAddresses_myvmss_pip_name_resource.id
          }
        }
      }
    ]
    backendAddressPools: [
      {
        name: 'myvmss-pool'
        id: loadBalancers_myvmss_lb_name_myvmss_pool.id
        properties: {
          loadBalancerBackendAddresses: [
            {
              name: 'b7ee02fa-001c-4213-880d-7c026bb865a5'
              properties: {}
            }
          ]
        }
      }
    ]
    loadBalancingRules: [
      {
        name: 'LBRule'
        id: '${loadBalancers_myvmss_lb_name_resource.id}/loadBalancingRules/LBRule'
        properties: {
          frontendIPConfiguration: {
            id: '${loadBalancers_myvmss_lb_name_resource.id}/frontendIPConfigurations/loadBalancerFrontEnd'
          }
          frontendPort: 80
          backendPort: 8000
          enableFloatingIP: false
          idleTimeoutInMinutes: 5
          protocol: 'Tcp'
          enableTcpReset: false
          loadDistribution: 'Default'
          disableOutboundSnat: false
          enableConnectionTracking: false
          backendAddressPool: {
            id: loadBalancers_myvmss_lb_name_myvmss_pool.id
          }
          backendAddressPools: [
            {
              id: loadBalancers_myvmss_lb_name_myvmss_pool.id
            }
          ]
          probe: {
            id: '${loadBalancers_myvmss_lb_name_resource.id}/probes/8000'
          }
        }
      }
    ]
    probes: [
      {
        name: '8000'
        id: '${loadBalancers_myvmss_lb_name_resource.id}/probes/8000'
        properties: {
          protocol: 'Tcp'
          port: 8000
          intervalInSeconds: 5
          numberOfProbes: 1
          probeThreshold: 1
          noHealthyBackendsBehavior: 'AllProbedDown'
        }
      }
    ]
    inboundNatRules: [
      {
        name: 'NatRule'
        id: loadBalancers_myvmss_lb_name_NatRule.id
        properties: {
          frontendIPConfiguration: {
            id: '${loadBalancers_myvmss_lb_name_resource.id}/frontendIPConfigurations/loadBalancerFrontEnd'
          }
          frontendPort: 0
          backendPort: 22
          enableFloatingIP: false
          idleTimeoutInMinutes: 5
          protocol: 'Tcp'
          enableTcpReset: false
          frontendPortRangeStart: 50000
          frontendPortRangeEnd: 50119
          backendAddressPool: {
            id: loadBalancers_myvmss_lb_name_myvmss_pool.id
          }
        }
      }
    ]
    outboundRules: []
    inboundNatPools: []
  }
}

resource loadBalancers_myvmss_lb_name_myvmss_pool 'Microsoft.Network/loadBalancers/backendAddressPools@2025-05-01' = {
  name: '${loadBalancers_myvmss_lb_name}/myvmss-pool'
  properties: {
    loadBalancerBackendAddresses: [
      {
        name: 'b7ee02fa-001c-4213-880d-7c026bb865a5'
        properties: {}
      }
    ]
  }
  dependsOn: [
    loadBalancers_myvmss_lb_name_resource
  ]
}

resource networkSecurityGroups_myvmssNSG_name_Allow80 'Microsoft.Network/networkSecurityGroups/securityRules@2025-05-01' = {
  name: '${networkSecurityGroups_myvmssNSG_name}/Allow80'
  properties: {
    protocol: 'Tcp'
    sourcePortRange: '*'
    destinationPortRange: '80'
    sourceAddressPrefix: '*'
    destinationAddressPrefix: '*'
    access: 'Allow'
    priority: 1020
    direction: 'Inbound'
    sourcePortRanges: []
    destinationPortRanges: []
    sourceAddressPrefixes: []
    destinationAddressPrefixes: []
  }
  dependsOn: [
    networkSecurityGroups_myvmssNSG_name_resource
  ]
}

resource networkSecurityGroups_myvmssNSG_name_Allow8000 'Microsoft.Network/networkSecurityGroups/securityRules@2025-05-01' = {
  name: '${networkSecurityGroups_myvmssNSG_name}/Allow8000'
  properties: {
    protocol: 'Tcp'
    sourcePortRange: '*'
    destinationPortRange: '8000'
    sourceAddressPrefix: '*'
    destinationAddressPrefix: '*'
    access: 'Allow'
    priority: 1010
    direction: 'Inbound'
    sourcePortRanges: []
    destinationPortRanges: []
    sourceAddressPrefixes: []
    destinationAddressPrefixes: []
  }
  dependsOn: [
    networkSecurityGroups_myvmssNSG_name_resource
  ]
}

resource networkSecurityGroups_myvmssNSG_name_default_allow_ssh 'Microsoft.Network/networkSecurityGroups/securityRules@2025-05-01' = {
  name: '${networkSecurityGroups_myvmssNSG_name}/default-allow-ssh'
  properties: {
    protocol: 'Tcp'
    sourcePortRange: '*'
    destinationPortRange: '22'
    sourceAddressPrefix: '*'
    destinationAddressPrefix: '*'
    access: 'Allow'
    priority: 1000
    direction: 'Inbound'
    sourcePortRanges: []
    destinationPortRanges: []
    sourceAddressPrefixes: []
    destinationAddressPrefixes: []
  }
  dependsOn: [
    networkSecurityGroups_myvmssNSG_name_resource
  ]
}

resource galleries_myGallery_name_myAppImage_1_0_0 'Microsoft.Compute/galleries/images/versions@2025-03-03' = {
  parent: galleries_myGallery_name_myAppImage
  name: '1.0.0'
  location: 'eastus'
  properties: {
    publishingProfile: {
      targetRegions: [
        {
          name: 'East US'
          regionalReplicaCount: 1
          storageAccountType: 'Standard_LRS'
        }
      ]
      replicaCount: 1
      excludeFromLatest: false
      storageAccountType: 'Standard_LRS'
    }
    storageProfile: {
      source: {
        virtualMachineId: virtualMachines_mylinuxvm_externalid
      }
      osDiskImage: {
        hostCaching: 'ReadWrite'
        source: {}
      }
      dataDiskImages: [
        {
          lun: 0
          hostCaching: 'None'
        }
      ]
    }
    safetyProfile: {
      allowDeletionOfReplicatedLocations: false
    }
  }
  dependsOn: [
    galleries_myGallery_name_resource
  ]
}

resource virtualMachineScaleSets_myvmss_name_resource 'Microsoft.Compute/virtualMachineScaleSets@2025-04-01' = {
  name: virtualMachineScaleSets_myvmss_name
  location: 'eastus'
  sku: {
    name: 'Standard_D2s_v3'
    tier: 'Standard'
    capacity: 1
  }
  properties: {
    singlePlacementGroup: true
    orchestrationMode: 'Uniform'
    upgradePolicy: {
      mode: 'Manual'
    }
    virtualMachineProfile: {
      osProfile: {
        computerNamePrefix: 'myvms522a'
        adminUsername: 'evmlearning'
        linuxConfiguration: {
          disablePasswordAuthentication: true
          ssh: {
            publicKeys: [
              {
                path: '/home/evmlearning/.ssh/authorized_keys'
                keyData: '<YOUR-SSH-PUBLIC-KEY>'
              }
            ]
          }
          provisionVMAgent: true
        }
        secrets: []
        allowExtensionOperations: true
        requireGuestProvisionSignal: true
      }
      storageProfile: {
        osDisk: {
          osType: 'Linux'
          createOption: 'FromImage'
          caching: 'ReadWrite'
          managedDisk: {
            storageAccountType: 'Premium_LRS'
          }
          diskSizeGB: 30
        }
        imageReference: {
          id: galleries_myGallery_name_myAppImage_1_0_0.id
        }
        dataDisks: [
          {
            lun: 0
            createOption: 'FromImage'
            caching: 'None'
            managedDisk: {
              storageAccountType: 'Premium_LRS'
            }
            diskSizeGB: 8
          }
        ]
        diskControllerType: 'SCSI'
      }
      networkProfile: {
        networkInterfaceConfigurations: [
          {
            name: 'myvms522aNic'
            properties: {
              primary: true
              enableAcceleratedNetworking: false
              disableTcpStateTracking: false
              dnsSettings: {
                dnsServers: []
              }
              enableIPForwarding: false
              ipConfigurations: [
                {
                  name: 'myvms522aIPConfig'
                  properties: {
                    subnet: {
                      id: '${virtualNetworks_myvmssVNET_externalid}/subnets/${virtualMachineScaleSets_myvmss_name}Subnet'
                    }
                    privateIPAddressVersion: 'IPv4'
                    loadBalancerBackendAddressPools: [
                      {
                        id: resourceId(
                          'Microsoft.Network/loadBalancers/backendAddressPools',
                          loadBalancers_myvmss_lb_name,
                          '${virtualMachineScaleSets_myvmss_name}-pool'
                        )
                      }
                    ]
                  }
                }
              ]
            }
          }
        ]
      }
      securityProfile: {
        uefiSettings: {
          secureBootEnabled: true
          vTpmEnabled: true
        }
        securityType: 'TrustedLaunch'
      }
    }
    overprovision: true
    doNotRunExtensionsOnOverprovisionedVMs: false
    platformFaultDomainCount: 5
  }
  dependsOn: [
    loadBalancers_myvmss_lb_name_myvmss_pool
  ]
}

resource loadBalancers_myvmss_lb_name_NatRule 'Microsoft.Network/loadBalancers/inboundNatRules@2025-05-01' = {
  name: '${loadBalancers_myvmss_lb_name}/NatRule'
  properties: {
    frontendIPConfiguration: {
      id: '${loadBalancers_myvmss_lb_name_resource.id}/frontendIPConfigurations/loadBalancerFrontEnd'
    }
    frontendPort: 0
    backendPort: 22
    enableFloatingIP: false
    idleTimeoutInMinutes: 5
    protocol: 'Tcp'
    enableTcpReset: false
    frontendPortRangeStart: 50000
    frontendPortRangeEnd: 50119
    backendAddressPool: {
      id: loadBalancers_myvmss_lb_name_myvmss_pool.id
    }
  }
}

resource virtualMachineScaleSets_myvmss_name_0 'Microsoft.Compute/virtualMachineScaleSets/virtualMachines@2025-04-01' = {
  parent: virtualMachineScaleSets_myvmss_name_resource
  name: '0'
  location: 'eastus'
  sku: {
    name: 'Standard_D2s_v3'
    tier: 'Standard'
  }
  properties: {
    networkProfileConfiguration: {
      networkInterfaceConfigurations: [
        {
          name: 'myvms522aNic'
          properties: {
            primary: true
            enableAcceleratedNetworking: false
            disableTcpStateTracking: false
            dnsSettings: {
              dnsServers: []
            }
            enableIPForwarding: false
            ipConfigurations: [
              {
                name: 'myvms522aIPConfig'
                properties: {
                  subnet: {
                    id: '${virtualNetworks_myvmssVNET_externalid}/subnets/myvmssSubnet'
                  }
                  privateIPAddressVersion: 'IPv4'
                  loadBalancerBackendAddressPools: [
                    {
                      id: loadBalancers_myvmss_lb_name_myvmss_pool.id
                    }
                  ]
                }
              }
            ]
          }
        }
      ]
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    resilientVMDeletionStatus: 'Disabled'
    storageProfile: {
      imageReference: {
        id: galleries_myGallery_name_myAppImage_1_0_0.id
      }
      osDisk: {
        osType: 'Linux'
        name: 'myvmss_myvmss_0_OsDisk_1_5d98a25437434c828bd43f7737f33adc'
        createOption: 'FromImage'
        caching: 'ReadWrite'
        managedDisk: {
          storageAccountType: 'Premium_LRS'
          id: disks_myvmss_myvmss_0_OsDisk_1_5d98a25437434c828bd43f7737f33adc_externalid
        }
        diskSizeGB: 30
      }
      dataDisks: [
        {
          lun: 0
          name: 'myvmss_myvmss_0_lun_0_2_066cf68957da4e45a8487a465adf3ba5'
          createOption: 'FromImage'
          caching: 'None'
          managedDisk: {
            storageAccountType: 'Premium_LRS'
            id: disks_myvmss_myvmss_0_lun_0_2_066cf68957da4e45a8487a465adf3ba5_externalid
          }
          diskSizeGB: 8
          toBeDetached: false
        }
      ]
      diskControllerType: 'SCSI'
    }
    osProfile: {
      computerName: 'myvms522a000000'
      adminUsername: 'evmlearning'
      linuxConfiguration: {
        disablePasswordAuthentication: true
        ssh: {
          publicKeys: [
            {
              path: '/home/evmlearning/.ssh/authorized_keys'
              keyData: 'ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQDA8skjpxTgEuoy1Zle2kXv+s79B7R12NdYa/ICYN2NzKl4+84mWwk+hwRpBYWXPs3SQwOpTbsQdzK6Dglxubf9lSTmRD3+2lIk1j1L1+Lf5BNiKN1Ebe645gRsj+edXjE4cM6DaYzz0jV3SBzkqUxUJ9FYj8kBMPjea4dyKKYdWPtO2K0w2+DjDDSoAxznK3zT7fTUxB79CwPrOrwClMFCzooLIOPUCP8QOtQmF9smXIKbU6KdwFrxHh+Sehab2Y5lEvNAjse3ERb1VN3f68U/DU20NkrCQuXlfceKvnzPii4pl09CaOG6htn4KcihkvORiEe8l5Qy+TdMfHmg4GZB'
            }
          ]
        }
        provisionVMAgent: true
      }
      secrets: []
      allowExtensionOperations: true
      requireGuestProvisionSignal: true
    }
    securityProfile: {
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
      securityType: 'TrustedLaunch'
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: '${virtualMachineScaleSets_myvmss_name_0.id}/networkInterfaces/myvms522aNic'
        }
      ]
    }
  }
}
