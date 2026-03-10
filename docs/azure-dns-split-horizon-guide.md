# Split-Horizon DNS for Hybrid Azure Private Endpoints
When on-premises users access an Azure Storage Account or SQL Database over Private Endpoint, on-prem AD DNS must forward `privatelink.*` zones to an Azure DNS Private Resolver inbound endpoint (`10.20.10.4`) in the Hub VNet—otherwise on-prem clients resolve the public Azure IP and get blocked by the firewall.
