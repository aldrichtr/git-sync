<#
.SYNOPSIS
    Determines whether untracked/new files should be staged and committed during sync.
#>
function Get-GitSyncNewFileFlag {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$BranchName,

        [switch]$Force
    )

    if ($Force) {
        return $true
    }

    $flag = & git config --get --bool "branch.$BranchName.syncNewFiles" 2>$null
    if ([string]::IsNullOrWhiteSpace($flag)) {
        $flag = & git config --get --bool "git-sync.syncNewFiles" 2>$null
    }

    return ($flag -eq 'true')
}
