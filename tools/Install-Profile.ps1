[CmdletBinding(SupportsShouldProcess=$true)]
param(
    [Parameter(Mandatory=$true)][string]$GameRoot,
    [string]$BuiltProfile=(Join-Path $PSScriptRoot '../.local/build/R2NorthstarSoloFD'),
    [switch]$Update
)
$ErrorActionPreference='Stop'
$fdInstallRoot=(Resolve-Path -LiteralPath $GameRoot).Path.TrimEnd('\')
$fdBuildRoot=(Resolve-Path -LiteralPath $BuiltProfile).Path
$fdTarget=Join-Path $fdInstallRoot 'R2NorthstarSoloFD'
$fdBackup=Join-Path $fdInstallRoot ('FD-install-backup-'+(Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
$fdOldProfile=Join-Path $fdBackup 'R2NorthstarSoloFD'
$fdShortcut=Join-Path $fdInstallRoot 'Solo Frontier Defense.lnk'
function Assert-FDInstallChild([string]$Candidate) {
    $fdResolved=[IO.Path]::GetFullPath($Candidate)
    if(-not $fdResolved.StartsWith($fdInstallRoot+'\',[StringComparison]::OrdinalIgnoreCase)){throw "Path escapes game folder: $fdResolved"}
}
foreach($fdPath in @($fdTarget,$fdBackup,$fdOldProfile,$fdShortcut)){Assert-FDInstallChild $fdPath}
if(-not (Test-Path -LiteralPath (Join-Path $fdInstallRoot 'Titanfall2.exe')) -or -not (Test-Path -LiteralPath (Join-Path $fdInstallRoot 'NorthstarLauncher.exe'))){throw 'Choose a Titanfall 2 folder with Northstar already installed.'}
if(-not (Test-Path -LiteralPath (Join-Path $fdBuildRoot 'fd-source-build.json')) -or -not (Test-Path -LiteralPath (Join-Path $fdBuildRoot 'Northstar.dll'))){throw 'A verified built Solo FD profile is required.'}
if(Test-Path -LiteralPath $fdTarget){
    $fdItem=Get-Item -LiteralPath $fdTarget -Force
    if(-not $fdItem.PSIsContainer -or ($fdItem.Attributes -band [IO.FileAttributes]::ReparsePoint)){throw 'Refusing to replace a linked/non-directory Solo FD profile.'}
    if(-not $Update){throw 'Solo FD already exists. Use -Update to back it up and preserve its saves.'}
}
$fdRunning=@(Get-Process -Name NorthstarLauncher,Titanfall2 -ErrorAction SilentlyContinue | Where-Object {-not $_.Path -or [IO.Path]::GetDirectoryName($_.Path) -eq $fdInstallRoot})
if($fdRunning.Count){throw 'Close the game and local dedicated server normally before installation.'}
if($PSCmdlet.ShouldProcess($fdInstallRoot,'Install a separate Solo FD profile and shortcut, backing up existing Solo FD and preserving saves')){
    New-Item -ItemType Directory -Path $fdBackup | Out-Null
    if(Test-Path -LiteralPath $fdShortcut){Copy-Item -LiteralPath $fdShortcut -Destination (Join-Path $fdBackup 'Solo Frontier Defense.lnk')}
    if(Test-Path -LiteralPath $fdTarget){Move-Item -LiteralPath $fdTarget -Destination $fdOldProfile}
    try {
        Copy-Item -LiteralPath $fdBuildRoot -Destination $fdTarget -Recurse
        foreach($fdPersonal in @('save_data','plugins')){
            $fdSource=Join-Path $fdOldProfile $fdPersonal
            if(Test-Path -LiteralPath $fdSource){Copy-Item -LiteralPath $fdSource -Destination (Join-Path $fdTarget $fdPersonal) -Recurse -Force}
        }
        foreach($fdConfig in Get-ChildItem -LiteralPath $fdOldProfile -File -Filter '*.cfg' -ErrorAction SilentlyContinue){Copy-Item -LiteralPath $fdConfig.FullName -Destination $fdTarget -Force}
        $fdShell=New-Object -ComObject WScript.Shell
        $fdLink=$fdShell.CreateShortcut($fdShortcut)
        $fdLink.TargetPath=Join-Path $fdInstallRoot 'NorthstarLauncher.exe'
        $fdLink.WorkingDirectory=$fdInstallRoot
        $fdLink.Arguments='-nostartupargs -profile=R2NorthstarSoloFD -noplugins -novid -port 37016 +hostport 37016'
        $fdLink.Description='Play Solo Frontier Defense with its separate mod profile'
        $fdLink.Save()
        @{gameRoot=$fdInstallRoot;profile=$fdTarget;backup=$fdBackup;installedAt=(Get-Date).ToString('o');separateProfile=$true}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $fdBackup 'installation.json') -Encoding UTF8
    } catch {
        # Keep both the old profile and any partial new copy; never delete saves.
        if(Test-Path -LiteralPath $fdTarget){Move-Item -LiteralPath $fdTarget -Destination (Join-Path $fdBackup 'incomplete-new-profile')}
        if(Test-Path -LiteralPath $fdOldProfile){Move-Item -LiteralPath $fdOldProfile -Destination $fdTarget}
        if(Test-Path -LiteralPath (Join-Path $fdBackup 'Solo Frontier Defense.lnk')){Copy-Item -LiteralPath (Join-Path $fdBackup 'Solo Frontier Defense.lnk') -Destination $fdShortcut -Force}
        throw
    }
    Write-Output "Installed. Open 'Solo Frontier Defense.lnk' in the game folder. Backup: $fdBackup"
}
