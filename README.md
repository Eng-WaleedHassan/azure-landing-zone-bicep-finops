# Microsoft Azure Landing Zone IaC (Bicep), Governance & FinOps Suite (AZ-104)

Modular **Azure Bicep** infrastructure-as-code, **Azure Policy** guardrails, **Log Analytics KQL** operational queries, and **PowerShell FinOps / RBAC / NSG** audit scripts covering the full lifecycle of an enterprise Azure Landing Zone.

## Reference Architecture

![Azure Landing Zone Architecture](docs/images/architecture.png)

## Implementation Workflow

![Azure Landing Zone Rollout](docs/images/deployment-flow.png)

## Key Components Included

- **Modular Bicep (`bicep/`)**: Subscription-level `main.bicep`, Hub VNet (`10.20.0.0/16`), Production Spoke (`10.21.0.0/16`), Bi-directional Peering, Hardened NSGs, Standard Internal Load Balancer, Private DNS Zones, Log Analytics + Recovery Services Vault, Azure Policy Initiatives, and `CanNotDelete` Resource Locks + Monthly Cost Budgets.
- **Governance & FinOps Audits (`scripts/`)**: `Invoke-AzureFinOpsWasteAudit.ps1` (unattached managed disks & idle Public IPs), `Audit-NSGOpenManagementPorts.ps1`, `New-RBACGovernanceReport.ps1`, and `Export-AzureResourceInventory.ps1`.
- **Observability (`kql/`)**: Ready-to-run Log Analytics KQL queries for Break-Glass sign-ins, high VM CPU alerts, and NSG/delete Activity Log auditing.

## Quick Start

```bash
az deployment sub what-if --location uaecentral --template-file ./bicep/main.bicep --parameters ./bicep/parameters/prod.bicepparam
pwsh ./scripts/Invoke-AzureFinOpsWasteAudit.ps1 -OutputCsv "./reports/finops-waste.csv"
pwsh ./scripts/Audit-NSGOpenManagementPorts.ps1 -OutputCsv "./reports/nsg-risks.csv"
```


## Operational Notes from Production

- Always assign `CanNotDelete` locks on Hub VNet, VPN Gateway, and Private DNS Zones immediately after initial Bicep deployment; accidental deletion of a Private DNS link breaks resolution across all spokes.

## Real-World Enterprise Context (Saudi Arabia & Egypt)

Production Azure Hub-Spoke Landing Zone deployed in UAE North / Qatar Central for Saudi & Egyptian enterprises using modular Bicep IaC, Private DNS split-horizon, Azure Policy guardrails, Resource Locks, and monthly FinOps waste audits.

## Prerequisites & Target Environment

| Requirement | Specification |
|---|---|
| **Subscription** | Azure Subscription (Owner/Contributor via PIM) + Management Group hierarchy |
| **Tooling** | Azure CLI (`az` 2.60+), Bicep CLI, Az PowerShell module |
| **Networking** | Non-overlapping RFC1918 CIDR plan (`10.100.0.0/16` Hub, `10.101.0.0/16` Prod Spoke) |
| **Ports** | TCP 443 outbound to Azure ARM (`management.azure.com`) & Log Analytics |

## Quick-Start Implementation Steps

1. **Clone & Review Parameters:**
   ```bash
   git clone https://github.com/Eng-WaleedHassan/azure-landing-zone-bicep-finops.git
   cd azure-landing-zone-bicep-finops
   ```
2. **Validate & Deploy Azure Infrastructure (Bicep):**
   ```bash
   az deployment group what-if --resource-group rg-prod-mena-01 --template-file bicep/main.bicep --parameters bicep/parameters/prod.bicepparam
   az deployment group create  --resource-group rg-prod-mena-01 --template-file bicep/main.bicep --parameters bicep/parameters/prod.bicepparam
   ```
3. **Run PowerShell Automation & Compliance Audits:**
   ```powershell
   .\scripts\Audit-NSGOpenManagementPorts.ps1
   .\scripts\Export-AzureResourceInventory.ps1
   .\scripts\Invoke-AzureFinOpsWasteAudit.ps1
   ```
