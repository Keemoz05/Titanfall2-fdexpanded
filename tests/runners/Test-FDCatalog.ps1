param(
    [Parameter(Mandatory=$true)][string]$GameRoot,
    [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+$')][string]$Label,
    [ValidateRange(37017,37029)][int]$Port=37019,
    [ValidateRange(1024,2560)][int]$Width=1280,
    [ValidateRange(720,1440)][int]$Height=900,
    [switch]$DirectLaunch,
    [switch]$ModelOnly,
    [switch]$MenuOnly,
    [switch]$TraceText,
    [switch]$PlainTextProbe,
    [switch]$ComponentOnly,
    [switch]$Interactive
)
$ErrorActionPreference='Stop'
if($ComponentOnly -and (-not $MenuOnly -or $DirectLaunch)){throw 'ComponentOnly requires MenuOnly without DirectLaunch; it does not test rendered frames'}
$fdRoot=(Resolve-Path -LiteralPath $GameRoot).Path
$fdTestRoot=[IO.Path]::GetFullPath((Join-Path $fdRoot '.fd-preparation\testing'))
$fdProfileName='.fd-preparation\testing\fd-catalog\'+$Label
$fdProfile=[IO.Path]::GetFullPath((Join-Path $fdRoot $fdProfileName))
if(-not $fdProfile.StartsWith($fdTestRoot+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Test profile escaped testing directory'}
if(Test-Path -LiteralPath $fdProfile){throw 'Choose a fresh label'}
if(Get-NetUDPEndpoint -LocalPort $Port -ErrorAction SilentlyContinue){throw 'Test port occupied'}
$fdReport=Join-Path $fdRoot '.fd-preparation\test-results\fd-catalog-2026-10-14'
$fdProcess=$null
$fdLog=$null
$fdText=''
$fdPass=$false
$fdStarted=Get-Date
try {
    New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods'),$fdReport -Force|Out-Null
    Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD\Northstar.dll') -Destination $fdProfile
    foreach($fdName in @('Northstar.Client','Northstar.Custom','Northstar.CustomServers','Local.FDNativeTitans','Local.FDQuickTest','Local.FDPowers','Local.FDBetterKits','Local.FDRoguelike','Local.FDSolo','peepee.Titanframework','Moblin.Archon','Dinorush.Brute4','Raintrap341.EntityStatus')){
        Copy-Item -LiteralPath (Join-Path $fdRoot ('R2NorthstarSoloFD\mods\'+$fdName)) -Destination (Join-Path $fdProfile 'mods') -Recurse
    }
    $fdMod=Join-Path $fdProfile 'mods\Local.FDRoguelike'
    if($TraceText){
        $fdStylePath=Join-Path $fdMod 'mod\scripts\vscripts\ui\fd_rl_style.nut'
        $fdStyleText=(Get-Content -LiteralPath $fdStylePath -Raw).Replace('var original=Hud_GetChild(textOwner,name)', 'print("[FD-CATALOG] STYLE begin "+name); var original=Hud_GetChild(textOwner,name)').Replace('foreach ( string line in split(paragraph,"\n") )','print("[FD-CATALOG] STYLE measure "+name+" space="+space); foreach ( string line in split(paragraph,"\n") )').Replace('int style=FDRL_TextStyle(paragraph,start,word)','print("[FD-CATALOG] STYLE word "+word); int style=FDRL_TextStyle(paragraph,start,word)')
        [IO.File]::WriteAllText($fdStylePath,$fdStyleText,[Text.UTF8Encoding]::new($false))
    }
    if($PlainTextProbe){
        $fdStylePath=Join-Path $fdMod 'mod\scripts\vscripts\ui\fd_rl_style.nut'
        $fdStyleText=(Get-Content -LiteralPath $fdStylePath -Raw).Replace('Hud_SetVisible(original,false)','Hud_SetVisible(original,false); if(GetConVarBool("fd_catalog_plain_text")) { Hud_SetVisible(original,true); return }')
        [IO.File]::WriteAllText($fdStylePath,$fdStyleText,[Text.UTF8Encoding]::new($false))
        foreach($fdResourceName in @('fd_rl_shop.menu','fd_rl_reward.menu','fd_rl_catalog_content.res')){
            $fdResourcePath=Join-Path $fdMod ('mod/resource/ui/menus/'+$fdResourceName)
            $fdResourceText=[regex]::Replace((Get-Content -LiteralPath $fdResourcePath -Raw),'(?m)^\w+Styled\r?\n\{[^{}]*\}\r?\n','')
            [IO.File]::WriteAllText($fdResourcePath,$fdResourceText,[Text.UTF8Encoding]::new($false))
        }
    }
    $fdProfileScript=Join-Path $fdMod 'mod\scripts\vscripts\fd_rl_profile.nut'
    [IO.File]::AppendAllText($fdProfileScript,"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_aegis_profile_verify.nut') -Raw),[Text.UTF8Encoding]::new($false))
    $fdGameScript=Join-Path $fdProfile 'mods\Northstar.Custom\mod\scripts\vscripts\gamemodes\_gamemode_fd.nut'
    $fdGameSource=(Get-Content -LiteralPath $fdGameScript -Raw).Replace('untyped',"untyped`nglobal function FDRate_Verify")
    [IO.File]::WriteAllText($fdGameScript,$fdGameSource+"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_aegis_rate_verify.nut') -Raw),[Text.UTF8Encoding]::new($false))
    [IO.File]::AppendAllText((Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_server.nut'),"`n"+(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_balance_verify.nut') -Raw),[Text.UTF8Encoding]::new($false))
    $fdFixture=(Get-Content -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_catalog_verify.nut') -Raw).Replace('FDRL_UIState(', 'FDCatalog_RenderUIState(')
    # Measure the actual live server warnings, not just the normal price footer.
    $fdCatalogServer=Get-Content -LiteralPath (Join-Path $fdMod 'mod/scripts/vscripts/fd_rl_server.nut') -Raw
    $fdBuyBlocked=[regex]::Match($fdCatalogServer,'(?s)string function FDRL_BuyBlocked\([^}]+\}').Value
    $fdWarnings=@([regex]::Matches($fdBuyBlocked,'return "([^"]+)"')|ForEach-Object {$_.Groups[1].Value})
    if(!$fdWarnings.Count){throw 'Could not read the native catalog warning strings'}
    $fdWarningJSON=ConvertTo-Json -InputObject $fdWarnings -Compress
    $fdFixture+="`n#if UI`narray<string> function FDCatalog_BlockedReasons() { return $fdWarningJSON }`n#endif`n"
    # A wrapped Label reports its box width. Clone its font into a hidden,
    # unwrapped metric label only in this test copy.
    $fdCatalogResource=Join-Path $fdMod 'mod/resource/ui/menus/fd_rl_catalog_content.res'
    $fdCatalogResourceText=[IO.File]::ReadAllText($fdCatalogResource)
    $fdFooterMetric=[regex]::Match($fdCatalogResourceText,'(?ms)^CatalogState0\s*\{[^}]*\}').Value
    if(-not $fdFooterMetric){throw 'Could not clone the catalog footer font for measurement'}
    $fdFooterMetric=$fdFooterMetric.Replace('CatalogState0','FooterMeasure').Replace('wrap 1','wrap 0').Replace('wide 100','wide 4000')
    $fdCatalogResourceText=$fdCatalogResourceText.Insert($fdCatalogResourceText.LastIndexOf('}'),$fdFooterMetric+"`n")
    [IO.File]::WriteAllText($fdCatalogResource,$fdCatalogResourceText,[Text.UTF8Encoding]::new($false))
    if($ComponentOnly){
        $fdFixture=$fdFixture.Replace('wait 0.05','').Replace('wait 0.5','')
        $fdFixture=[regex]::Replace($fdFixture,'(?m)^\s*ClientCommand\("jpeg [^\r\n]+','')
    }
    $fdMenuScript=Join-Path $fdMod 'mod\scripts\vscripts\ui\fd_rl_menu.nut'
    $fdMenuSource=(Get-Content -LiteralPath $fdMenuScript -Raw).Replace('global function FDRL_UIState',"global function FDRL_UIState`nglobal function FDCatalog_RenderUIState").Replace('void function FDRL_UIState(', 'void function FDCatalog_RenderUIState(')
    $fdMenuSource+="`nvoid function FDRL_UIState(string json) { if(!GetConVarBool(`"fd_catalog_render_fixture`")) FDCatalog_RenderUIState(json) }`n"
    [IO.File]::WriteAllText($fdMenuScript,$fdMenuSource,[Text.UTF8Encoding]::new($false))
    foreach($fdScript in @('fd_rl_server.nut','ui\fd_rl_catalog.nut')){
        $fdScriptPath=Join-Path $fdMod ('mod\scripts\vscripts\'+$fdScript)
        $fdScriptText=Get-Content -LiteralPath $fdScriptPath -Raw
        if($PlainTextProbe -and $fdScript -eq 'ui\fd_rl_catalog.nut'){$fdScriptText=$fdScriptText.Replace('Hud_SetVisible(FDRL_CatalogChild("CatalogDescription"+i+"Styled"),visible)','if(!GetConVarBool("fd_catalog_plain_text")) Hud_SetVisible(FDRL_CatalogChild("CatalogDescription"+i+"Styled"),visible)')}
        if($fdScript -eq 'fd_rl_server.nut'){$fdScriptText=$fdScriptText.Replace('untyped',"untyped`nglobal function FDCatalog_ServerInit")}
        [IO.File]::WriteAllText($fdScriptPath,$fdScriptText+"`n"+$fdFixture,[Text.UTF8Encoding]::new($false))
    }
    $fdMeta=Get-Content -LiteralPath (Join-Path $fdMod 'mod.json') -Raw|ConvertFrom-Json
    ($fdMeta.Scripts|Where-Object Path -eq 'ui/fd_rl_catalog.nut')|ForEach-Object {$_|Add-Member -NotePropertyName UICallback -NotePropertyValue @{After='FDCatalog_UIInit'}}
    if($MenuOnly -and -not $DirectLaunch){
        ($fdMeta.Scripts|Where-Object Path -eq 'ui/fd_rl_catalog.nut').PSObject.Properties.Remove('UICallback')
        $fdSoloMetaPath=Join-Path $fdProfile 'mods/Local.FDSolo/mod.json'
        $fdSoloMeta=Get-Content -LiteralPath $fdSoloMetaPath -Raw|ConvertFrom-Json
        ($fdSoloMeta.Scripts|Where-Object Path -eq 'fd_solo.nut')|Add-Member -NotePropertyName UICallback -NotePropertyValue @{After='FDCatalog_UIInit'}
        [IO.File]::WriteAllText($fdSoloMetaPath,($fdSoloMeta|ConvertTo-Json -Depth 12),[Text.UTF8Encoding]::new($false))
    }
    ($fdMeta.Scripts|Where-Object Path -eq 'fd_rl_server.nut').ServerCallback.After='FDCatalog_ServerInit'
    $fdMeta.ConVars+=@{Name='fd_catalog_port';DefaultValue=[string]$Port},@{Name='fd_catalog_done';DefaultValue='0'},@{Name='fd_catalog_label';DefaultValue=$Label}
    $fdMeta.ConVars+=@{Name='fd_catalog_presentation_done';DefaultValue='0'}
    $fdMeta.ConVars+=@{Name='fd_catalog_native_ready';DefaultValue='0'}
    $fdMeta.ConVars+=@{Name='fd_catalog_render_fixture';DefaultValue='0'}
    $fdMeta.ConVars+=@{Name='fd_catalog_plain_text';DefaultValue=$(if($PlainTextProbe){'1'}else{'0'})}
    $fdMeta.ConVars+=@{Name='fd_catalog_component';DefaultValue=$(if($ComponentOnly){'1'}else{'0'})}
    $fdMeta.ConVars+=@{Name='fd_catalog_direct';DefaultValue=$(if($DirectLaunch){'1'}else{'0'})}
    $fdMeta.ConVars+=@{Name='fd_catalog_model_only';DefaultValue=$(if($ModelOnly){'1'}else{'0'})},@{Name='fd_catalog_menu_only';DefaultValue=$(if($MenuOnly){'1'}else{'0'})}
    if($DirectLaunch -and -not $MenuOnly){($fdMeta.ConVars|Where-Object Name -eq 'fd_rl_local_progression').DefaultValue='0'}
    [IO.File]::WriteAllText((Join-Path $fdMod 'mod.json'),($fdMeta|ConvertTo-Json -Depth 12),[Text.UTF8Encoding]::new($false))
    $fdArgs=@('-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-nosound','-windowed','-w',"$Width",'-h',"$Height",'-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port",'+not_focus_sleep','0','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0')
    if($DirectLaunch){$fdArgs+=@('+fd_solo_active','1','+setplaylist','fd_easy','+mp_gamemode','fd','+map','mp_homestead')}
    if($ModelOnly){$fdArgs=@('-dedicated','-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-nosound','-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port",'+sv_hibernate_when_empty','0','+ns_report_server_to_masterserver','0','+setplaylist','fd_easy','+mp_gamemode','fd','+map','mp_homestead')}
    $fdWindowStyle=if($Interactive){'Normal'}else{'Hidden'}
    $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle $fdWindowStyle -PassThru
    Write-Output "Started test-owned PID $($fdProcess.Id)"
    $fdDeadline=(Get-Date).AddSeconds(240)
    do {
        Start-Sleep -Seconds 1
        $fdProcess.Refresh()
        if(Test-Path -LiteralPath (Join-Path $fdProfile 'logs')){
            $fdCandidate=Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt'|Where-Object {$_.CreationTime -ge $fdStarted.AddSeconds(-1)}|Sort-Object CreationTime|Select-Object -First 1
            if($fdCandidate){$fdLog=$fdCandidate.FullName;$fdText=Get-Content -LiteralPath $fdLog -Raw}
            if($fdText -match '\[FD-CATALOG\] FAIL|\[FD-AEGIS-RATE\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){break}
            $fdRatePassed=(-not($MenuOnly -and $DirectLaunch)) -or $fdText -match '\[FD-AEGIS-RATE\] PASS'
            $fdMenuPassed=if($ComponentOnly){$fdText -match '\[FD-CATALOG\] PASS COMPONENT'}else{$fdText -match '\[FD-CATALOG\] PASS UI all 45 native cards'}
            if($fdRatePassed -and (($ModelOnly -and $fdText -match '\[FD-CATALOG\] PASS MODEL') -or ($MenuOnly -and $fdMenuPassed) -or ($fdText -match '\[FD-CATALOG\] PASS SERVER' -and $fdMenuPassed))){ $fdPass=$true;break }
        }
    }while(-not $fdProcess.HasExited -and (Get-Date) -lt $fdDeadline)
} finally {
    if($fdProcess){
        # A menu fixture can quit normally just after flushing its pass marker.
        # Let teardown finish before querying identity; CIM can briefly return
        # an exiting process without its executable path or command line.
        $fdProcess.WaitForExit(3000)|Out-Null
        $fdProcess.Refresh()
        if(-not $fdProcess.HasExited){
            $fdIdentity=Get-CimInstance Win32_Process -Filter "ProcessId = $($fdProcess.Id)"
            if($null -eq $fdIdentity){$fdProcess.Refresh();if(-not $fdProcess.HasExited){throw 'Test process identity unavailable'}}
            else {
                if($fdIdentity.ExecutablePath -ne (Join-Path $fdRoot 'NorthstarLauncher.exe') -or -not $fdIdentity.CommandLine.Contains('-profile='+$fdProfileName)){throw 'Refusing to stop a process with changed identity'}
                Stop-Process -Id $fdProcess.Id
            }
            $fdProcess.WaitForExit(5000)|Out-Null
        }
    }
    if($fdLog){
        $fdText=Get-Content -LiteralPath $fdLog -Raw
        Copy-Item -LiteralPath $fdLog -Destination (Join-Path $fdReport ($Label+'-native.log'))
        if($fdText -match '\[FD-CATALOG\] FAIL|\[FD-AEGIS-RATE\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){$fdPass=$false}
    }
    foreach($fdImage in Get-ChildItem -LiteralPath (Join-Path $fdRoot 'r2\screenshots') -Filter ('fd_presentation_'+$Label+'-*.jpg') -File -ErrorAction SilentlyContinue){
        Copy-Item -LiteralPath $fdImage.FullName -Destination (Join-Path $fdReport $fdImage.Name)
        Remove-Item -LiteralPath $fdImage.FullName
    }
    if(Test-Path -LiteralPath $fdProfile){
        $fdResolved=(Resolve-Path -LiteralPath $fdProfile).Path
        if(-not $fdResolved.StartsWith($fdTestRoot+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Refusing cleanup outside testing directory'}
        for($fdCleanupAttempt=0;$fdCleanupAttempt -lt 5;$fdCleanupAttempt++){
            try { Remove-Item -LiteralPath $fdResolved -Recurse -Force; break }
            catch { if($fdCleanupAttempt -eq 4){throw}; Start-Sleep -Milliseconds 400 }
        }
    }
    $fdViewport=[regex]::Match($fdText,'\[FD-CATALOG\] VIEWPORT (\d+)x(\d+)')
    @{label=$Label;pass=$fdPass;componentOnly=[bool]$ComponentOnly;plainTextProbe=[bool]$PlainTextProbe;renderedFramesVerified=($fdPass -and -not $ComponentOnly -and -not $ModelOnly -and -not $PlainTextProbe);width=$Width;height=$Height;actualWidth=if($fdViewport.Success){[int]$fdViewport.Groups[1].Value}else{$null};actualHeight=if($fdViewport.Success){[int]$fdViewport.Groups[2].Value}else{$null};profileRemoved=(-not(Test-Path -LiteralPath $fdProfile));pid=if($fdProcess){$fdProcess.Id}else{$null}}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $fdReport ($Label+'-status.json'))
}
$fdText -split "`n"|Where-Object {$_ -match '\[FD-CATALOG\]|\[FD-AEGIS-RATE\]|COMPILE ERROR|SCRIPT ERROR|FAIL' -and $_ -notmatch 'flush'}|Select-Object -Last 40
if(-not $fdPass){throw 'Native catalog checks failed; see retained log'}
