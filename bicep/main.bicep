targetScope = 'subscription'

@description('Primary Azure region for the landing zone deployment.')
param location string = 'uaecentral'

@description('Short environment code used in resource naming (e.g., prod, stg).')
@allowed([
  'prod'
  'stg'
  'dev'
])
param environment string = 'prod'

@description('Organization prefix for globally unique names.')
@minLength(2)
@maxLength(8)
param orgPrefix string = 'corp'

@description('Hub VNet address space.')
param hubAddressPrefix string = '10.20.0.0/16'

@description('Production Spoke VNet address space.')
param spokeAddressPrefix string = '10.21.0.0/16'

@description('Allowed corporate management public IP CIDR for Bastion/Admin access.')
param corpManagementCidr string

@description('Mandatory resource tags applied across all deployed resources.')
param commonTags object = {
  Environment: environment
  ManagedBy: 'Bicep-IaC'
  CostCenter: 'IT-Infrastructure'
  Owner: 'Infrastructure-Team'
}

var rgHubName = 'rg-${orgPrefix}-hub-net-${environment}'
var rgSpokeName = 'rg-${orgPrefix}-spoke-app-${environment}'
var rgOpsName = 'rg-${orgPrefix}-ops-sec-${environment}'

resource rgHub 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: rgHubName
  location: location
  tags: commonTags
}

resource rgSpoke 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: rgSpokeName
  location: location
  tags: commonTags
}

resource rgOps 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: rgOpsName
  location: location
  tags: commonTags
}

module monitoringBackup './modules/monitoring-backup.bicep' = {
  name: 'deploy-ops-monitoring-backup'
  scope: rgOps
  params: {
    location: location
    orgPrefix: orgPrefix
    environment: environment
    tags: commonTags
  }
}

module nsgBaseline './modules/nsg-baseline.bicep' = {
  name: 'deploy-nsg-baseline'
  scope: rgSpoke
  params: {
    location: location
    orgPrefix: orgPrefix
    environment: environment
    corpManagementCidr: corpManagementCidr
    logAnalyticsWorkspaceId: monitoringBackup.outputs.logAnalyticsWorkspaceId
    tags: commonTags
  }
}

module hubVnet './modules/hub-vnet.bicep' = {
  name: 'deploy-hub-vnet'
  scope: rgHub
  params: {
    location: location
    orgPrefix: orgPrefix
    environment: environment
    hubAddressPrefix: hubAddressPrefix
    logAnalyticsWorkspaceId: monitoringBackup.outputs.logAnalyticsWorkspaceId
    tags: commonTags
  }
}

module spokeVnet './modules/spoke-vnet.bicep' = {
  name: 'deploy-spoke-vnet'
  scope: rgSpoke
  params: {
    location: location
    orgPrefix: orgPrefix
    environment: environment
    spokeAddressPrefix: spokeAddressPrefix
    hubVnetId: hubVnet.outputs.hubVnetId
    hubVnetName: hubVnet.outputs.hubVnetName
    hubResourceGroupName: rgHubName
    appNsgId: nsgBaseline.outputs.appNsgId
    dataNsgId: nsgBaseline.outputs.dataNsgId
    tags: commonTags
  }
}

module policyGovernance './modules/azure-policy-governance.bicep' = {
  name: 'deploy-policy-governance'
  params: {
    allowedLocations: [
      location
      'uaenorth'
      'qatarcentral'
    ]
  }
}

output hubVnetId string = hubVnet.outputs.hubVnetId
output spokeVnetId string = spokeVnet.outputs.spokeVnetId
output logAnalyticsWorkspaceId string = monitoringBackup.outputs.logAnalyticsWorkspaceId
output recoveryVaultId string = monitoringBackup.outputs.recoveryVaultId
