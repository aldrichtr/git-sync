<#
.SYNOPSIS
    Composes the git add command string based on syncNewFiles configuration.
#>
function Get-GitSyncAddCommand {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$BranchName,

        [switch]$SyncNewFilesAnyway
    )

    if (Get-GitSyncNewFileFlag -BranchName $BranchName -Force:$SyncNewFilesAnyway) {
        return 'git add -A'
    }

    return 'git add -u'
}
