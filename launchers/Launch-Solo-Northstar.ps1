param([ValidateRange(1024,65535)][int]$Port=37016,[switch]$VerifyOnly,[switch]$NoDialog)
$ErrorActionPreference='Stop'
$fdGameRoot=Split-Path $PSScriptRoot -Parent
$fdGameExe=Join-Path $fdGameRoot 'NorthstarLauncher.exe'
try {
    $fdDefaultProfile=Get-Item -LiteralPath (Join-Path $fdGameRoot 'R2Northstar')
    $fdUsesDefaultFD=$fdDefaultProfile.LinkType -eq 'Junction' -and @($fdDefaultProfile.Target)[0] -eq (Join-Path $fdGameRoot 'R2NorthstarSoloFD')
    $fdExisting=@(Get-CimInstance Win32_Process -Filter "Name = 'NorthstarLauncher.exe'" | Where-Object {
        $_.ExecutablePath -eq $fdGameExe -and ($_.CommandLine -match '(?:^|\s)-profile=R2NorthstarSoloFD(?:\s|$)' -or ($fdUsesDefaultFD -and ($_.CommandLine -notmatch '(?:^|\s)-profile=' -or $_.CommandLine -match '(?:^|\s)-profile=R2Northstar(?:\s|$)'))) -and $_.CommandLine -notmatch '(?:^|\s)-dedicated(?:\s|$)'
    })
    if($fdExisting.Count){
        if(!$NoDialog){Add-Type -AssemblyName PresentationFramework;[Windows.MessageBox]::Show('Northstar with Frontier Defense is already open. Return to its window.','Solo Frontier Defense')|Out-Null}
        return [pscustomobject]@{Status='already-open';ProcessId=$fdExisting[0].ProcessId;Port=$Port}
    }
    if(Get-NetUDPEndpoint -LocalPort $Port -ErrorAction SilentlyContinue){throw "UDP port $Port is in use. Close the old local server normally, or choose another -Port in this shortcut. Nothing was started."}
    # Northstar binds before UI scripts and silently increments a busy port.
    # Probe the same wildcard/dual-stack address before launching the game.
    $fdSocket=[Net.Sockets.Socket]::new([Net.Sockets.AddressFamily]::InterNetworkV6,[Net.Sockets.SocketType]::Dgram,[Net.Sockets.ProtocolType]::Udp)
    try {
        $fdSocket.DualMode=$true
        $fdSocket.ExclusiveAddressUse=$true
        $fdSocket.Bind([Net.IPEndPoint]::new([Net.IPAddress]::IPv6Any,$Port))
    } finally { $fdSocket.Dispose() }
    if($VerifyOnly){return [pscustomobject]@{Status='ready';Port=$Port}}
    $fdArguments=@('-nostartupargs','-multiple','-profile=R2NorthstarSoloFD','-noplugins','-novid','-console','-w','1920','-h','1080','-port',([string]$Port),'+hostport',([string]$Port))
    $fdGame=Start-Process -FilePath $fdGameExe -ArgumentList $fdArguments -WorkingDirectory $fdGameRoot -PassThru
    return [pscustomobject]@{Status='launched';ProcessId=$fdGame.Id;Port=$Port}
} catch {
    if($NoDialog){throw}
    Add-Type -AssemblyName PresentationFramework
    [Windows.MessageBox]::Show($_.Exception.Message,'Solo Frontier Defense')|Out-Null
}
