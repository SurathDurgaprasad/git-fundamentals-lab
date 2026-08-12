<#
.SYNOPSIS
    Reproducibly build the bare-repo / multi-user Git lab (native PowerShell version).

.DESCRIPTION
    Recreates, end-to-end and from scratch, the exercise this project is based
    on: a bare "remote" repository plus two independent client working
    repositories that push and pull changes through it. Functionally
    equivalent to setup-lab.sh, for use without Git Bash.

.PARAMETER TargetDir
    Directory to create the lab in. Must not already exist. Defaults to ".\lab".

.EXAMPLE
    .\scripts\setup-lab.ps1
    .\scripts\setup-lab.ps1 -TargetDir C:\temp\git-lab
#>
[Diagnostics.CodeAnalysis.SuppressMessageAttribute(
    'PSAvoidUsingWriteHost', '',
    Justification = 'Colored console progress output is the intended UX for this interactive script, mirroring setup-lab.sh'
)]
param(
    [string]$TargetDir = "lab"
)

$ErrorActionPreference = "Stop"
$Branch = "main"

$User1Name  = "User1"
$User1Email = "user1@example.com"
$User2Name  = "User2"
$User2Email = "user2@example.com"

function Write-Step($msg) { Write-Host "    $ $msg" -ForegroundColor Green }
function Write-Info($msg) { Write-Host "`n==> $msg" -ForegroundColor Cyan }

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Error "git is not installed or not on PATH"
    exit 1
}

if (Test-Path $TargetDir) {
    Write-Error "'$TargetDir' already exists - run scripts\teardown-lab.ps1 first, or pass a different -TargetDir"
    exit 1
}

New-Item -ItemType Directory -Path $TargetDir | Out-Null
$TargetDir = (Resolve-Path $TargetDir).Path

Write-Info "1. Creating the bare 'remote' repository (RemoteRepo.git)"
$RemotePath = Join-Path $TargetDir "RemoteRepo.git"
Write-Step "git init --bare -b $Branch RemoteRepo.git"
git -c init.defaultBranch=$Branch init --quiet --bare $RemotePath

Write-Info "2. User1: creating a working repository and publishing the first commit"
$User1Path = Join-Path $TargetDir "LocalRepo_User1"
New-Item -ItemType Directory -Path $User1Path | Out-Null
Push-Location $User1Path
try {
    Write-Step "git init -b $Branch"
    git -c init.defaultBranch=$Branch init --quiet
    git config user.name $User1Name
    git config user.email $User1Email

    Write-Step "git remote add origin $RemotePath"
    git remote add origin $RemotePath

    "This is the script-1 file" | Set-Content -Path "Script1.txt" -Encoding utf8

    Write-Step "git add Script1.txt && git commit"
    git add Script1.txt
    git commit --quiet -m "1st commit from LocalRepo_User1: add Script1.txt"

    Write-Step "git push -u origin $Branch"
    git push --quiet -u origin $Branch
}
finally {
    Pop-Location
}

Write-Info "3. User2: cloning the remote and contributing a second commit"
Write-Step "git clone $RemotePath LocalRepo_User2"
git clone --quiet $RemotePath (Join-Path $TargetDir "LocalRepo_User2")
$User2Path = Join-Path $TargetDir "LocalRepo_User2"
Push-Location $User2Path
try {
    git config user.name $User2Name
    git config user.email $User2Email

    "This is the script-2 file" | Set-Content -Path "Script2.txt" -Encoding utf8

    Write-Step "git add Script2.txt && git commit"
    git add Script2.txt
    git commit --quiet -m "2nd commit from LocalRepo_User2: add Script2.txt"

    Write-Step "git push origin $Branch"
    git push --quiet origin $Branch
}
finally {
    Pop-Location
}

Write-Info "4. User1: pulling User2's change to complete the collaboration loop"
Push-Location $User1Path
try {
    Write-Step "git pull origin $Branch"
    git pull --quiet origin $Branch
}
finally {
    Pop-Location
}

Write-Info "5. Lab ready. History as seen from each clone:"
foreach ($repo in @($User1Path, $User2Path)) {
    Write-Host "`n$($repo.Substring($TargetDir.Length + 1)):"
    git -C $repo log --oneline --graph --decorate
}

Write-Host "`nLab created at: $TargetDir"
Write-Host "Tear it down with: .\scripts\teardown-lab.ps1 -TargetDir '$TargetDir'"
