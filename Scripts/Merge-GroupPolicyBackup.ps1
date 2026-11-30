<#
.SYNOPSIS
TODO

.DESCRIPTION
TODO

.EXAMPLE
.\Merge-GroupPolicyBackup.ps1
#>
[CmdletBinding()]
Param(
    [Parameter(Position=0, Mandatory=$false)]
    [string] $DomainNetBiosName)

Begin
{
    Set-StrictMode -Version Latest
    $ErrorActionPreference = "Stop"

    Function MergeGroupPolicyBackups(
        [string] $domainNetBiosName =
            $(Throw "Value cannot be null: domainNetBiosName"))
    {
        Write-Verbose ("Merging group policy backups for domain" `
            + " ($domainNetBiosName)...")

        # Configure default display set
        Update-TypeData `
            -TypeName GroupPolicyBackup.Merge `
            -DefaultDisplayPropertySet Domain, DisplayName, BackupTime -Force

        [string] $path = [System.IO.Path]::Combine(
            $PSScriptRoot,
            "..",
            $domainNetBiosName,
            "GPOs\manifest.xml")

        $path = Resolve-Path $path

        & "$PSScriptRoot\Get-GroupPolicyBackup.ps1" $domainNetBiosName |
            Sort-Object DisplayName, BackupTime |
            Select-Object Domain, DisplayName, BackupTime, BackupId |
            Group-Object DisplayName |
            Where-Object { $_.Count -gt 1 } |
            ForEach-Object {
                $groupPolicyName = $_.Name
                $backups = $_.Group

                $firstBackupId = $backups |
                    Select-Object -First 1 |
                    Select-Object -ExpandProperty BackupId

                $lastBackupId = $backups |
                    Select-Object -Last 1 |
                    Select-Object -ExpandProperty BackupId

                if ([string]::IsNullOrEmpty($firstBackupId)) {
                    throw "First backup ID is null or empty."
                }
                elseif ([string]::IsNullOrEmpty($lastBackupId)) {
                    throw "Last backup ID is null or empty."
                }
                elseif ($lastBackupId -eq $firstBackupId) {
                    throw "Last backup ID is the same as the first backup ID."
                }

                $backupRoot = & "$PSScriptRoot\Get-GroupPolicyBackupPath.ps1" `
                    -DomainNetBiosName $domainNetBiosName

                [string] $firstBackupPath = [System.IO.Path]::Combine(
                    $backupRoot, "{$firstBackupId}")

                [string] $lastBackupPath = [System.IO.Path]::Combine(
                    $backupRoot, "{$lastBackupId}")

                Write-Debug "firstBackupPath: $firstBackupPath"
                Write-Debug "lastBackupPath: $lastBackupPath"

                Remove-Item -Recurse $firstBackupPath -Force
                Move-Item $lastBackupPath $firstBackupPath
            }
    }
}

Process
{
    if ([string]::IsNullOrEmpty($DomainNetBiosName) -eq $true) {
        Write-Verbose ("DomainNetBiosName not specified, " `
            + "defaulting to current domain...")

        $DomainNetBiosName = & "$PSScriptRoot\Get-DefaultDomainNetBiosName.ps1"
    }

    MergeGroupPolicyBackups $DomainNetBiosName
}
