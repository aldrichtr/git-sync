<#
.SYNOPSIS
    Composes the git commit command template based on syncSkipHooks configuration.
#>
function Get-GitSyncCommitCommand {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$BranchName
    )

    $skipHooks = & git config --get --bool "branch.$BranchName.syncSkipHooks" 2>$null
    if ([string]::IsNullOrWhiteSpace($skipHooks)) {
        $skipHooks = & git config --get --bool "git-sync.syncSkipHooks" 2>$null
    }

    if ($skipHooks -eq 'true') {
        return 'git commit --no-verify -m "%message"'
    }

    return 'git commit -m "%message"'
}
