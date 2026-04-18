
# Project Title

Project description goes here.

## Getting Started

Instructions for how to get a copy of the project running on your local machine.

### Dependencies

```
Examples here
```

### Installation

Step by step explanation of how to get a dev environment running.

List out the steps

```
Give an example here
```

## Testing

Explain the steps needed to run any automated tests

### Break Down Tests

Explain what each test does and why

```
Examples here
```

## Project Instructions

This section should contain all the student deliverables for this project.

## Built With

* [Item1](www.item1.com) - Description of item
* [Item2](www.item2.com) - Description of item
* [Item3](www.item3.com) - Description of item

Include all items used to build project.

## Security Review & Remediation

The following sensitive values were identified and removed before publishing to GitHub.

### Changes Made

| File | What was replaced |
|---|---|
| `README.md` | Subscription ID (×4), VM public IP (×2), container IP comment |
| `starter/HTMLMemoryCPUBurner/linuxvm.bicep` | Subscription ID (×2), SSH public key |
| `starter/HTMLMemoryCPUBurner/movedlinuxvm.bicep` | Subscription ID (×2), SSH public key |
| `starter/HTMLMemoryCPUBurner/vmss.bicep` | Subscription ID (×4), tenant ID, VMSS public IP, Key Vault key version, SSH public key (×2) |
| `starter/HTMLMemoryCPUBurner/appservice.bicep` | Subscription ID, email address (×3), `customDomainVerificationId` (×2) |
| `starter/HTMLMemoryCPUBurner/appservice.json` | Subscription ID (×2), SSH public key |

### Placeholders Used

Before deploying, replace the following placeholders with your own values:

* `<YOUR-SUBSCRIPTION-ID>` — your Azure subscription ID (`az account show --query id -o tsv`)
* `<YOUR-TENANT-ID>` — your Azure tenant ID (`az account show --query tenantId -o tsv`)
* `<YOUR-SSH-PUBLIC-KEY>` — your SSH public key (`cat ~/.ssh/id_rsa.pub`)
* `<YOUR-ALERT-EMAIL>` — email address for Azure Monitor alert action groups
* `<YOUR-DOMAIN-VERIFICATION-ID>` — custom domain verification token from your App Service
* `<VM_PUBLIC_IP>` / `<container-public-ip>` — public IPs assigned at deployment time

## Security Review & Remediation

The following sensitive values were identified and removed before publishing to GitHub.

### Changes Made

| File | What was replaced |
|---|---|
| `README.md` | Subscription ID (×4), VM public IP (×2), container IP comment |
| `starter/HTMLMemoryCPUBurner/linuxvm.bicep` | Subscription ID (×2), SSH public key |
| `starter/HTMLMemoryCPUBurner/movedlinuxvm.bicep` | Subscription ID (×2), SSH public key |
| `starter/HTMLMemoryCPUBurner/vmss.bicep` | Subscription ID (×4), tenant ID, VMSS public IP, Key Vault key version, SSH public key (×2) |
| `starter/HTMLMemoryCPUBurner/appservice.bicep` | Subscription ID, email address (×3), `customDomainVerificationId` (×2) |
| `starter/HTMLMemoryCPUBurner/appservice.json` | Subscription ID (×2), SSH public key |

### Placeholders Used

Before deploying, replace the following placeholders with your own values:

* `<YOUR-SUBSCRIPTION-ID>` — your Azure subscription ID (`az account show --query id -o tsv`)
* `<YOUR-TENANT-ID>` — your Azure tenant ID (`az account show --query tenantId -o tsv`)
* `<YOUR-SSH-PUBLIC-KEY>` — your SSH public key (`cat ~/.ssh/id_rsa.pub`)
* `<YOUR-ALERT-EMAIL>` — email address for Azure Monitor alert action groups
* `<YOUR-DOMAIN-VERIFICATION-ID>` — custom domain verification token from your App Service
* `<VM_PUBLIC_IP>` / `<container-public-ip>` — public IPs assigned at deployment time


## License

[License](LICENSE.txt)



## Commands to create Log Analytics Workspace and deploy ACI with Log Analytics integration

