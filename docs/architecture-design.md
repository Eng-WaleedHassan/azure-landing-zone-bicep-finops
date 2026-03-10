# Architecture Design Decisions

## Why Hub-and-Spoke Over Flat VNet

In multi-branch environments, a flat VNet quickly becomes difficult to segment and audit once third-party vendors, ERP backends, and web portals share the same address space. Separating shared connectivity (VPN Gateway, Bastion, Private DNS) into a Hub VNet lets us:

- Centralize on-premises IPsec VPN termination and BGP route propagation in one place.
- Enforce NSG and firewall inspection consistently across all Spokes.
- Isolate production, staging, and DR workloads into separate resource groups and RBAC boundaries.

## Identity Sync Choice: PHS + Seamless SSO

We standardize on **Password Hash Synchronization (PHS)** with **Seamless SSO** rather than AD FS for new hybrid deployments unless a legacy application strictly requires WS-Federation claims that cannot be migrated to SAML/OIDC in Entra ID.

- **Resilience**: Users can still authenticate to Microsoft 365 and Azure if the on-premises WAN link or datacenter power fails.
- **Lower Operational Overhead**: Eliminates maintaining AD FS farm servers, WAP proxies, and annual token-signing certificate rollovers.
- **Security**: Unlocks Entra ID Protection leaked credential checks automatically.
