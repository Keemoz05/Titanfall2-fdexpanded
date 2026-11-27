param(
    [string]$GameRoot,
    [Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9-]+$')][string]$Label,
    [ValidateRange(37017,37029)][int]$Port=37024,
    [ValidateRange(1280,1920)][int]$Width=1280,
    [ValidateRange(720,1080)][int]$Height=720,
    [switch]$Pointer
)
$ErrorActionPreference='Stop'
if(-not $GameRoot){$GameRoot=Join-Path $PSScriptRoot '../..'}
$fdRoot=(Resolve-Path -LiteralPath $GameRoot).Path
$fdTesting=[IO.Path]::GetFullPath((Join-Path $fdRoot '.fd-preparation/testing'))
$fdProfileName='.fd-preparation\testing\fd-profiles-native\'+$Label
$fdProfile=[IO.Path]::GetFullPath((Join-Path $fdRoot $fdProfileName))
$fdReport=Join-Path $fdRoot '.fd-preparation/test-results/fd-profiles-menu-2026-10-29'
if(-not $fdProfile.StartsWith($fdTesting+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Test path escaped testing directory'}
if(Test-Path -LiteralPath $fdProfile){throw 'Choose a fresh test label'}
if(Get-NetUDPEndpoint -LocalPort $Port -ErrorAction SilentlyContinue){throw "Test port $Port is occupied"}
$fdProcess=$null
$fdText=''
$fdLog=$null
$fdPass=$false
$fdFailure=$null
$fdPointerStep=0
$fdPointerSeen=0
$fdPointerClicks=0
if($Pointer){
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Threading;

public static class FDProfilePointer {
    [StructLayout(LayoutKind.Sequential)] struct Point { public int X, Y; }
    [StructLayout(LayoutKind.Sequential)] struct Rect { public int Left, Top, Right, Bottom; }
    [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr window);
    [DllImport("user32.dll")] static extern bool BringWindowToTop(IntPtr window);
    [DllImport("user32.dll")] static extern bool IsIconic(IntPtr window);
    [DllImport("user32.dll")] static extern bool ShowWindowAsync(IntPtr window, int command);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr window, out uint processId);
    [DllImport("user32.dll")] static extern bool AttachThreadInput(uint from, uint to, bool attach);
    [DllImport("kernel32.dll")] static extern uint GetCurrentThreadId();
    [DllImport("user32.dll")] static extern bool GetClientRect(IntPtr window, out Rect rect);
    [DllImport("user32.dll")] static extern bool ClientToScreen(IntPtr window, ref Point point);
    [DllImport("user32.dll")] static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")] static extern IntPtr SetThreadDpiAwarenessContext(IntPtr context);
    [DllImport("user32.dll")] static extern void mouse_event(uint flags, uint x, uint y, uint data, UIntPtr extra);

    public static bool Click(IntPtr window, uint pid, double x, double y, double width, double height) {
        uint owner;
        if (window == IntPtr.Zero || GetWindowThreadProcessId(window, out owner) == 0 || owner != pid) return false;
        if (!(x >= 0 && x < width && y >= 0 && y < height)) return false;
        if (GetForegroundWindow() != window) {
            if (IsIconic(window)) ShowWindowAsync(window, 9);
            SetForegroundWindow(window);
            IntPtr foreground = GetForegroundWindow();
            if (foreground != window && foreground != IntPtr.Zero) {
                uint ignored;
                uint foregroundThread = GetWindowThreadProcessId(foreground, out ignored);
                uint currentThread = GetCurrentThreadId();
                if (foregroundThread != currentThread && AttachThreadInput(currentThread, foregroundThread, true)) {
                    try {
                        BringWindowToTop(window);
                        SetForegroundWindow(window);
                    } finally {
                        AttachThreadInput(currentThread, foregroundThread, false);
                    }
                }
            }
        }
        if (GetForegroundWindow() != window) return false;

        IntPtr dpi = SetThreadDpiAwarenessContext(new IntPtr(-4));
        try {
            Rect rect;
            if (!GetClientRect(window, out rect) || rect.Right <= 0 || rect.Bottom <= 0) return false;
            Point point = new Point { X = (int)(x * rect.Right / width), Y = (int)(y * rect.Bottom / height) };
            if (!ClientToScreen(window, ref point) || !SetCursorPos(point.X, point.Y)) return false;
            Thread.Sleep(150);
            if (GetForegroundWindow() != window) return false;
            mouse_event(2, 0, 0, 0, UIntPtr.Zero);
            Thread.Sleep(80);
            mouse_event(4, 0, 0, 0, UIntPtr.Zero);
            return true;
        } finally {
            if (dpi != IntPtr.Zero) SetThreadDpiAwarenessContext(dpi);
        }
    }
}
'@
}
try {
    New-Item -ItemType Directory -Path (Join-Path $fdProfile 'mods'),$fdReport -Force|Out-Null
    Copy-Item -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD/Northstar.dll') -Destination $fdProfile
    foreach($fdSource in Get-ChildItem -LiteralPath (Join-Path $fdRoot 'R2NorthstarSoloFD/mods') -Directory){
        Copy-Item -LiteralPath $fdSource.FullName -Destination (Join-Path $fdProfile 'mods') -Recurse
    }
    $fdMod=Join-Path $fdProfile 'mods/Local.FDRoguelike'
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot '../fixtures/fd_profiles_native_verify.nut') -Destination (Join-Path $fdMod 'mod/scripts/vscripts')
    $fdMetaPath=Join-Path $fdMod 'mod.json'
    $fdMeta=Get-Content -LiteralPath $fdMetaPath -Raw|ConvertFrom-Json
    $fdMeta.Scripts+=@{Path='fd_profiles_native_verify.nut';RunOn='UI || MP';UICallback=@{After='FDProfilesNative_Init'};ServerCallback=@{After='FDProfilesNative_ServerInit'};ClientCallback=@{After='FDProfilesNative_ClientInit'}}
    $fdMeta.ConVars+=@{Name='fd_profiles_test_label';DefaultValue=$Label}
    $fdMeta.ConVars+=@{Name='fd_profiles_test_pointer';DefaultValue=if($Pointer){'1'}else{'0'}}
    [IO.File]::WriteAllText($fdMetaPath,($fdMeta|ConvertTo-Json -Depth 12),[Text.UTF8Encoding]::new($false))
    $fdArgs=@('-multiple','-nostartupargs',('-profile='+$fdProfileName),'-noplugins','-novid','-nosound','-windowed','-w',"$Width",'-h',"$Height",'-ip','127.0.0.1','-port',"$Port",'+hostport',"$Port",'+not_focus_sleep','0','+ns_report_server_to_masterserver','0','+ns_report_sp_server_to_masterserver','0')
    $fdWindowStyle=if($Pointer){'Normal'}else{'Hidden'}
    $fdProcess=Start-Process -FilePath (Join-Path $fdRoot 'NorthstarLauncher.exe') -ArgumentList $fdArgs -WorkingDirectory $fdRoot -WindowStyle $fdWindowStyle -PassThru
    Write-Output "Started test-owned PID $($fdProcess.Id)"
    $fdDeadline=(Get-Date).AddSeconds($(if($Pointer){210}else{150}))
    do {
        Start-Sleep -Seconds 1
        $fdProcess.Refresh()
        if(Test-Path -LiteralPath (Join-Path $fdProfile 'logs')){
            $fdCandidate=Get-ChildItem -LiteralPath (Join-Path $fdProfile 'logs') -Filter 'nslog*.txt'|Sort-Object CreationTime|Select-Object -First 1
            if($fdCandidate){$fdLog=$fdCandidate.FullName;$fdText=Get-Content -LiteralPath $fdLog -Raw}
            if($fdText -match '\[FD-PROFILES-NATIVE\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){break}
            if($Pointer -and !$fdProcess.HasExited){
                $fdRequests=[regex]::Matches($fdText,'\[FD-PROFILES-NATIVE\] CLICK (\d+) (\S+) (\d+) (\d+) (\d+) (\d+)')
                if($fdRequests.Count){
                    $fdClick=$fdRequests[$fdRequests.Count-1].Groups
                    $fdStep=[int]$fdClick[1].Value
                    if($fdStep -gt $fdPointerSeen){
                        $fdPointerSeen=$fdStep
                        Write-Output "Pointer requested for $($fdClick[2].Value)"
                    }
                    if($fdStep -gt $fdPointerStep -and [FDProfilePointer]::Click($fdProcess.MainWindowHandle,$fdProcess.Id,
                        $fdClick[3].Value,$fdClick[4].Value,$fdClick[5].Value,$fdClick[6].Value)){
                        $fdPointerStep=$fdStep
                        $fdPointerClicks++
                        Write-Output "Clicked $($fdClick[2].Value) in test-owned window"
                    }
                }
            }
        }
    }while(-not $fdProcess.HasExited -and (Get-Date) -lt $fdDeadline)
} finally {
    if($fdProcess){
        $fdProcess.Refresh()
        if(-not $fdProcess.HasExited){
            # Use the original process handle from Start-Process so a reused
            # PID cannot point the cleanup at another game instance.
            try { $fdProcess.Kill() }
            catch { if(-not $fdProcess.HasExited){throw} }
            $fdProcess.WaitForExit(5000)|Out-Null
        }
    }
    if($fdLog){
        $fdText=Get-Content -LiteralPath $fdLog -Raw
        Copy-Item -LiteralPath $fdLog -Destination (Join-Path $fdReport ($Label+'-native.log'))
        $fdPass=$fdText -match '\[FD-PROFILES-NATIVE\] PASS UI' -and $fdText -match '\[FD-PROFILES-NATIVE\] PASS SERVER' -and $fdText -match '\[FD-PROFILES-NATIVE\] PASS CLIENT' -and $fdText -notmatch '\[FD-PROFILES-NATIVE\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'
        if($Pointer){
            $fdRequestCount=[regex]::Matches($fdText,'\[FD-PROFILES-NATIVE\] CLICK \d+').Count
            if($fdPointerClicks -ne $fdRequestCount){
                Write-Output "Pointer input mismatch. Sent $fdPointerClicks of $fdRequestCount requested clicks."
                $fdPass=$false
            }
        }
    }
    if(Test-Path -LiteralPath $fdProfile){
        foreach($fdImage in Get-ChildItem -LiteralPath (Join-Path $fdRoot 'r2/screenshots') -Filter ('fd_profiles_'+$Label+'-*.jpg') -File -ErrorAction SilentlyContinue){
            Move-Item -LiteralPath $fdImage.FullName -Destination (Join-Path $fdReport $fdImage.Name)
        }
        $fdResolved=(Resolve-Path -LiteralPath $fdProfile).Path
        if(-not $fdResolved.StartsWith($fdTesting+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Refusing cleanup outside testing directory'}
        for($fdAttempt=0;$fdAttempt -lt 5;$fdAttempt++){
            try {Remove-Item -LiteralPath $fdResolved -Recurse -Force;break}
            catch {if($fdAttempt -eq 4){throw};Start-Sleep -Milliseconds 400}
        }
    }
    if(-not $fdPass){
        $fdFailure=if(-not $fdLog){'No Northstar startup log was produced. The native fixture did not run.'}
        elseif($fdText -match '\[FD-PROFILES-NATIVE\] FAIL|COMPILE ERROR|SCRIPT ERROR|Host_Error|FatalError|Northstar has crashed'){'Native profile verification failed. Inspect the retained log.'}
        else{'The native profile fixture did not complete. Inspect the retained log and pointer results.'}
    }
    @{label=$Label;pass=$fdPass;failure=$fdFailure;width=$Width;height=$Height;pointerClicks=$fdPointerClicks;profileRemoved=(-not(Test-Path -LiteralPath $fdProfile));pid=if($fdProcess){$fdProcess.Id}else{$null}}|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $fdReport ($Label+'-status.json'))
}
$fdText -split "`n"|Where-Object {$_ -match '\[FD-PROFILES-NATIVE\]|COMPILE ERROR|SCRIPT ERROR|\[error\]'}
if(-not $fdPass){throw $fdFailure}
