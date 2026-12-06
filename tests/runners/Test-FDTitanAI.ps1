param([Parameter(Mandatory=$true)][string]$GameRoot, 
    [ValidatePattern('^[a-z0-9-]+$')][string]$Label = 'first',
    [ValidateSet('mp_homestead','mp_black_water_canal','mp_grave','mp_angel_city')][string]$Map = 'mp_black_water_canal',
    [switch]$MortarWeapons
)
$ErrorActionPreference = 'Stop'
$aiRoot = (Resolve-Path -LiteralPath $GameRoot).Path
$aiPort = 37018
$aiProfileName = '.fd-preparation\testing\fd-ai-test\' + $Label
$aiProfile = Join-Path $aiRoot $aiProfileName
$aiTestRoot = [IO.Path]::GetFullPath((Join-Path $aiRoot '.fd-preparation\testing'))
if (-not [IO.Path]::GetFullPath($aiProfile).StartsWith($aiTestRoot+'\',[StringComparison]::OrdinalIgnoreCase)) { throw 'AI profile escaped testing directory' }
if (Test-Path -LiteralPath $aiProfile) { throw 'Test profile already exists; choose a fresh -Label.' }
$aiReport = Join-Path $aiRoot '.fd-preparation\test-results\fd-ai-2026-10-13'
if (Get-NetUDPEndpoint -LocalPort $aiPort -ErrorAction SilentlyContinue) { throw 'AI verification port occupied; leave it alone' }
if (Test-Path -LiteralPath $aiProfile) { throw 'AI verification profile already exists; choose a fresh label' }
New-Item -ItemType Directory -Path (Join-Path $aiProfile 'mods'),$aiReport -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $aiRoot 'R2NorthstarSoloFD\Northstar.dll') -Destination (Join-Path $aiProfile 'Northstar.dll')
foreach ($aiName in @('Northstar.Client','Northstar.Custom','Northstar.CustomServers','Local.FDNativeTitans','Local.FDQuickTest','Local.FDPowers','Local.FDBetterKits','Local.FDRoguelike','Local.FDSolo','peepee.Titanframework','Moblin.Archon','Dinorush.Brute4','Raintrap341.EntityStatus')) {
    Copy-Item -LiteralPath (Join-Path $aiRoot ('R2NorthstarSoloFD\mods\' + $aiName)) -Destination (Join-Path $aiProfile 'mods') -Recurse
}
$aiMod = Join-Path $aiProfile 'mods\Local.FDNativeTitans'
$aiSourcePath = Join-Path $aiMod 'mod\scripts\vscripts\fd_native_titans.nut'
$aiSource = Get-Content -LiteralPath $aiSourcePath -Raw
$aiSource = "global function FDAIVerify_Init`n" + $aiSource
$aiSource = $aiSource.Replace('void function FDTitanGuard_Init()', "struct { int failures = 0 } aiVerify`n`nvoid function FDTitanGuard_Init()")
$aiFixtureName = if ($MortarWeapons) { 'fd_mortar_weapons_verify.nut' } else { 'fd_titan_ai_verify.nut' }
$aiFixtures = Get-Content -LiteralPath (Join-Path $PSScriptRoot ('../fixtures/' + $aiFixtureName)) -Raw
if ($MortarWeapons) {
    # Expose the production siege controller only in this disposable copy.
    $aiMortarPath = Join-Path $aiProfile 'mods\Northstar.CustomServers\mod\scripts\vscripts\ai\_ai_mortar_spectres.gnut'
    $aiMortarSource = Get-Content -LiteralPath $aiMortarPath -Raw
    $aiMortarSource = $aiMortarSource.Replace('untyped', "untyped`nglobal function MortarSpectreHarvesterSiege")
    $aiMortarSource = $aiMortarSource.Replace('thread MortarSpectreHarvesterSiege( spectre )', "spectre.s.fdReviewSiegeStarted <- true`n`t`t`tthread MortarSpectreHarvesterSiege( spectre )")
    [IO.File]::WriteAllText($aiMortarPath,$aiMortarSource,[Text.UTF8Encoding]::new($false))
}
# Fixtures share this script's private helpers only in the isolated profile.
[IO.File]::WriteAllText($aiSourcePath,($aiSource + "`n" + $aiFixtures),[Text.UTF8Encoding]::new($false))
$aiMeta = Get-Content -LiteralPath (Join-Path $aiMod 'mod.json') -Raw | ConvertFrom-Json
$aiMeta.Scripts[0].ServerCallback.After = 'FDAIVerify_Init'
[IO.File]::WriteAllText((Join-Path $aiMod 'mod.json'),($aiMeta | ConvertTo-Json -Depth 8),[Text.UTF8Encoding]::new($false))
$aiProcess = $null
$aiLog = $null
$aiText = ''
$aiStartedAt = Get-Date
try {
    $aiArgs = @('-dedicated','-multiple','-nostartupargs',('-profile=' + $aiProfileName),'-noplugins','-ip','127.0.0.1','-port',"$aiPort",'+hostport',"$aiPort",'+sv_hibernate_when_empty','0','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0','+setplaylist','fd_easy','+mp_gamemode','fd','+map',$Map)
    $aiProcess = Start-Process -FilePath (Join-Path $aiRoot 'NorthstarLauncher.exe') -ArgumentList $aiArgs -WorkingDirectory $aiRoot -WindowStyle Hidden -PassThru
    Write-Output "Started task-owned AI check PID $($aiProcess.Id), map=$Map port=$aiPort"
    $aiDeadline = (Get-Date).AddSeconds(50)
    do {
        Start-Sleep -Seconds 1
        $aiProcess.Refresh()
        if (Test-Path -LiteralPath (Join-Path $aiProfile 'logs')) {
            $aiCandidate = Get-ChildItem -LiteralPath (Join-Path $aiProfile 'logs') -Filter 'nslog*.txt' | Sort-Object LastWriteTime -Descending | Select-Object -First 1
            if ($aiCandidate) {
                $aiLog = $aiCandidate.FullName
                $aiText = Get-Content -LiteralPath $aiLog -Raw
                if ($aiText -match '\[FDAI-VERIFY\] FINISHED|COMPILE ERROR|SCRIPT ERROR') { break }
            }
        }
    } while (-not $aiProcess.HasExited -and (Get-Date) -lt $aiDeadline)
    if ($aiLog) {
        Copy-Item -LiteralPath $aiLog -Destination (Join-Path $aiReport "$Label-startup.log")
        Select-String -LiteralPath $aiLog -Pattern 'FDAI-VERIFY|FDTITAN|SCRIPT ERROR|COMPILE ERROR|ERROR:|fd_native_titans.nut' | Select-Object -Last 50 | ForEach-Object { $_.Line }
    }
} finally {
    if ($aiProcess) {
        # Let a completed fixture's native quit finish before checking identity.
        $aiProcess.WaitForExit(1000) | Out-Null
        $aiProcess.Refresh()
        if (-not $aiProcess.HasExited) {
            $aiIdentity = Get-CimInstance Win32_Process -Filter ("ProcessId = " + $aiProcess.Id)
            if ($aiIdentity.ExecutablePath -eq (Join-Path $aiRoot 'NorthstarLauncher.exe') -and $aiIdentity.CommandLine.Contains('-profile=' + $aiProfileName) -and $aiIdentity.CommandLine -match '-dedicated' -and $aiIdentity.CommandLine -match '-port 37018(?:\s|$)') {
                Stop-Process -Id $aiProcess.Id
                $aiProcess.WaitForExit(5000) | Out-Null
                Write-Output "Stopped exact task-owned AI check PID $($aiProcess.Id)"
            } else {
                $aiProcess.Refresh()
                if (-not $aiProcess.HasExited) { throw 'Refusing to stop changed process identity' }
            }
        }
    }
    @{label=$Label;map=$Map;port=$aiPort;pid=if($aiProcess){$aiProcess.Id}else{$null};stopped=$true;finished=($aiText -match '\[FDAI-VERIFY\] FINISHED');failed=($aiText -notmatch '\[FDAI-VERIFY\] FINISHED' -or $aiText -match 'COMPILE ERROR|SCRIPT ERROR|\[FDAI-VERIFY\] FAIL');profile=$aiProfileName;log=$aiLog;mortarWeapons=[bool]$MortarWeapons;scope='Native server/decision/navigation/weapon fixtures only; user gameplay remains required'} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $aiReport "$Label-status.json") -Encoding utf8
    $aiResolved = (Resolve-Path -LiteralPath $aiProfile).Path
    if (-not $aiResolved.StartsWith($aiTestRoot+'\',[StringComparison]::OrdinalIgnoreCase)) { throw 'AI cleanup escaped testing directory' }
    for ($aiCleanupAttempt = 0; $aiCleanupAttempt -lt 4; $aiCleanupAttempt++) {
        try { Remove-Item -LiteralPath $aiResolved -Recurse -Force; break }
        catch {
            if ($aiCleanupAttempt -eq 3) { throw }
            Start-Sleep -Milliseconds 500
        }
    }
}
if ($aiText -notmatch '\[FDAI-VERIFY\] FINISHED' -or $aiText -match 'COMPILE ERROR|SCRIPT ERROR|\[FDAI-VERIFY\] FAIL') { throw 'AI check failed; inspect the saved log' }
