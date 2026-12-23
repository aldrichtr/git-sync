<#
.SYNOPSIS
    Displays usage information for git-sync.
#>
function Show-GitSyncUsage {
    [CmdletBinding()]
    param()

    @"
usage: Invoke-GitSync.ps1 [-SyncNewFilesAnyway] [-SyncAnyway] [MODE]

Synchronize the current branch to a remote backup
MODE may be either "sync" (the default) or "check", to verify that the branch is ready to sync

OPTIONS:
   -SyncNewFilesAnyway   Commit new files even if branch.<branch_name>.syncNewFiles isn't set
   -SyncAnyway           Sync the branch even if branch.<branch_name>.sync isn't set
"@ | Write-Output
}
