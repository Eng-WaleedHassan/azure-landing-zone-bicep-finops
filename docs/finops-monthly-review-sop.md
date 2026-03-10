# Monthly Azure FinOps Review SOP
1. Run `Invoke-AzureFinOpsWasteAudit.ps1` on the first Sunday of every month.
2. Confirm with application owners before deleting unattached disks older than 14 days (snapshot to Standard HDD archive if uncertain).
3. Review Azure Advisor Cost recommendations for Reserved Instances (1-year or 3-year) on steady-state Domain Controllers, ERP, and SQL VMs.