```bash
# Create workspace
az monitor log-analytics workspace create \
  --resource-group my_rg \
  --workspace-name myLogWorkspace \
  --location eastus


  # Get Workspace ID
WORKSPACE_ID=$(az monitor log-analytics workspace show \
  --resource-group my_rg \
  --workspace-name myLogWorkspace \
  --query customerId -o tsv)

# Get Workspace Key (Primary Shared Key)
WORKSPACE_KEY=$(az monitor log-analytics workspace get-shared-keys \
  --resource-group my_rg \
  --workspace-name myLogWorkspace \
  --query primarySharedKey -o tsv)

# Verify both
echo "Workspace ID: $WORKSPACE_ID"
echo "Workspace Key: $WORKSPACE_KEY"


az container create \
  --resource-group my_rg \
  --name myaci \
  --image evmlearning.azurecr.io/htmlmemorycpuburner:latest \
  --registry-login-server evmlearning.azurecr.io \
  --registry-username evmlearning \
  --registry-password $ACR_PASS \
  --cpu 1 \
  --memory 1.5 \
  --os-type Linux \
  --ip-address Public \
  --ports 80 \
  --location eastus \
  --log-analytics-workspace $WORKSPACE_ID \
  --log-analytics-workspace-key $WORKSPACE_KEY

# register the namespace for ACI if not already registered in the subscription, this is a one time operation per subscription. You need to run this before running the az container create command if ACI is not registered in the subscription.
az provider register --namespace Microsoft.ContainerInstance
# Registering is still on-going. You can monitor using 'az provider show -n Microsoft.ContainerInstance'

# problem with the image

"architecture": "arm64"   ❌ Your image
"os": "linux"             ✅ OS is correct

#ACI only supports linux/amd64, not linux/arm64.

# Step 1: Rebuild with correct platform
az acr login --name evmlearning

# on an Apple Silicon Mac (M1/M2/M3) which builds arm64 by default. Always use --platform linux/amd64 when building images for Azure.
docker buildx build --platform linux/amd64 \
  -t evmlearning.azurecr.io/htmlmemorycpuburner:latest \
  --push .



az container create \
  --resource-group my_rg \
  --name myaci \
  --image evmlearning.azurecr.io/htmlmemorycpuburner:latest \
  --registry-login-server evmlearning.azurecr.io \
  --registry-username evmlearning \
  --registry-password $ACR_PASS \
  --cpu 1 \
  --memory 1.5 \
  --os-type Linux \
  --ip-address Public \
  --ports 80 \
  --location eastus \
  --log-analytics-workspace $WORKSPACE_ID \
  --log-analytics-workspace-key $WORKSPACE_KEY \
  --restart-policy Always

# CPU utilization alert
az monitor metrics alert create \
  --name "High-CPU-Alert" \
  --resource-group my_rg \
  --scopes $(az container show --name myaci --resource-group my_rg --query id -o tsv) \
  --condition "avg CpuUsage > 80" \
  --description "Alert when CPU exceeds 80%"

# Memory utilization alert
az monitor metrics alert create \
  --name "High-Memory-Alert" \
  --resource-group my_rg \
  --scopes $(az container show --name myaci --resource-group my_rg --query id -o tsv) \
  --condition "avg MemoryUsage > 80" \
  --description "Alert when Memory exceeds 80%"


  # Live container logs
az container logs --resource-group my_rg --name myaci --follow
# <container-public-ip>

# Container events (lifecycle + restarts)
az container show \
  --resource-group my_rg \
  --name myaci \
  --query "containers[0].instanceView.events" \
  -o table

# Check restart count
az container show \
  --resource-group my_rg \
  --name myaci \
  --query "containers[0].instanceView.restartCount"

# provides the public IP address of the container instance, which can be used to access the application running inside the container.
az container show --resource-group my_rg --name myaci --query ipAddress.ip -o tsv


# export the json and compile to bicep

# Step 1: Export as ARM JSON
az group export \
  --resource-group my_rg \
  --resource-ids $(az container show --resource-group my_rg --name myaci --query id -o tsv) \
  > main.json

# Step 2: Convert ARM JSON to Bicep
az bicep decompile --file main.json


# Check what files you currently have
ls

# Download the bicep file I generated and save it as aci.bicep
cat > aci.bicep << 'EOF'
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
EOF

az bicep build --file aci.bicep

```


```kusto
-- Container restart events (resource exhaustion)
ContainerEvent_CL
| where Message contains "OOMKilled" or Message contains "restart"
| project TimeGenerated, Message, ContainerName_s
| order by TimeGenerated desc

-- CPU utilization over time
Perf
| where ObjectName == "Container" and CounterName == "% Processor Time"
| summarize avg(CounterValue) by bin(TimeGenerated, 5m), InstanceName
| render timechart

-- Memory utilization over time
Perf
| where ObjectName == "Container" and CounterName == "Memory Working Set"
| summarize avg(CounterValue) by bin(TimeGenerated, 5m), InstanceName
| render timechart

-- Container lifecycle events
ContainerEvent_CL
| project TimeGenerated, Message, Reason_s, ContainerName_s
| order by TimeGenerated desc
```


