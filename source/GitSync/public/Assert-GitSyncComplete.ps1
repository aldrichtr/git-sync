<#
.SYNOPSIS
    Verifies the branch is equal to its upstream remote and exits with status code.
#>
function Assert-GitSyncComplete {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$RemoteName,

        [Parameter(Mandatory)]
        [string]$BranchName
    )

    $syncInfo = Get-GitSyncState -RemoteName $RemoteName -BranchName $BranchName
    if ($syncInfo.State -eq 'equal') {
        Write-GitSyncLog 'In sync, all fine.'
        exit 0
    }

    Write-GitSyncLog 'Synchronization FAILED! You should definitely check your repository carefully!'
    Write-GitSyncLog '(Possibly a transient network problem? Please try again in that case.)'
    exit 3
}
