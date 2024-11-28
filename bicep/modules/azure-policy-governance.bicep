targetScope = 'subscription'

@description('List of approved Azure regions for data residency compliance.')
param allowedLocations array

// Built-in Policy Definition IDs
var allowedLocationsPolicyId = '/providers/Microsoft.Authorization/policyDefinitions/e56962a6-4747-49cd-b67b-bf8b01975c4c'
var secureTransferStoragePolicyId = '/providers/Microsoft.Authorization/policyDefinitions/404c3081-a854-4457-ae30-26a93ef643f9'
var requireOwnerTagPolicyId = '/providers/Microsoft.Authorization/policyDefinitions/871b6d14-10aa-478d-b590-94f262ecfa99'

resource assignAllowedLocations 'Microsoft.Authorization/policyAssignments@2023-04-01' = {
  name: 'enforce-allowed-regions'
  properties: {
    displayName: 'Enforce Approved Azure Regions (Data Residency)'
    policyDefinitionId: allowedLocationsPolicyId
    enforcementMode: 'Default'
    parameters: {
      listOfAllowedLocations: {
        value: allowedLocations
      }
    }
  }
}

resource assignSecureTransfer 'Microsoft.Authorization/policyAssignments@2023-04-01' = {
  name: 'enforce-storage-https-only'
  properties: {
    displayName: 'Require HTTPS Secure Transfer on All Storage Accounts'
    policyDefinitionId: secureTransferStoragePolicyId
    enforcementMode: 'Default'
  }
}

resource assignRequireOwnerTag 'Microsoft.Authorization/policyAssignments@2023-04-01' = {
  name: 'require-owner-tag'
  properties: {
    displayName: 'Require Owner Tag on Resource Groups'
    policyDefinitionId: requireOwnerTagPolicyId
    enforcementMode: 'DoNotEnforce' // Audit first before blocking deployments
    parameters: {
      tagName: {
        value: 'Owner'
      }
    }
  }
}
