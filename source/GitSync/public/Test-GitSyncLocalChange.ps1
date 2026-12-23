<#
.SYNOPSIS
    Returns true if the repository has local changes eligible for autocommit.
#>
function Test-GitSyncLocalChange {
    [CmdletBinding()]
    param()

    $porcelain = & git status --porcelain 2>$null
    if (-not $porcelain) {
        return $false
    }

    $pattern = '^(\?\?|[MARC] |[ MARC][MD])*'
    $matches = $porcelain | Where-Object { $_ -match $pattern }
    return [bool]$matches
}
