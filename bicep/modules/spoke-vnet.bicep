param location string
param orgPrefix string
param environment string
param spokeAddressPrefix string
param hubVnetId string
param hubVnetName string
param hubResourceGroupName string
param appNsgId string
param dataNsgId string
param tags object

var spokeVnetName = 'vnet-${orgPrefix}-spoke-app-${environment}'

resource spokeVnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: spokeVnetName
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        spokeAddressPrefix
      ]
    }
    subnets: [
      {
        name: 'snet-prod-app'
        properties: {
          addressPrefix: '10.21.1.0/24'
          networkSecurityGroup: {
            id: appNsgId
          }
        }
      }
      {
        name: 'snet-prod-data'
        properties: {
          addressPrefix: '10.21.2.0/24'
          networkSecurityGroup: {
            id: dataNsgId
          }
          privateEndpointNetworkPolicies: 'Disabled'
        }
      }
    ]
  }
}

resource peerSpokeToHub 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-11-01' = {
  parent: spokeVnet
  name: 'peer-spoke-to-hub'
  properties: {
    remoteVirtualNetwork: {
      id: hubVnetId
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: false
    useRemoteGateways: false // Flip to true once Hub VPN Gateway finishes provisioning
  }
}

module peerHubToSpoke './peering-helper.bicep' = {
  name: 'peer-hub-to-${spokeVnetName}'
  scope: resourceGroup(hubResourceGroupName)
  params: {
    localVnetName: hubVnetName
    peeringName: 'peer-hub-to-${spokeVnetName}'
    remoteVnetId: spokeVnet.id
    allowGatewayTransit: true
  }
}

output spokeVnetId string = spokeVnet.id