4. **Import Policies, Queries & Dashboards:**
   Import `kql/operational-queries.kql` into Microsoft Sentinel / Defender XDR / Entra ID / Intune / Grafana and validate in Report-Only / Audit mode before enforcement.

## Post-Deployment Verification Commands

```bash
az deployment group what-if --resource-group <rg> --template-file bicep/main.bicep --parameters bicep/parameters/prod.bicepparam
az network vnet peering list --resource-group <rg> --vnet-name <hub-vnet> -o table
Run FinOps & NSG open-management-port PowerShell audits
```

## KSA & Egypt Multi-Site Topology & IP Plan

![azure-landing-zone-bicep-finops Topology](docs/images/topology-and-matrix.png)

## Enterprise IP Addressing & VLAN Allocation Plan (KSA & Egypt)

| Site / Segment | Subnet / CIDR | VLAN | Purpose & Security Zone |
|---|---|---|---|
| **Riyadh HQ — Core Servers & AD** | `10.10.10.0/24` | VLAN 10 | Domain Controllers, AD CS PKI, DNS/DHCP, Management |
| **Riyadh HQ — ERP & App Tier** | `10.10.20.0/24` | VLAN 20 | SQL Always On, VMware vCenter, ERP/SharePoint/RDS |
| **Riyadh HQ — Backup & Storage** | `10.10.30.0/24` | VLAN 30 | Veeam v12 Hardened Linux Immutable Repo, iSCSI/vSAN |
| **Cairo Operations / DR Site** | `10.20.10.0/24` | VLAN 10 | Cairo Local DC, Branch File Sync, Secondary Firewall |
| **Regional Branches (Jeddah/Dammam/Alex)** | `10.30.0.0/16` | VLAN 40 | Branch Users, POS/Kiosk, Branch Switching & Wi-Fi |
| **Azure UAE North Hub & Spokes** | `10.100.0.0/16` | Cloud VNet | GatewaySubnet, Azure Firewall, Private Endpoints, AVD |
| **Isolated OT / Medical IoT / Quarantine** | `10.90.0.0/24` | VLAN 90/999 | Zero-Trust Isolated Zone (No Direct Internet Egress) |


## Notion Workspace Integration

Import the bundled `notion/` folder (`notion/Notion-Project-Hub.md` + `notion/implementation-tasks.csv`) directly into **Notion** (*Settings → Import → Markdown & CSV*) for an interactive project hub and task board.

## Author, Services & Direct Contact

**Waleed Abdel Wanis Hassan Hassanin** — *Senior IT Infrastructure & Systems Engineer | Founder of ServaSpace*  
12+ years of hands-on enterprise experience across **Saudi Arabia (Riyadh — Council of Cooperative Societies, 2015–2024; Al Sabiqat Technical Consultant, 2024–Present)** and **Egypt (Cairo — Independent Senior Consultant & Founder of ServaSpace)**.

- **Personal CV & Portfolio Website:** [https://waleedhassan.servaspace.com](https://waleedhassan.servaspace.com) *(Official ATS Executive CV & PDF)*
- **Enterprise IT & Cloud Services:** [https://servaspace.com](https://servaspace.com)
- **WhatsApp (Primary):** [+20 103 7777 823](https://wa.me/201037777823)
- **WhatsApp (Secondary):** [+20 155 44 82 882](https://wa.me/201554482882)
- **LinkedIn:** [https://www.linkedin.com/in/Eng-WaleedHassan](https://www.linkedin.com/in/Eng-WaleedHassan)
- **GitHub:** [https://github.com/Eng-WaleedHassan](https://github.com/Eng-WaleedHassan)
- **Email:** [eng.waleedhassan12@gmail.com](mailto:eng.waleedhassan12@gmail.com)
- **Certifications:** Fortinet NSE 4 FortiOS (2026) | Microsoft SC-300, AZ-104, MD-102 (2026) | Cisco CCNP Enterprise | MCSE (Cloud, Productivity, SharePoint, Server) | MCSA | Veeam & VMware Enterprise Specialist
