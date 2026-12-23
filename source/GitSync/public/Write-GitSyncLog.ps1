<#
.SYNOPSIS
    Writes a prefixed log message for GitSync.
.PARAMETER Message
    The message to write.
#>
function Write-GitSyncLog {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0)]
        [AllowEmptyString()]
        [string]$Message
    )

    Write-Output "git-sync: $Message"
}
