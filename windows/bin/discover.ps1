<#
.SYNOPSIS
  Find PlayStation consoles on the local network (PS Remote Play discovery, UDP 9302).
  Read-only: sends the same discovery broadcast chiaki-ng uses and prints the replies.
.PARAMETER ConsoleIp
  Optional. Query one address instead of broadcasting on every interface.
#>
[CmdletBinding()]
param([string]$ConsoleIp)

$port = 9302
$msg  = [Text.Encoding]::ASCII.GetBytes("SRCH * HTTP/1.1`ndevice-discovery-protocol-version:00030010`n`0")

function Get-BroadcastTargets {
    $targets = @()
    foreach ($a in Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue) {
        if ($a.IPAddress -like '169.254.*' -or $a.IPAddress -eq '127.0.0.1') { continue }
        $ip   = [Net.IPAddress]::Parse($a.IPAddress).GetAddressBytes()
        $bits = [int]$a.PrefixLength
        if ($bits -lt 8 -or $bits -gt 30) { continue }
        $full = [uint64]4294967295
        $ipv  = ([uint64]$ip[0] -shl 24) -bor ([uint64]$ip[1] -shl 16) -bor ([uint64]$ip[2] -shl 8) -bor [uint64]$ip[3]
        $mask = ($full -shl (32 - $bits)) -band $full
        $b    = $ipv -bor ($full -bxor $mask)
        $targets += ('{0}.{1}.{2}.{3}' -f (($b -shr 24) -band 255), (($b -shr 16) -band 255), (($b -shr 8) -band 255), ($b -band 255))
    }
    if (-not $targets) { $targets = @('255.255.255.255') }
    $targets | Select-Object -Unique
}

$targets = if ($ConsoleIp) { @($ConsoleIp) } else { Get-BroadcastTargets }
$udp = New-Object Net.Sockets.UdpClient(0)
$udp.EnableBroadcast = $true
$udp.Client.ReceiveTimeout = 300
foreach ($t in $targets) {
    try { [void]$udp.Send($msg, $msg.Length, $t, $port) }
    catch { Write-Warning "skip ${t}: $($_.Exception.Message)" }
}

$found = @{}
$end = (Get-Date).AddSeconds(2.5)
while ((Get-Date) -lt $end) {
    try {
        $remote = New-Object Net.IPEndPoint([Net.IPAddress]::Any, 0)
        $data = $udp.Receive([ref]$remote)
        $lines = ([Text.Encoding]::UTF8.GetString($data)) -split "`n"
        $h = @{}
        foreach ($l in $lines) { if ($l -match '^([^:]+):(.*)$') { $h[$Matches[1].Trim().ToLower()] = $Matches[2].Trim() } }
        $found[$remote.Address.ToString()] = @{ Status = $lines[0].Trim(); Headers = $h }
    }
    catch [Net.Sockets.SocketException] { continue }
}
$udp.Close()

if ($found.Count -eq 0) {
    Write-Host 'No console answered. Check: PS5 on (or rest mode with network wake), same network, Remote Play enabled.'
    exit 1
}
foreach ($ip in $found.Keys) {
    $s = $found[$ip].Status; $h = $found[$ip].Headers
    $state = if ($s -like 'HTTP/1.1 200*') { 'READY' } elseif ($s -match '620') { 'REST MODE' } else { $s }
    $name = if ($h['host-name']) { $h['host-name'] } else { '?' }
    $type = if ($h['host-type']) { $h['host-type'] } else { '?' }
    '{0}  {1}  type={2}  state={3}' -f $ip, $name, $type, $state
}
exit 0
