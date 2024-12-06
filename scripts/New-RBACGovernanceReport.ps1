<#
.SYNOPSIS
    Audits Azure RBAC role assignments across all accessible subscriptions.
.DESCRIPTION
    Identifies direct user assignments (instead of security groups) on privileged roles
    such as Owner, Contributor, and User Access Administrator.
.NOTES
    Author: Waleed Abdel Wanis Hassan (Eng-WaleedHassan)
#>
[CmdletBinding()]
param(
    [string]$OutputPath = "./reports/rbac-governance.csv"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$privilegedRoles = @('Owner', 'Contributor', 'User Access Administrator', 'Key Vault Administrator')
$subscriptions = Get-AzSubscription | Where-Object { $_.State -eq 'Enabled' }
$findings = [System.Collections.Generic.List[object]]::new()

foreach ($sub in $subscriptions) {
    Set-AzContext -SubscriptionId $sub.Id | Out-Null
    $assignments = Get-AzRoleAssignment

    foreach ($a in $assignments) {
        if ($a.RoleDefinitionName -in $privilegedRoles) {
            $flag = if ($a.ObjectType -eq 'User') { 'DIRECT_USER_PRIVILEGED' } else { 'GROUP_OR_SPN' }
            $findings.Add([PSCustomObject]@{
                SubscriptionName = $sub.Name
                Scope            = $a.Scope
                RoleName         = $a.RoleDefinitionName
                DisplayName      = $a.DisplayName
                SignInName       = $a.SignInName
                ObjectType       = $a.ObjectType
                GovernanceFlag   = $flag
            })
        }
    }
}

$outDir = Split-Path -Path $OutputPath -Parent
if ($outDir -and -not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}

$findings | Export-Csv -Path $OutputPath -NoTypeInformation -Encoding UTF8
Write-Output "RBAC governance report written to $OutputPath ($($findings.Count) privileged assignments found)."
