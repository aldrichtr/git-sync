<#
.SYNOPSIS
    Checks whether working tree changes are limited to allowed modified/new file states.
#>
function Test-GitSyncInitialFileState {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$BranchName,

        [switch]$SyncNewFilesAnyway
    )

    $porcelain = & git status --porcelain 2>$null
    if (-not $porcelain) {
        return $true
    }

    $allowNew = Get-GitSyncNewFileFlag -BranchName $BranchName -Force:$SyncNewFilesAnyway
    $pattern = if ($allowNew) { '^[^ \?][^M\?] *' } else { '^[^ ][^M] *' }

    $disallowed = $porcelain | Where-Object { $_ -match $pattern }
    return (-not $disallowed)
}
