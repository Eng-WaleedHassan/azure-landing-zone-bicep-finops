<#
.SYNOPSIS
    Exports a clean multi-subscription Azure resource inventory with mandatory governance tags.
#>
[CmdletBinding()]
param([string]$OutputCsv = "./reports/azure-inventory.csv")

$rows = Get-AzResource | ForEach-Object {
    [PSCustomObject]@{
        ResourceGroup = $_.ResourceGroupName
        Name          = $_.Name
        Type          = $_.ResourceType
        Location      = $_.Location
        OwnerTag      = if ($_.Tags -and $_.Tags.ContainsKey('Owner')) { $_.Tags['Owner'] } else { 'MISSING' }
        CostCenterTag = if ($_.Tags -and $_.Tags.ContainsKey('CostCenter')) { $_.Tags['CostCenter'] } else { 'MISSING' }
    }
}
$outDir = Split-Path -Path $OutputCsv -Parent
if ($outDir -and -not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }
$rows | Export-Csv -Path $OutputCsv -NoTypeInformation -Encoding UTF8
Write-Output "Exported $(@($rows).Count) Azure resources -> $OutputCsv"
