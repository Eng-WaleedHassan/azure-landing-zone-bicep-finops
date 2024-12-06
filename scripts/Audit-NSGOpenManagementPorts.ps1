<#
.SYNOPSIS
    Audits all Azure Network Security Groups for Inbound Allow rules exposing RDP, SSH, SMB, or SQL to the Internet.
.NOTES
    Author: Waleed Abdel Wanis Hassan (Eng-WaleedHassan)
#>
[CmdletBinding()]
param(
    [string]$OutputCsv = "./reports/nsg-risks.csv"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$sensitivePorts = @('22', '3389', '445', '1433', '3306', '*')
$openSources = @('*', 'Internet', '0.0.0.0/0', 'Any')
$risks = [System.Collections.Generic.List[object]]::new()

foreach ($nsg in (Get-AzNetworkSecurityGroup)) {
    foreach ($rule in $nsg.SecurityRules) {
        if ($rule.Direction -ne 'Inbound' -or $rule.Access -ne 'Allow') { continue }
        $srcMatch = ($rule.SourceAddressPrefix -in $openSources)
        $ports = @($rule.DestinationPortRange) + @($rule.DestinationPortRanges)
        $portMatch = @($ports | Where-Object { $_ -in $sensitivePorts }).Count -gt 0

        if ($srcMatch -and $portMatch) {
            $risks.Add([PSCustomObject]@{
                ResourceGroup = $nsg.ResourceGroupName
                NSGName       = $nsg.Name
                RuleName      = $rule.Name
                Priority      = $rule.Priority
                Source        = $rule.SourceAddressPrefix
                DestPorts     = ($ports -join ',')
            })
        }
    }
}

$outDir = Split-Path -Path $OutputCsv -Parent
if ($outDir -and -not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }
$risks | Export-Csv -Path $OutputCsv -NoTypeInformation -Encoding UTF8
Write-Output "NSG exposure audit complete: $($risks.Count) high-risk rules flagged -> $OutputCsv"