```bash
# Stage 3  Azure Container Apps (ACA)

az provider register --namespace Microsoft.App
az provider register --namespace Microsoft.OperationalInsights

# Verify
az provider show --namespace Microsoft.App --query registrationState -o tsv

# Step 1: Create a Container Apps Environment
az containerapp env create \
  --name myaca-env \
  --resource-group my_rg \
  --location eastus

# Step 2: Deploy the Container App

az containerapp create \
  --name mycontainerapp \
  --resource-group my_rg \
  --environment myaca-env \
  --image evmlearning.azurecr.io/htmlmemorycpuburner:latest \
  --registry-server evmlearning.azurecr.io \
  --registry-username evmlearning \
  --registry-password $ACR_PASS \
  --cpu 0.5 \
  --memory 1.0Gi \
  --min-replicas 0 \
  --max-replicas 4 \
  --ingress external \
  --target-port 80

# domain
az containerapp show \
  --name mycontainerapp \
  --resource-group my_rg \
  --query "properties.configuration.ingress.fqdn" \
  -o tsv

# mycontainerapp.<env-id>.eastus.azurecontainerapps.io

# static ip
az containerapp env show \
  --name myaca-env \
  --resource-group my_rg \
  --query "properties.staticIp" \
  -o tsv

  # Get URL and curl it to test
URL=$(az containerapp show \
  --name mycontainerapp \
  --resource-group my_rg \
  --query "properties.configuration.ingress.fqdn" \
  -o tsv)

curl https://$URL

# open in the browser (Mac)
open https://$URL

# CPU Scaling at 50% utilization
az containerapp update \
  --name mycontainerapp \
  --resource-group my_rg \
  --min-replicas 1 \
  --max-replicas 4 \
  --scale-rule-name cpu-scaling \
  --scale-rule-type cpu \
  --scale-rule-metadata type=Utilization value=50

# export to bicep
ACA_ID=$(az containerapp show --name mycontainerapp --resource-group my_rg --query id -o tsv)
az group export --name my_rg --resource-ids $ACA_ID > aca.json
az bicep decompile --file aca.json
az bicep build --file aca.bicep
```


