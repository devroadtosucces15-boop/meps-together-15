<#
.SYNOPSIS
  Sends the console owner a push notification: "I'm ready to register, please read me the
  Link Device code". Only runs when YOU run it. Sends a fixed message plus the first name
  you type; no IP, computer name, account or other data.
  Needs notify.conf in the repo's top folder (the owner sends you that file privately).
.PARAMETER DryRun
  Show what would be sent, send nothing.
#>
[CmdletBinding()]
param([switch]$DryRun)
$ErrorActionPreference = 'Stop'
$conf = Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) 'notify.conf'

if (-not (Test-Path $conf)) {
    Write-Host "No notify.conf found. Ask the owner to send you theirs, and put it in the repo's top folder."
    Write-Host 'Or just ask them for the PS5 link code yourself (PS5: Settings > System > Remote Play > Link Device).'
    exit 1
}
function Get-Val([string]$key) {
    $line = Get-Content $conf | Where-Object { $_ -match "^$key=" } | Select-Object -First 1
    if ($line) { ($line -replace "^$key=", '').Trim().Trim('"').Trim("'") } else { '' }
}
$topic  = Get-Val 'NTFY_TOPIC'
$server = Get-Val 'NTFY_SERVER'; if (-not $server) { $server = 'https://ntfy.sh' }
if ($topic -notmatch '^[A-Za-z0-9_-]{8,64}$') { Write-Host 'notify.conf: NTFY_TOPIC is missing or invalid.'; exit 1 }
if ($server -notmatch '^https://[A-Za-z0-9.-]+(:[0-9]+)?$') { Write-Host 'notify.conf: NTFY_SERVER must look like https://ntfy.sh'; exit 1 }

# Once per 5 minutes, so nobody gets spammed.
$state = Join-Path $env:LOCALAPPDATA 'ps5kit-last-ask'
if (-not $DryRun -and (Test-Path $state)) {
    $last = [int64](Get-Content $state -ErrorAction SilentlyContinue)
    if (([DateTimeOffset]::UtcNow.ToUnixTimeSeconds() - $last) -lt 300) {
        Write-Host 'You already asked a few minutes ago. Give them a moment, then try again.'; exit 0
    }
}

$name = Read-Host "Your first name (so they know it's you)"
$name = ($name -replace '[^A-Za-z0-9 ._-]', '')
if ($name.Length -gt 40) { $name = $name.Substring(0, 40) }
if (-not $name) { $name = 'Someone' }
$msg = "$name is ready to register their PS5 Remote Play. On the PS5: sign in as $name's profile > Settings > System > Remote Play > Link Device, then tell $name the 8-digit code (valid a few minutes)."

if ($DryRun) { Write-Host "+ POST $server/<topic>  title='PS5 link code needed'"; Write-Host "+ message: $msg"; exit 0 }
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-RestMethod -Method Post -Uri "$server/$topic" -TimeoutSec 15 `
        -Headers @{ Title = 'PS5 link code needed'; Priority = 'high'; Tags = 'video_game' } `
        -Body ([Text.Encoding]::UTF8.GetBytes($msg)) | Out-Null
    [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() | Set-Content $state
    Write-Host 'Sent. Keep this window open; the owner will message you the code. Then type it into chiaki-ng.'
}
catch { Write-Host 'Could not send the message. Ask the owner for the code directly.'; exit 1 }
