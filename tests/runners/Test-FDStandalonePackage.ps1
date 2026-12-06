param(
    [Parameter(Mandatory=$true)][string]$GameRoot,
    [Parameter(Mandatory=$true)][string]$Package,
    [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+$')][string]$Label,
    [ValidateRange(37017,37029)][int]$Port=37027
)
# Extracts a standalone release ZIP into a fresh test folder, checks its file list
# and launcher, then starts it with one test-only probe mod added beside the
# package mods and waits for a clean main menu.
$ErrorActionPreference='Stop'
$fdRoot=(Resolve-Path -LiteralPath $GameRoot).Path
$fdZip=(Resolve-Path -LiteralPath $Package).Path
$fdTestRoot=[IO.Path]::GetFullPath((Join-Path $fdRoot '.fd-preparation\testing'))
$fdCopyName='.fd-preparation\testing\fd-standalone\'+$Label
$fdCopy=[IO.Path]::GetFullPath((Join-Path $fdRoot $fdCopyName))
$fdProfileName=$fdCopyName+'\R2FDExpanded'
$fdProfile=Join-Path $fdCopy 'R2FDExpanded'
if(-not $fdCopy.StartsWith($fdTestRoot+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Test folder escaped testing directory'}
if(Test-Path -LiteralPath $fdCopy){throw 'Choose a fresh label'}
$fdReport=Join-Path $fdRoot '.fd-preparation\test-results\fd-standalone-2026-11-25'
$fdProcess=$null
$fdLog=$null
$fdText=''
$fdPass=$false
$fdFailure=$null
$fdChecks=[ordered]@{}
$fdStarted=Get-Date
$fdErrors='COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed|several versions enabled'
try {
    New-Item -ItemType Directory -Path $fdCopy,$fdReport -Force|Out-Null
    Expand-Archive -LiteralPath $fdZip -DestinationPath $fdCopy
    $fdMeta=Get-Content -LiteralPath (Join-Path $fdProfile 'fd-package.json') -Raw|ConvertFrom-Json
    $fdBad=@($fdMeta.files|Where-Object {
        $fdFile=Join-Path $fdCopy $_.path
        -not (Test-Path -LiteralPath $fdFile) -or (Get-FileHash -LiteralPath $fdFile -Algorithm SHA256).Hash.ToLower() -ne $_.sha256
    })
    $fdChecks.filesMatch=($fdBad.Count -eq 0)
    $fdChecks.fileCount=@($fdMeta.files).Count
    $fdBat=Get-Content -LiteralPath (Join-Path $fdCopy 'Play FD Expanded.bat') -Raw
    $fdChecks.launcherUsesProfile=$fdBat.Contains('"NorthstarLauncher.exe" -profile=R2FDExpanded')
    $fdChecks.launcherCrlf=$fdBat.Contains("`r`n")
    $fdChecks.noSaves=-not (Test-Path -LiteralPath (Join-Path $fdProfile 'save_data'))
    if(-not ($fdChecks.filesMatch -and $fdChecks.launcherUsesProfile -and $fdChecks.launcherCrlf -and $fdChecks.noSaves)){throw 'Package contents check failed'}
    # Add the test-only probe after the file check. Northstar buffers its log, so the
    # probe waits for the main menu and prints flush lines before the test reads it.
    $fdProbe=Join-Path $fdProfile 'mods\FDPackageProbe'
    New-Item -ItemType Directory -Path (Join-Path $fdProbe 'mod\scripts\vscripts') -Force|Out-Null
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_package_probe.nut') -Destination (Join-Path $fdProbe 'mod\scripts\vscripts\fd_package_probe.nut')
    $fdProbeMeta=@{Name='FDPackageProbe';Version='1.0.0';LoadPriority=99;Scripts=@(@{Path='fd_package_probe.nut';RunOn='UI';UICallback=@{After='FDPackageProbe_Init'}})}
    [IO.File]::WriteAllText((Join-Path $fdProbe 'mod.json'),($fdProbeMeta|ConvertTo-Json -Depth 6),[Text.UTF8Encoding]::new($false))
    # Same profile as the .bat, plus isolation: no startup-args file, no plugins, hidden window, test port.
    $fdArgs=@('-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-nosound','-windowed','-w','1280','-h','720','-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port",'+not_focus_sleep','0','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0')
    $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle Hidden -PassThru
    Write-Output "Started test-owned PID $($fdProcess.Id)"
    $fdDeadline=(Get-Date).AddSeconds(150)
    do {
        Start-Sleep -Seconds 1
        $fdProcess.Refresh()
        if(Test-Path -LiteralPath (Join-Path $fdProfile 'logs')){
            $fdCandidate=Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt'|Where-Object {$_.CreationTime -ge $fdStarted.AddSeconds(-1)}|Sort-Object CreationTime|Select-Object -First 1
            if($fdCandidate){$fdLog=$fdCandidate.FullName;$fdText=Get-Content -LiteralPath $fdLog -Raw}
            if($fdText -match $fdErrors -or $fdText -match '\[FD-PKG\] FAIL'){break}
            if($fdText -match '\[FD-PKG\] PASS main menu active'){$fdPass=$true;break}
        }
    }while(-not $fdProcess.HasExited -and (Get-Date) -lt $fdDeadline)
} catch {
    $fdFailure=$_.Exception.Message
} finally {
    if($fdProcess){
        $fdProcess.Refresh()
        if(-not $fdProcess.HasExited){
            $fdIdentity=Get-CimInstance Win32_Process -Filter "ProcessId = $($fdProcess.Id)"
            if($null -ne $fdIdentity){
                if($fdIdentity.ExecutablePath -ne (Join-Path $fdRoot 'NorthstarLauncher.exe') -or -not $fdIdentity.CommandLine.Contains('-profile='+$fdProfileName)){throw 'Refusing to stop a process with changed identity'}
                Stop-Process -Id $fdProcess.Id
            }
            $fdProcess.WaitForExit(5000)|Out-Null
        }
    }
    if($fdLog){
        $fdText=Get-Content -LiteralPath $fdLog -Raw
        Copy-Item -LiteralPath $fdLog -Destination (Join-Path $fdReport ($Label+'-native.log'))
    }
    $fdLoaded=@([regex]::Matches($fdText,"Loading mod '([^']+)'")|ForEach-Object {$_.Groups[1].Value}|Where-Object {$_ -ne 'FDPackageProbe'}|Sort-Object -Unique)
    $fdChecks.modsLoaded=$fdLoaded.Count
    $fdChecks.loadedFromPackage=$fdText.Contains('Loading mod file at path')
    if($fdText -match $fdErrors){$fdPass=$false;if(-not $fdFailure){$fdFailure='Startup log has an error; inspect the retained log.'}}
    $fdExpected=if($fdMeta){@($fdMeta.mods).Count}else{0}
    if($fdPass -and $fdLoaded.Count -ne $fdExpected){$fdPass=$false;$fdFailure="Expected $fdExpected mods, loaded $($fdLoaded.Count)."}
    foreach($fdNeeded in @('FDRL_ProfileUIInit','FrameworkInit','Brute4_UIInit','ArchonUIInit','EntityStatus_ModSettings_Init')){
        if($fdPass -and -not $fdText.Contains('"'+$fdNeeded+'"')){$fdPass=$false;$fdFailure='UI callback did not run: '+$fdNeeded}
    }
    if(-not $fdPass -and -not $fdFailure){$fdFailure=if(-not $fdLog){'No Northstar log was produced.'}else{'Main menu was not reached before exit or timeout.'}}
    if(Test-Path -LiteralPath $fdCopy){
        $fdResolved=(Resolve-Path -LiteralPath $fdCopy).Path
        if(-not $fdResolved.StartsWith($fdTestRoot+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Refusing cleanup outside testing directory'}
        for($fdAttempt=0;$fdAttempt -lt 5;$fdAttempt++){
            try {Remove-Item -LiteralPath $fdResolved -Recurse -Force;break}
            catch {if($fdAttempt -eq 4){throw};Start-Sleep -Milliseconds 400}
        }
    }
    $fdStatus=[ordered]@{label=$Label;package=(Split-Path $fdZip -Leaf);packageSha256=(Get-FileHash -LiteralPath $fdZip -Algorithm SHA256).Hash.ToLower();pass=$fdPass;failure=$fdFailure;checks=$fdChecks;loadedMods=$fdLoaded;copyRemoved=(-not(Test-Path -LiteralPath $fdCopy));pid=if($fdProcess){$fdProcess.Id}else{$null}}
    $fdStatus|ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $fdReport ($Label+'-status.json'))
}
$fdStatus|ConvertTo-Json -Depth 4
if(-not $fdPass){throw $fdFailure}