```bash
# Stage 4 — App Service with Deployment Slots

# Step 1: Create App Service Plan (Premium V3 P0V3)
az appservice plan create \
  --name myappplan \
  --resource-group my_rg \
  --location eastus \
  --sku P0V3 \
  --is-linux

# Check available SKUs in your region
az appservice list-locations --sku B1 -o table

# Or request quota increase via Azure Portal
# Portal → Subscriptions → Usage + Quotas → Request Increase

# Instead using basic
az appservice plan create \
  --name myappplan \
  --resource-group my_rg \
  --location eastus \
  --sku B1 \
  --is-linux



# Step 2: Create the Web App with managed identity for ACR
az webapp create \
  --name mywebapp-evmlearning \
  --resource-group my_rg \
  --plan myappplan \
  --container-image-name evmlearning.azurecr.io/htmlmemorycpuburner:latest


# Assign system-managed identity
az webapp identity assign --name mywebapp-evmlearning --resource-group my_rg

# Grant the identity AcrPull role on ACR
PRINCIPAL_ID=$(az webapp identity show --name mywebapp-evmlearning --resource-group my_rg --query principalId -o tsv)

# Step 3: Get Principal ID & ACR ID
PRINCIPAL_ID=$(az webapp identity show \
  --name mywebapp-evmlearning \
  --resource-group my_rg \
  --query principalId -o tsv)

ACR_ID=$(az acr show \
  --name evmlearning \
  --query id -o tsv)

# Step 4: Grant AcrPull Role
az role assignment create \
  --assignee $PRINCIPAL_ID \
  --role AcrPull \
  --scope $ACR_ID

# Step 5: Get URL
az webapp show \
  --name mywebapp-evmlearning \
  --resource-group my_rg \
  --query defaultHostName -o tsv

# the url of the site
mywebapp-evmlearning.azurewebsites.net

# if image is not being pulled successfully
# Enable admin on ACR
az acr update --name evmlearning --admin-enabled true

# Set registry credentials on the web app
az webapp config container set \
  --name mywebapp-evmlearning \
  --resource-group my_rg \
  --container-image-name evmlearning.azurecr.io/htmlmemorycpuburner:latest \
  --container-registry-url https://evmlearning.azurecr.io \
  --container-registry-user evmlearning \
  --container-registry-password $ACR_PASS

# ACR Integration via identity is the recommended approach, but if you want to set the credentials directly as app settings, you can do that as well. This is less secure and not recommended for production, but can be used for testing or demo purposes.
az webapp config appsettings set \
  --name mywebapp-evmlearning \
  --resource-group my_rg \
  --settings \
    DOCKER_REGISTRY_SERVER_URL=https://evmlearning.azurecr.io \
    DOCKER_REGISTRY_SERVER_USERNAME=evmlearning \
    DOCKER_REGISTRY_SERVER_PASSWORD=$ACR_PASS

# restart the web app to apply changes
az webapp restart \
  --name mywebapp-evmlearning \
  --resource-group my_rg

# check the logs to verify the image is being pulled and the app is running
az webapp log tail \
  --name mywebapp-evmlearning \
  --resource-group my_rg

# issue fixed

# most secure way for future reference
# 1. Verify role assignment exists
PRINCIPAL_ID=$(az webapp identity show \
  --name mywebapp-evmlearning \
  --resource-group my_rg \
  --query principalId -o tsv)

ACR_ID=$(az acr show --name evmlearning --query id -o tsv)

az role assignment create \
  --assignee $PRINCIPAL_ID \
  --role AcrPull \
  --scope $ACR_ID

# 2. Tell the web app to use managed identity for ACR
az webapp config set \
  --name mywebapp-evmlearning \
  --resource-group my_rg \
  --generic-configurations '{"acrUseManagedIdentityCreds": true}'

# 3. Restart
az webapp restart \
  --name mywebapp-evmlearning \
  --resource-group my_rg





# Step 3: Configure autoscale
# do this in azure portal demo to show the UI experience for autoscale configuration. You can also do it via CLI but it's more complex and less intuitive.

# screenshot of the autoscale


# Get App Service Plan ID
PLAN_ID=$(az appservice plan show \
  --name myappplan \
  --resource-group my_rg \
  --query id -o tsv)

# Create CPU alert on the plan
az monitor metrics alert create \
  --name "High-CPU-Alert" \
  --resource-group my_rg \
  --scopes $PLAN_ID \
  --condition "avg CpuPercentage > 90" \
  --window-size 10m \
  --evaluation-frequency 10m \
  --severity 2 \
  --description "Alert when CPU exceeds 90% for 10 minutes"

# Step 2: Get Action Group ID
ACTION_GROUP_ID=$(az monitor action-group show \
  --name mywebapp-evmlearning-cpuload \
  --resource-group my_rg \
  --query id -o tsv)

  # Step 3: Create Alert with Action Group
az monitor metrics alert create \
  --name "High-CPU-Alert" \
  --resource-group my_rg \
  --scopes $PLAN_ID \
  --condition "avg CpuPercentage > 90" \
  --window-size 10m \
  --evaluation-frequency 10m \
  --severity 2 \
  --description "Alert when CPU exceeds 90% for 10 minutes" \
  --action $ACTION_GROUP_ID

# Step 4: Create alert — Portal: Monitor → Alerts → New alert rule:

# Step 5: Create staging deployment slot

az webapp deployment slot create \
  --name mywebapp-evmlearning \
  --resource-group my_rg \
  --slot staging \
  --configuration-source mywebapp-evmlearning

# Export bicep directly from CLI
az group export \
  --resource-group my_rg \
  --resource-ids \
    $(az webapp show --name mywebapp-evmlearning --resource-group my_rg --query id -o tsv) \
    $(az appservice plan show --name myappplan --resource-group my_rg --query id -o tsv) \
  > template.json

# Decompile to Bicep
az bicep decompile --file template.json

# Validate
az bicep build --file template.bicep


# Stage 5 Virtual Machines (IaaS)

#1- Create VM
az vm create \
  --resource-group my_rg \
  --name mylinuxvm \
  --image Ubuntu2204 \
  --size Standard_B2s \
  --admin-username evmlearning \
  --generate-ssh-keys \
  --zone 1 \
  --security-type TrustedLaunch \
  --os-disk-size-gb 30 \
  --storage-sku Premium_LRS \
  --location eastus

# Open ports
az vm open-port --resource-group my_rg --name mylinuxvm --port 22
az vm open-port --resource-group my_rg --name mylinuxvm --port 8000 --priority 1100

# get the public IP of the VM to connect to it
az vm show \
  --resource-group my_rg \
  --name mylinuxvm \
  --show-details \
  --query publicIps -o tsv


# alternative, create the ip through the console
# Create a named public IP
az network public-ip create \
  --resource-group my_rg \
  --name myPublicIP \
  --location eastus

# Then reference it by name
az vm create \
  --resource-group my_rg \
  --name mylinuxvm \
  --image Ubuntu2204 \
  --size Standard_B2s \
  --admin-username evmlearning \
  --generate-ssh-keys \
  --zone 1 \
  --security-type TrustedLaunch \
  --os-disk-size-gb 30 \
  --storage-sku Premium_LRS \
  --public-ip-address myPublicIP \
  --location eastus

# if getting errors, chabge the name of the image, to the precise image name

az vm create \
  --resource-group my_rg \
  --name mylinuxvm \
  --image Canonical:ubuntu-24_04-lts:server:latest \
  --size Standard_B2s \
  --admin-username evmlearning \
  --generate-ssh-keys \
  --zone 1 \
  --security-type TrustedLaunch \
  --os-disk-size-gb 30 \
  --storage-sku Premium_LRS \
  --os-disk-delete-option Delete \
  --location eastus


# using zone 2 as zone 1 has capacity issues
az vm create \
  --resource-group my_rg \
  --name mylinuxvm \
  --image Canonical:ubuntu-24_04-lts:server:latest \
  --size Standard_B2s \
  --admin-username evmlearning \
  --ssh-key-values ~/.ssh/id_rsa.pub \
  --zone 2 \
  --security-type TrustedLaunch \
  --os-disk-size-gb 30 \
  --storage-sku Premium_LRS \
  --os-disk-delete-option Delete \
  --location eastus

az vm open-port --resource-group my_rg --name mylinuxvm --port 22
az vm open-port --resource-group my_rg --name mylinuxvm --port 8000 --priority 1100

# Public ip
# get the public IP of the VM to connect to it
az vm show \
  --resource-group my_rg \
  --name mylinuxvm \
  --show-details \
  --query publicIps -o tsv
<VM_PUBLIC_IP>

ssh evmlearning@<VM_PUBLIC_IP>

# docker install
sudo apt update
sudo apt install -y docker.io

# Start and enable Docker service
sudo systemctl start docker
sudo systemctl enable docker

# Add your user to docker group (avoid needing sudo)
sudo usermod -aG docker $USER

# Apply group change without logging out
newgrp docker

# install azure cli 
 curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash

#login 
az login

docker run -d -p 8000:80 evmlearning.azurecr.io/htmlmemorycpuburner:latest

# resize the VM if you want more resources
az vm resize --resource-group my_rg --name mylinuxvm --size Standard_B2ms

az group create --name my_rg_new --location eastus

# Moving the VM requires moving all associated resources (NIC, NSG, Public IP, Disks) together. First, get the IDs of all these resources.
# Get VM ID
VM_ID=$(az vm show --resource-group my_rg --name mylinuxvm --query id -o tsv)

# Get NIC ID
NIC_ID=$(az vm show --resource-group my_rg --name mylinuxvm --query "networkProfile.networkInterfaces[0].id" -o tsv)

# Get OS Disk ID
DISK_ID=$(az vm show --resource-group my_rg --name mylinuxvm --query "storageProfile.osDisk.managedDisk.id" -o tsv)

# Get Public IP ID
IP_ID=$(az network public-ip show --resource-group my_rg --name myPublicIP --query id -o tsv)

# Get NSG ID
NSG_ID=$(az network nsg list --resource-group my_rg --query "[0].id" -o tsv)

# Verify all IDs
echo "VM: $VM_ID"
echo "NIC: $NIC_ID"
echo "DISK: $DISK_ID"
echo "IP: $IP_ID"
echo "NSG: $NSG_ID"

# Create the destination resource group first
az group create --name my_rg_new --location eastus


# move the VM and all associated resources to the new resource group
az resource move \
  --destination-group my_rg_new \
  --ids $VM_ID $NIC_ID $DISK_ID $IP_ID $NSG_ID


# Stage 6 Configure Customer-Managed Key (CMK) disk encryption ( each step depends on the previous one, so do them in order)

az provider register --namespace Microsoft.KeyVault

# Wait for registration
az provider show --namespace Microsoft.KeyVault --query registrationState -o tsv

# Create key vault and key
az keyvault create \
  --name mykeyvault-evmlearning \
  --resource-group my_rg_new \
  --location eastus \
  --enable-purge-protection \
  --retention-days 7

# need this to set the access policy for the disk encryption set later
az ad signed-in-user show --query id -o tsv

# 1. Assign yourself rights to create keys
az role assignment create \
  --role "Key Vault Crypto Officer" \
  --assignee $(az ad signed-in-user show --query id -o tsv) \
  --scope /subscriptions/<YOUR-SUBSCRIPTION-ID>/resourcegroups/my_rg_new/providers/Microsoft.KeyVault/vaults/mykeyvault-evmlearning

# 2. Assign DES identity rights to use the key
az role assignment create \
  --role "Key Vault Crypto Service Encryption User" \
  --assignee $DES_PRINCIPAL \
  --scope /subscriptions/<YOUR-SUBSCRIPTION-ID>/resourcegroups/my_rg_new/providers/Microsoft.KeyVault/vaults/mykeyvault-evmlearning


# 3. Wait ~1-2 min for propagation, then create the key
az keyvault key create \
  --vault-name mykeyvault-evmlearning \
  --name mydiskkey \
  --kty RSA

# 4. Get the key URL
KEY_URL=$(az keyvault key show \
  --vault-name mykeyvault-evmlearning \
  --name mydiskkey \
  --query key.kid -o tsv)

# Create Disk Encryption Set

az disk-encryption-set create \
  --name mydiskencset \
  --resource-group my_rg_new \
  --location eastus \
  --key-url $(az keyvault key show \
    --vault-name mykeyvault-evmlearning \
    --name mydiskkey \
    --query key.kid -o tsv) \
  --source-vault mykeyvault-evmlearning

# Grant DES Access to Key Vault

DES_PRINCIPAL=$(az disk-encryption-set show \
  --name mydiskencset \
  --resource-group my_rg_new \
  --query identity.principalId -o tsv)

az keyvault set-policy \
  --name mykeyvault-evmlearning \
  --object-id $DES_PRINCIPAL \
  --key-permissions wrapKey unwrapKey get

# Create Encrypted Data Disk

# az disk create \
#   --resource-group my_rg_new \
#   --name myencrypteddisk \
#   --size-gb 8 \
#   --disk-encryption-set mydiskencset \
#   --location eastus

# Attach Disk to VM

# az vm disk attach \
#   --resource-group my_rg_new \
#   --vm-name mylinuxvm \
#   --name myencrypteddisk


# 1. Get your DES id
DES_ID=$(az disk-encryption-set show \
  --name mydiskencset \
  --resource-group my_rg_new \
  --query id -o tsv)

# 2. Recreate the disk in zone 2
az disk create \
  --resource-group my_rg_new \
  --name myencrypteddisk-z2 \
  --size-gb 8 \
  --zone 2 \
  --disk-encryption-set mydiskencset \
  --sku Premium_LRS

# 3. Attach it
az vm disk attach \
  --resource-group my_rg_new \
  --vm-name mylinuxvm \
  --name myencrypteddisk-z2

# # Verify the disk
az vm show \
  --resource-group my_rg_new \
  --name mylinuxvm \
  --query "storageProfile.dataDisks" \
  -o table


# how to save snapshot of the disk and create a new disk from it# Snapshot the old disk first
az snapshot create \
  --resource-group my_rg_new \
  --name myencrypteddisk-snap \
  --source myencrypteddisk \
  --zone 2                        # snapshots support zone targeting

# Then create new disk from snapshot
az disk create \
  --resource-group my_rg_new \
  --name myencrypteddisk-z2 \
  --source myencrypteddisk-snap \
  --zone 2 \
  --disk-encryption-set $DES_ID \
  --sku Premium_LRS

# ssh and verify 
ssh azureuser@<VM_PUBLIC_IP>
lsblk                          # confirm new disk visible (e.g. /dev/sdc)
sudo mkfs.ext4 /dev/sdc
sudo mkdir /mnt/encrypteddisk
sudo mount /dev/sdc /mnt/encrypteddisk
df -h                          # screenshot this output


# Stage 6 Virtual Machine Scale Sets (VMSS)
# Deallocate and generalize the VM from Stage 5
az vm deallocate --resource-group my_rg_new --name mylinuxvm
az vm generalize --resource-group my_rg_new --name mylinuxvm

# Create Azure Compute Gallery
az sig create --gallery-name myGallery --resource-group my_rg_new --location eastus

# Create image definition
az sig image-definition create \
  --gallery-name myGallery \
  --resource-group my_rg_new \
  --gallery-image-definition myAppImage \
  --publisher myPublisher \
  --offer myOffer \
  --sku mySku \
  --os-type Linux \
  --os-state Generalized \
  --hyper-v-generation V2 \
  --features SecurityType=TrustedLaunch \
  --location eastus

# Create image version from the VM
az sig image-version create \
  --gallery-name myGallery \
  --resource-group my_rg_new \
  --gallery-image-definition myAppImage \
  --gallery-image-version 1.0.0 \
  --virtual-machine /subscriptions/<YOUR-SUBSCRIPTION-ID>/resourceGroups/my_rg_new/providers/Microsoft.Compute/virtualMachines/mylinuxvm \
  --location eastus

# Get image ID
IMAGE_ID=$(az sig image-version show \
  --gallery-name myGallery \
  --resource-group my_rg_new \
  --gallery-image-definition myAppImage \
  --gallery-image-version 1.0.0 \
  --query id -o tsv)

# Verify image ID
echo $IMAGE_ID

# Create VMSS
az vmss create \
  --resource-group my_rg_new \
  --name myvmss \
  --image $IMAGE_ID \
  --vm-sku Standard_B2s \
  --instance-count 1 \
  --admin-username evmlearning \
  --ssh-key-values ~/.ssh/id_rsa.pub \
  --security-type TrustedLaunch \
  --location eastus \
  --public-ip-address myvmss-pip \
  --lb myvmss-lb \
  --backend-pool-name myvmss-pool

# Step 3: Configure Load Balancer
# In the Portal: Load Balancer → Health probes → add probe on port 8000 (HTTP). Then Load balancing rules → Frontend port 80 → Backend port 8000.

# Get VMSS ID
VMSS_ID=$(az vmss show \
  --resource-group my_rg_new \
  --name myvmss \
  --query id -o tsv)

# Verify
echo $VMSS_ID

# Create autoscale profile
az monitor autoscale create \
  --resource $VMSS_ID \
  --resource-group my_rg_new \
  --name myvmss-autoscale \
  --min-count 1 \
  --max-count 6 \
  --count 1

# Scale OUT rule - add instance when CPU > 70%
az monitor autoscale rule create \
  --autoscale-name myvmss-autoscale \
  --resource-group my_rg_new \
  --condition "Percentage CPU > 70 avg 5m" \
  --scale out 1 \
  --cooldown 5

# Scale IN rule - remove instance when CPU < 30%
az monitor autoscale rule create \
  --autoscale-name myvmss-autoscale \
  --resource-group my_rg_new \
  --condition "Percentage CPU < 30 avg 7m" \
  --scale in 1 \
  --cooldown 7

# show ip
az network public-ip show \
  --resource-group my_rg_new \
  --name myvmss-pip \
  --query ipAddress \
  -o tsv

# Find the NSG attached to your VMSS NIC/subnet
az network nsg list --resource-group my_rg_new -o table


# Allow port 8000 (app)
az network nsg rule create \
  --resource-group my_rg_new \
  --nsg-name myvmssNSG \
  --name Allow8000 \
  --protocol Tcp \
  --direction Inbound \
  --priority 1010 \
  --source-address-prefix '*' \
  --destination-port-range 8000 \
  --access Allow

# Allow port 80 (LB frontend)
az network nsg rule create \
  --resource-group my_rg_new \
  --nsg-name myvmssNSG \
  --name Allow80 \
  --protocol Tcp \
  --direction Inbound \
  --priority 1020 \
  --source-address-prefix '*' \
  --destination-port-range 80 \
  --access Allow

# Run to find nic 

az network nic list \
  --resource-group my_rg_new \
  --query "[?contains(name, 'myvmss')].name" \
  -o tsv

# Create public IP
az network public-ip create \
  --resource-group my_rg_new \
  --name myvmss-instance-pip \
  --sku Standard \
  --location eastus

# Assign to the NIC
az network nic ip-config update \
  --resource-group my_rg_new \
  --nic-name <NIC_NAME_FROM_ABOVE> \
  --name ipconfig1 \
  --public-ip-address myvmss-instance-pip

# Get the IP
az network public-ip show \
  --resource-group my_rg_new \
  --name myvmss-pip \
  --query ipAddress -o tsv


# VMSS doesnt show
# Delete current VMSS
az vmss delete --resource-group my_rg_new --name myvmss

# Recreate in Uniform mode (add --orchestration-mode Uniform)
az vmss create \
  --resource-group my_rg_new \
  --name myvmss \
  --image $IMAGE_ID \
  --vm-sku Standard_B1s \
  --instance-count 1 \
  --admin-username azureuser \
  --generate-ssh-keys \
  --security-type TrustedLaunch \
  --location eastus \
  --public-ip-address myvmss-pip \
  --lb myvmss-lb \
  --backend-pool-name myvmss-pool \
  --orchestration-mode Uniform


# Get the VMSS subnet
SUBNET_ID=$(az vmss show \
  --resource-group my_rg_new \
  --name myvmss \
  --query "virtualMachineProfile.networkProfile.networkInterfaceConfigurations[0].ipConfigurations[0].subnet.id" \
  -o tsv)

echo $SUBNET_ID

# Extract vnet and subnet names from the ID
VNET_NAME=$(echo $SUBNET_ID | cut -d'/' -f9)
SUBNET_NAME=$(echo $SUBNET_ID | cut -d'/' -f11)

echo "VNet: $VNET_NAME"
echo "Subnet: $SUBNET_NAME"

# Attach NSG to subnet
az network vnet subnet update \
  --resource-group my_rg_new \
  --vnet-name $VNET_NAME \
  --name $SUBNET_NAME \
  --network-security-group myvmssNSG


# SSH into the instance via LB
ssh evmlearning@$(az network public-ip show \
  --resource-group my_rg_new \
  --name myvmss-pip \
  --query ipAddress -o tsv) -p 50000

# Check if docker is running
docker ps

# Login to ACR
az login
az acr login --name evmlearning

# Run the container
docker run -d -p 8000:80 evmlearning.azurecr.io/htmlmemorycpuburner:latest

# Verify it's running
docker ps

# Test locally
curl http://localhost:8000

# Stage 6 VMSS with CMK
# 1. Create New Resource Group
az group create --name my_rg_new --location eastus

# 2. Move VM Resources to New RG
VM_ID=$(az vm show --resource-group my_rg --name mylinuxvm --query id -o tsv)
NIC_ID=$(az vm show --resource-group my_rg --name mylinuxvm --query "networkProfile.networkInterfaces[0].id" -o tsv)
DISK_ID=$(az vm show --resource-group my_rg --name mylinuxvm --query "storageProfile.osDisk.managedDisk.id" -o tsv)
IP_ID=$(az network public-ip show --resource-group my_rg --name myPublicIP --query id -o tsv)
NSG_ID=$(az network nsg list --resource-group my_rg --query "[0].id" -o tsv)

az resource move \
  --destination-group my_rg_new \
  --ids $VM_ID $NIC_ID $DISK_ID $IP_ID $NSG_ID

# 3. Create Key Vault & Disk Encryption
az provider register --namespace Microsoft.KeyVault

az keyvault create \
  --name mykeyvault-evmlearning \
  --resource-group my_rg_new \
  --location eastus \
  --enable-purge-protection \
  --retention-days 7

az keyvault key create \
  --vault-name mykeyvault-evmlearning \
  --name mydiskkey \
  --kty RSA

az disk-encryption-set create \
  --name mydiskencset \
  --resource-group my_rg_new \
  --location eastus \
  --key-url $(az keyvault key show \
    --vault-name mykeyvault-evmlearning \
    --name mydiskkey \
    --query key.kid -o tsv) \
  --source-vault mykeyvault-evmlearning

DES_PRINCIPAL=$(az disk-encryption-set show \
  --name mydiskencset \
  --resource-group my_rg_new \
  --query identity.principalId -o tsv)

az keyvault set-policy \
  --name mykeyvault-evmlearning \
  --object-id $DES_PRINCIPAL \
  --key-permissions wrapKey unwrapKey get

az disk create \
  --resource-group my_rg_new \
  --name myencrypteddisk \
  --size-gb 8 \
  --disk-encryption-set mydiskencset \
  --location eastus

az vm disk attach \
  --resource-group my_rg_new \
  --vm-name mylinuxvm \
  --name myencrypteddisk

# 4. Create Image Gallery
az sig create \
  --gallery-name myGallery \
  --resource-group my_rg_new \
  --location eastus

az sig image-definition create \
  --gallery-name myGallery \
  --resource-group my_rg_new \
  --gallery-image-definition myAppImage \
  --publisher myPublisher \
  --offer myOffer \
  --sku mySku \
  --os-type Linux \
  --os-state Generalized \
  --hyper-v-generation V2 \
  --features SecurityType=TrustedLaunch \
  --location eastus

# Generalize VM (irreversible!)
az vm generalize \
  --resource-group my_rg_new \
  --name mylinuxvm

az sig image-version create \
  --gallery-name myGallery \
  --resource-group my_rg_new \
  --gallery-image-definition myAppImage \
  --gallery-image-version 1.0.0 \
  --virtual-machine /subscriptions/<YOUR-SUBSCRIPTION-ID>/resourceGroups/my_rg_new/providers/Microsoft.Compute/virtualMachines/mylinuxvm \
  --location eastus

# 5. Create VMSS
IMAGE_ID=$(az sig image-version show \
  --gallery-name myGallery \
  --resource-group my_rg_new \
  --gallery-image-definition myAppImage \
  --gallery-image-version 1.0.0 \
  --query id -o tsv)

az vmss create \
  --resource-group my_rg_new \
  --name myvmss \
  --image $IMAGE_ID \
  --vm-sku Standard_D2s_v3 \
  --instance-count 1 \
  --admin-username evmlearning \
  --ssh-key-values ~/.ssh/id_rsa.pub \
  --security-type TrustedLaunch \
  --location eastus \
  --public-ip-address myvmss-pip \
  --lb myvmss-lb \
  --backend-pool-name myvmss-pool \
  --orchestration-mode Uniform

# 6. Configure Autoscale

VMSS_ID=$(az vmss show --resource-group my_rg_new --name myvmss --query id -o tsv)

az monitor autoscale create \
  --resource $VMSS_ID \
  --resource-group my_rg_new \
  --name myvmss-autoscale \
  --min-count 1 \
  --max-count 6 \
  --count 1

az monitor autoscale rule create \
  --autoscale-name myvmss-autoscale \
  --resource-group my_rg_new \
  --condition "Percentage CPU > 70 avg 5m" \
  --scale out 1 \
  --cooldown 5

az monitor autoscale rule create \
  --autoscale-name myvmss-autoscale \
  --resource-group my_rg_new \
  --condition "Percentage CPU < 30 avg 7m" \
  --scale in 1 \
  --cooldown 7

# 7. Configure NSG & Load Balancer

# Open ports on NSG
az network nsg rule create \
  --resource-group my_rg_new \
  --nsg-name myvmssNSG \
  --name allow-http \
  --priority 100 \
  --protocol Tcp \
  --destination-port-ranges 80 \
  --access Allow \
  --direction Inbound

az network nsg rule create \
  --resource-group my_rg_new \
  --nsg-name myvmssNSG \
  --name allow-8000 \
  --priority 101 \
  --protocol Tcp \
  --destination-port-ranges 8000 \
  --access Allow \
  --direction Inbound

# Attach NSG to VMSS subnet
SUBNET_ID=$(az vmss show \
  --resource-group my_rg_new \
  --name myvmss \
  --query "virtualMachineProfile.networkProfile.networkInterfaceConfigurations[0].ipConfigurations[0].subnet.id" \
  -o tsv)

VNET_NAME=$(echo $SUBNET_ID | cut -d'/' -f9)
SUBNET_NAME=$(echo $SUBNET_ID | cut -d'/' -f11)

az network vnet subnet update \
  --resource-group my_rg_new \
  --vnet-name $VNET_NAME \
  --name $SUBNET_NAME \
  --network-security-group myvmssNSG

# Add health probe
az network lb probe create \
  --resource-group my_rg_new \
  --lb-name myvmss-lb \
  --name http-probe \
  --protocol Http \
  --port 8000 \
  --path /

# Update LB rule to use probe
az network lb rule update \
  --resource-group my_rg_new \
  --lb-name myvmss-lb \
  --name LBRule \
  --probe-name http-probe


# 8. Start App on VMSS Instances

# SSH in via LB NAT
ssh evmlearning@$(az network public-ip show \
  --resource-group my_rg_new \
  --name myvmss-pip \
  --query ipAddress -o tsv) -p 50000

# Inside the VM
az acr login --name evmlearning
docker run -d -p 8000:80 evmlearning.azurecr.io/htmlmemorycpuburner:latest
```

