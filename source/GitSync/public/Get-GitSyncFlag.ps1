<#
.SYNOPSIS
    Determines whether synchronization is enabled for the specified branch.
#>
function Get-GitSyncFlag {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$BranchName,

        [switch]$Force
    )

    if ($Force) {
        return $true
    }

    $flag = & git config --get --bool "branch.$BranchName.sync" 2>$null
    if ([string]::IsNullOrWhiteSpace($flag)) {
        $flag = & git config --get --bool "git-sync.syncEnabled" 2>$null
    }

    return ($flag -eq 'true')
}
