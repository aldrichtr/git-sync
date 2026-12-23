
function Invoke-GitSync {
  <#
.SYNOPSIS
    Synchronizes a Git tracking repository branch with its remote counterpart.
#>
  [CmdletBinding()]
  param(
    [Parameter(Position = 0)]
    [ValidateSet('sync', 'check')]
    [string]$Mode = 'sync',

    [switch]$SyncNewFilesAnyway,

    [switch]$SyncAnyway
  )

  Set-StrictMode -Version Latest
  $ErrorActionPreference = 'Stop'

  $hostName = [System.Net.Dns]::GetHostName()
  $defaultAutocommitMsg = "changes from $hostName on $(Get-Date)"

  $repoState = Get-GitRepositoryState
  if ([string]::IsNullOrEmpty($repoState) -or $repoState -eq '|DIRTY') {
    Write-GitSyncLog "Preparing. Repo in $(Get-GitDirectory)"
  } elseif ($repoState -eq 'NOGIT') {
    Write-GitSyncLog 'No git repository detected. Exiting.'
    exit 128
  } else {
    Write-GitSyncLog "Git repo state considered unsafe for sync: $repoState"
    exit 2
  }

  $branchRef = (& git symbolic-ref -q HEAD 2>$null)
  $branchName = if ($branchRef) { $branchRef -replace '^refs/heads/', '' } else { '' }
  if ([string]::IsNullOrWhiteSpace($branchName)) {
    Write-GitSyncLog 'Syncing is only possible on a branch.'
    & git status
    exit 2
  }

  $remoteName = (& git config --get "branch.$branchName.pushRemote" 2>$null)
  if ([string]::IsNullOrWhiteSpace($remoteName)) {
    $remoteName = (& git config --get 'remote.pushDefault' 2>$null)
  }
  if ([string]::IsNullOrWhiteSpace($remoteName)) {
    $remoteName = (& git config --get "branch.$branchName.remote" 2>$null)
  }

  if ([string]::IsNullOrWhiteSpace($remoteName)) {
    Write-GitSyncLog 'the current branch does not have a configured remote.'
    Write-Output ''
    Write-GitSyncLog 'Please use'
    Write-Output ''
    Write-GitSyncLog "  git branch --set-upstream-to=[remote_name]/$branchName"
    Write-Output ''
    Write-GitSyncLog 'replacing [remote_name] with the name of your remote, i.e. - origin'
    Write-GitSyncLog 'to set the remote tracking branch for git-sync to work'
    exit 2
  }

  if (-not (Get-GitSyncFlag -BranchName $branchName -Force:$SyncAnyway)) {
    Write-Output ''
    Write-GitSyncLog 'Please use'
    Write-Output ''
    Write-GitSyncLog "  git config --bool branch.$branchName.sync true"
    Write-Output ''
    Write-GitSyncLog "to enlist branch $branchName for synchronization."
    Write-GitSyncLog "Branch $branchName has to have a same-named remote branch"
    Write-GitSyncLog 'for git-sync to work.'
    Write-Output ''
    Write-GitSyncLog "(If you don't know what this means, you should change that"
    Write-GitSyncLog 'before relying on this script. You have been warned.)'
    Write-Output ''
    exit 1
  }

  Write-GitSyncLog "Mode $Mode"
  Write-GitSyncLog "Using $remoteName/$branchName"

  if (-not (Test-GitSyncInitialFileState -BranchName $branchName -SyncNewFilesAnyway:$SyncNewFilesAnyway)) {
    Write-GitSyncLog 'There are changed files you should probably handle manually.'
    & git status
    exit 1
  }

  if ($Mode -eq 'check') {
    Write-GitSyncLog 'check OK; sync may start.'
    exit 0
  }

  if (Test-GitSyncLocalChange) {
    $configAutocommitCmd = (& git config --get "branch.$branchName.autocommitscript" 2>$null)
    if (-not [string]::IsNullOrWhiteSpace($configAutocommitCmd)) {
      $autocommitCmd = $configAutocommitCmd
    } else {
      $addCmd = Get-GitSyncAddCommand -BranchName $branchName -SyncNewFilesAnyway:$SyncNewFilesAnyway
      $commitCmd = Get-GitSyncCommitCommand -BranchName $branchName
      $autocommitCmd = "$addCmd; $commitCmd"
    }

    $commitMsg = (& git config --get "branch.$branchName.syncCommitMsg" 2>$null)
    if ([string]::IsNullOrWhiteSpace($commitMsg)) {
      $commitMsg = $defaultAutocommitMsg
    }

    $escapedMsg = $commitMsg.Replace("'", "''")
    $autocommitCmd = $autocommitCmd -replace '%message', $escapedMsg

    Write-GitSyncLog "Committing local changes using $autocommitCmd"
    Invoke-Expression $autocommitCmd

    $repoStateAfter = Get-GitRepositoryState
    if (-not [string]::IsNullOrEmpty($repoStateAfter)) {
      Write-GitSyncLog 'Auto-commit left uncommitted changes. Please add or remove them as desired and retry.'
      exit 1
    }
  }

  Write-GitSyncLog "Fetching from $remoteName/$branchName"
  & git fetch $remoteName $branchName
  if ($LASTEXITCODE -ne 0) {
    Write-GitSyncLog "git fetch $remoteName returned non-zero. Likely a network problem; exiting."
    exit 3
  }

  $syncInfo = Get-GitSyncState -RemoteName $remoteName -BranchName $branchName
  switch ($syncInfo.State) {
    'noUpstream' {
      Write-GitSyncLog "Strange state, you're on your own. Good luck."
      exit 2
    }
    'equal' {
      Assert-GitSyncComplete -RemoteName $remoteName -BranchName $branchName
    }
    'ahead' {
      Write-GitSyncLog 'Pushing changes...'
      & git push $remoteName "$branchName`:$branchName"
      if ($LASTEXITCODE -eq 0) {
        Assert-GitSyncComplete -RemoteName $remoteName -BranchName $branchName
      } else {
        Write-GitSyncLog 'git push returned non-zero. Likely a connection failure.'
        exit 3
      }
    }
    'behind' {
      Write-GitSyncLog 'We are behind, fast-forwarding...'
      & git merge --ff --ff-only "$remoteName/$branchName"
      if ($LASTEXITCODE -eq 0) {
        Assert-GitSyncComplete -RemoteName $remoteName -BranchName $branchName
      } else {
        Write-GitSyncLog "git merge --ff --ff-only returned non-zero ($LASTEXITCODE). Exiting."
        exit 2
      }
    }
    'diverged' {
      Write-GitSyncLog 'We have diverged. Trying to rebase...'
      & git rebase "$remoteName/$branchName"
      $postRebaseState = Get-GitRepositoryState
      $postRebaseSync = Get-GitSyncState -RemoteName $remoteName -BranchName $branchName
      if ($LASTEXITCODE -eq 0 -and [string]::IsNullOrEmpty($postRebaseState) -and $postRebaseSync.State -eq 'ahead') {
        Write-GitSyncLog 'Rebasing went fine, pushing...'
        & git push $remoteName "$branchName`:$branchName"
        Assert-GitSyncComplete -RemoteName $remoteName -BranchName $branchName
      } else {
        Write-GitSyncLog 'Rebasing failed, likely there are conflicting changes. Resolve them and finish the rebase before repeating git-sync.'
        exit 1
      }
    }
  }
}
