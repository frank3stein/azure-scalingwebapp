param virtualMachines_mylinuxvm_name string = 'mylinuxvm'
param disks_mylinuxvm_disk1_7ca48ba75e4c448c95f1add2bc095f86_externalid string = '/subscriptions/<YOUR-SUBSCRIPTION-ID>/resourceGroups/MY_RG_NEW/providers/Microsoft.Compute/disks/mylinuxvm_disk1_7ca48ba75e4c448c95f1add2bc095f86'
param networkInterfaces_mylinuxvmVMNic_externalid string = '/subscriptions/<YOUR-SUBSCRIPTION-ID>/resourceGroups/my_rg_new/providers/Microsoft.Network/networkInterfaces/mylinuxvmVMNic'

resource virtualMachines_mylinuxvm_name_resource 'Microsoft.Compute/virtualMachines@2025-04-01' = {
  name: virtualMachines_mylinuxvm_name
  location: 'eastus'
  zones: [
    '2'
  ]
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    hardwareProfile: {
      vmSize: 'Standard_B2s'
    }
    storageProfile: {
      imageReference: {
        publisher: 'Canonical'
        offer: 'ubuntu-24_04-lts'
        sku: 'server'
        version: 'latest'
      }
      osDisk: {
        osType: 'Linux'
        name: '${virtualMachines_mylinuxvm_name}_disk1_7ca48ba75e4c448c95f1add2bc095f86'
        createOption: 'FromImage'
        caching: 'ReadWrite'
        managedDisk: {
          storageAccountType: 'Premium_LRS'
          id: disks_mylinuxvm_disk1_7ca48ba75e4c448c95f1add2bc095f86_externalid
        }
        deleteOption: 'Delete'
        diskSizeGB: 30
      }
      dataDisks: []
      diskControllerType: 'SCSI'
    }
    osProfile: {
      computerName: virtualMachines_mylinuxvm_name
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
        patchSettings: {
          patchMode: 'ImageDefault'
          assessmentMode: 'ImageDefault'
        }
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
          id: networkInterfaces_mylinuxvmVMNic_externalid
        }
      ]
    }
  }
}
