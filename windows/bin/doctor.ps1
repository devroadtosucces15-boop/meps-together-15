<#
.SYNOPSIS  Read-only health check. Prints no keys, tokens or account data.
#>
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$script:fail = $false
function Ok($m)   { Write-Host "  [ ok ] $m" }
function Bad($m)  { Write-Host "  [FAIL] $m"; $script:fail = $true }
function Warn($m) { Write-Host "  [warn] $m" }

Write-Host 'App'
$installed = $false
if (Get-Command winget -ErrorAction SilentlyContinue) {
    $out = winget list --id StreetPea.chiaki-ng -e --accept-source-agreements 2>$null | Out-String
    $installed = $out -match 'StreetPea\.chiaki-ng'
}
if (-not $installed -and (Get-Command choco -ErrorAction SilentlyContinue)) {
    $installed = (choco list --local-only --exact chiaki-ng 2>$null | Out-String) -match '(?m)^chiaki-ng\s'
}
if ($installed) { Ok 'chiaki-ng installed' }
else { Warn 'chiaki-ng not found via winget/choco (a manual or portable install is fine; ignore this then)' }

Write-Host 'Controller'
$pads = Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue |
    Where-Object { $_.InstanceId -match 'VID_054C' -or $_.InstanceId -match '054C.*(0CE6|0DF2|05C4|09CC)' }
if ($pads) { Ok "Sony gamepad detected ($(@($pads).Count) device entries)" }
else { Warn 'no Sony gamepad detected right now (plug in or pair it)' }
if (Get-Process -Name 'DS4Windows' -ErrorAction SilentlyContinue) {
    Warn 'DS4Windows is running; it can hide the controller from chiaki-ng. Close it or turn off Hide DS4 Controller.'
}
if (Get-Process -Name 'steam' -ErrorAction SilentlyContinue) {
    Warn 'Steam is running; disable its PlayStation controller support or exit it while streaming.'
}

Write-Host 'Console registration'
# chiaki-ng stores its Qt settings under HKCU\Software\Chiaki on Windows (unverified here).
if (Test-Path 'HKCU:\Software\Chiaki') { Ok 'chiaki-ng settings exist (open the app to confirm your console is listed)' }
else { Warn 'no chiaki-ng settings found yet: register your console, see docs\REGISTER.md' }

Write-Host 'Video and audio'
# Qt keeps chiaki-ng's [settings] group under HKCU\Software\Chiaki\Chiaki\settings (layout unverified here).
$av = $null
try { $av = (Get-ItemProperty 'HKCU:\Software\Chiaki\Chiaki\settings' -Name 'audio_video_disabled' -ErrorAction Stop).audio_video_disabled } catch { }
if ($null -eq $av -or "$av" -eq '0') { Ok 'video and audio streaming enabled (or at the app default, which is on)' }
else { Bad "video/audio are turned off in chiaki-ng (value $av; 1 = audio off, 2 = video off, 3 = both): open its Settings and turn Disable Video / Disable Audio OFF" }

Write-Host 'Network'
& (Join-Path $here 'discover.ps1')
if ($LASTEXITCODE -eq 0) { Ok 'console answered discovery' }
else { Warn 'no console answered discovery (is it on, or in rest mode with network wake enabled?)' }

if ($script:fail) { exit 1 } else { exit 0 }
