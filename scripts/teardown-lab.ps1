<#
.SYNOPSIS
    Remove a lab directory created by setup-lab.ps1.

.PARAMETER TargetDir
    Lab directory to remove. Defaults to ".\lab". Refuses to run on anything
    that doesn't look like a lab directory, as a guard against accidentally
    deleting an unrelated folder.
#>
[Diagnostics.CodeAnalysis.SuppressMessageAttribute(
    'PSAvoidUsingWriteHost', '',
    Justification = 'Colored console progress output is the intended UX for this interactive script, mirroring teardown-lab.sh'
)]
param(
    [string]$TargetDir = "lab"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $TargetDir)) {
    Write-Host "Nothing to remove: '$TargetDir' does not exist"
    exit 0
}

$hasRemote = Test-Path (Join-Path $TargetDir "RemoteRepo.git")
$hasUser1  = Test-Path (Join-Path $TargetDir "LocalRepo_User1")

if (-not $hasRemote -or -not $hasUser1) {
    Write-Error "'$TargetDir' doesn't look like a lab directory created by setup-lab.ps1 (missing RemoteRepo.git / LocalRepo_User1) - refusing to delete it"
    exit 1
}

Remove-Item -Recurse -Force $TargetDir
Write-Host "Removed lab directory: $TargetDir"
