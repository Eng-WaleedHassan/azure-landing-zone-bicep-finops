using '../main.bicep'

param location = 'uaecentral'
param environment = 'prod'
param orgPrefix = 'ent'
param hubAddressPrefix = '10.20.0.0/16'
param spokeAddressPrefix = '10.21.0.0/16'
param corpManagementCidr = '198.51.100.10/32'
param commonTags = {
  Environment: 'prod'
  ManagedBy: 'Bicep-IaC'
  CostCenter: 'IT-Core-Infra'
  Owner: 'Waleed-Hassan'
  BackupTier: 'Gold'
}
