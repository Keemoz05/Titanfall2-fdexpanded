[CmdletBinding(SupportsShouldProcess=$true)]
param(
    [Parameter(Mandatory=$true)][string]$GameRoot,
    [string]$BuiltProfile = (Join-Path $PSScriptRoot '../.local/build/R2NorthstarSoloFD')
)
$ErrorActionPreference = 'Stop'
$fdInstallRoot = (Resolve-Path -LiteralPath $GameRoot).Path.TrimEnd('\')
$fdBuildRoot = (Resolve-Path -LiteralPath $BuiltProfile).Path
$fdTarget = Join-Path $fdInstallRoot 'R2NorthstarSoloFD'
$fdDefault = Join-Path $fdInstallRoot 'R2Northstar'
$fdStamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$fdBackup = Join-Path $fdInstallRoot ('FD-install-backup-' + $fdStamp)
$fdOriginalProfile = Join-Path $fdBackup 'R2Northstar'
$fdStartup = Join-Path $fdInstallRoot 'ns_startup_args.txt'

function Assert-FDInstallChild([string]$Candidate) {
    $fdFullCandidate = [IO.Path]::GetFullPath($Candidate)
    if (-not $fdFullCandidate.StartsWith($fdInstallRoot + '\', [StringComparison]::OrdinalIgnoreCase)) {
        throw "Install path escapes the game folder: $fdFullCandidate"
    }
}
foreach ($fdPath in @($fdTarget,$fdDefault,$fdBackup,$fdOriginalProfile,$fdStartup)) {
    Assert-FDInstallChild $fdPath
}
if (-not (Test-Path -LiteralPath (Join-Path $fdInstallRoot 'Titanfall2.exe')) -or
    -not (Test-Path -LiteralPath (Join-Path $fdInstallRoot 'NorthstarLauncher.exe'))) {
    throw 'Choose a Titanfall 2 folder with Northstar already installed.'
}
if (-not (Test-Path -LiteralPath (Join-Path $fdBuildRoot 'fd-source-build.json')) -or
    -not (Test-Path -LiteralPath (Join-Path $fdBuildRoot 'Northstar.dll'))) {
    throw 'A verified source-built profile is required. Run tools/build_profile.py first.'
}
if (Test-Path -LiteralPath $fdTarget) {
    throw 'FD profile already exists. Fresh installation refuses to overwrite it; review the update instructions.'
}
if (Test-Path -LiteralPath $fdBackup) { throw 'Backup destination already exists.' }
if (Test-Path -LiteralPath $fdDefault) {
    $fdDefaultItem = Get-Item -LiteralPath $fdDefault -Force
    if (-not $fdDefaultItem.PSIsContainer -or ($fdDefaultItem.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw 'Default profile is not a regular directory. Fresh installation refuses to replace a junction/link.'
    }
}
$fdRunning = @(Get-Process -Name NorthstarLauncher,Titanfall2 -ErrorAction SilentlyContinue |
    Where-Object { -not $_.Path -or [IO.Path]::GetDirectoryName($_.Path) -eq $fdInstallRoot })
if ($fdRunning.Count -gt 0) { throw 'Close the game and local dedicated server normally before installation.' }

if ($PSCmdlet.ShouldProcess($fdInstallRoot, 'Copy verified FD profile, preserve original default profile/startup arguments, and create the FD default junction')) {
    New-Item -ItemType Directory -Path $fdBackup | Out-Null
    Copy-Item -LiteralPath $fdBuildRoot -Destination $fdTarget -Recurse
    if (Test-Path -LiteralPath $fdStartup) {
        Copy-Item -LiteralPath $fdStartup -Destination (Join-Path $fdBackup 'ns_startup_args.txt')
    }
    if (Test-Path -LiteralPath $fdDefault) {
        Move-Item -LiteralPath $fdDefault -Destination $fdOriginalProfile
    }
    try {
        New-Item -ItemType Junction -Path $fdDefault -Target $fdTarget | Out-Null
    } catch {
        # If junction creation failed, restore the original directory. Keep the
        # copied FD folder and backup for inspection rather than deleting them.
        if (-not (Test-Path -LiteralPath $fdDefault) -and (Test-Path -LiteralPath $fdOriginalProfile)) {
            Move-Item -LiteralPath $fdOriginalProfile -Destination $fdDefault
        }
        throw
    }
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../ns_startup_args.txt') -Destination $fdStartup -Force
    $fdRecord = @{
        gameRoot=$fdInstallRoot; profile=$fdTarget; defaultJunction=$fdDefault
        backup=$fdBackup; originalProfile=$fdOriginalProfile
        startupBackup=(Join-Path $fdBackup 'ns_startup_args.txt'); installedAt=(Get-Date).ToString('o')
    }
    $fdRecord | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $fdBackup 'installation.json') -Encoding UTF8
    Write-Output "Installed. Open NorthstarLauncher.exe and choose Solo Frontier Defense. Backup: $fdBackup"
}
