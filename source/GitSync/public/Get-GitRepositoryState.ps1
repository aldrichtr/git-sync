<#
.SYNOPSIS
    Returns the current Git repository operation and dirty state.
#>
function Get-GitRepositoryState {
    [CmdletBinding()]
    param()

    $gitDir = Get-GitDirectory
    if ([string]::IsNullOrWhiteSpace($gitDir)) {
        return 'NOGIT'
    }

    $state = ''
    if (Test-Path (Join-Path $gitDir 'rebase-merge/interactive')) {
        $state = 'REBASE-i'
    }
    elseif (Test-Path (Join-Path $gitDir 'rebase-merge')) {
        $state = 'REBASE-m'
    }
    elseif (Test-Path (Join-Path $gitDir 'rebase-apply')) {
        $state = 'AM/REBASE'
    }
    elseif (Test-Path (Join-Path $gitDir 'MERGE_HEAD')) {
        $state = 'MERGING'
    }
    elseif (Test-Path (Join-Path $gitDir 'CHERRY_PICK_HEAD')) {
        $state = 'CHERRY-PICKING'
    }
    elseif (Test-Path (Join-Path $gitDir 'BISECT_LOG')) {
        $state = 'BISECTING'
    }

    $insideGitDir = (& git rev-parse --is-inside-git-dir 2>$null)
    if ($insideGitDir -eq 'true') {
        $isBare = (& git rev-parse --is-bare-repository 2>$null)
        if ($isBare -eq 'true') {
            $state += '|BARE'
        }
        else {
            $state += '|GIT_DIR'
        }
    }
    else {
        $insideWorkTree = (& git rev-parse --is-inside-work-tree 2>$null)
        if ($insideWorkTree -eq 'true') {
            & git diff --no-ext-diff --quiet --exit-code 2>$null
            if ($LASTEXITCODE -ne 0) {
                $state += '|DIRTY'
            }
        }
    }

    return $state
}
