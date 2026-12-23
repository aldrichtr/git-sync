<#
.SYNOPSIS
    Returns the Git directory path if inside a work tree.
.PARAMETER Path
    The working directory to inspect. Defaults to current location.
#>
function Get-GitDirectory {
    [CmdletBinding()]
    param(
        [Parameter(Position = 0)]
        [string]$Path = (Get-Location).Path
    )

    $insideWorkTree = (& git rev-parse --is-inside-work-tree $Path 2>$null | Select-Object -First 1)
    if ($LASTEXITCODE -eq 0 -and $insideWorkTree -eq 'true') {
        $gitDir = & git rev-parse --git-dir $Path 2>$null
        if ($LASTEXITCODE -eq 0) {
            return $gitDir
        }
    }
}
