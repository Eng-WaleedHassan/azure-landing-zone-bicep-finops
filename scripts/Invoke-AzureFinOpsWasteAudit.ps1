<#
.SYNOPSIS
    Scans Azure subscriptions for common idle cost leaks: unattached disks and unassociated Public IPs.
.NOTES
    Author: Waleed Abdel Wanis Hassan (Eng-WaleedHassan)
#>
[CmdletBinding()]
param(
    [string]$OutputCsv = "./reports/finops-waste.csv"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$findings = [System.Collections.Generic.List[object]]::new()
$subs = Get-AzSubscription | Where-Object { $_.State -eq 'Enabled' }

foreach ($sub in $subs) {
    Set-AzContext -SubscriptionId $sub.Id | Out-Null

    # 1. Unattached Managed Disks
    Get-AzDisk | Where-Object { $null -eq $_.ManagedBy } | ForEach-Object {
        $findings.Add([PSCustomObject]@{
            Subscription  = $sub.Name
            ResourceGroup = $_.ResourceGroupName
            ResourceType  = 'UnattachedManagedDisk'
            Name          = $_.Name
            SKU           = $_.Sku.Name
            Details       = "$($_.DiskSizeGB) GB | State=$($_.DiskState)"
        })
    }

    # 2. Unassociated Public IP Addresses
    Get-AzPublicIpAddress | Where-Object { $null -eq $_.IpConfiguration } | ForEach-Object {
        $findings.Add([PSCustomObject]@{
            Subscription  = $sub.Name
            ResourceGroup = $_.ResourceGroupName
            ResourceType  = 'UnusedPublicIP'
            Name          = $_.Name
            SKU           = $_.Sku.Name
            Details       = "IP=$($_.IpAddress) | Allocation=$($_.PublicIpAllocationMethod)"
        })
    }
}

$outDir = Split-Path -Path $OutputCsv -Parent
if ($outDir -and -not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }
$findings | Export-Csv -Path $OutputCsv -NoTypeInformation -Encoding UTF8
Write-Output "FinOps waste audit complete: $($findings.Count) idle resources found -> $OutputCsv"
