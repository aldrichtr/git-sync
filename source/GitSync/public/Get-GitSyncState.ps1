<#
.SYNOPSIS
    Determines how the local branch relates to its remote tracking branch.
#>
function Get-GitSyncState {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$RemoteName,

        [Parameter(Mandatory)]
        [string]$BranchName
    )

    $count = (& git rev-list --count --left-right "$RemoteName/$BranchName...HEAD" 2>$null)
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($count)) {
        return [pscustomobject]@{
            State   = 'noUpstream'
            IsValid = $false
        }
    }

    $parts = ($count -split '\s+')
    $behind = [int]$parts[0]
    $ahead = [int]$parts[1]

    if ($behind -eq 0 -and $ahead -eq 0) {
        return [pscustomobject]@{ State = 'equal'; IsValid = $true }
    }
    if ($behind -eq 0 -and $ahead -gt 0) {
        return [pscustomobject]@{ State = 'ahead'; IsValid = $true }
    }
    if ($behind -gt 0 -and $ahead -eq 0) {
        return [pscustomobject]@{ State = 'behind'; IsValid = $true }
    }

    return [pscustomobject]@{ State = 'diverged'; IsValid = $true }
}
