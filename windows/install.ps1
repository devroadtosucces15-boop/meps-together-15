<#
.SYNOPSIS
  PS5 Remote Play Kit: one-command setup for Windows 10/11 (chiaki-ng).
  Installs (or updates to the latest), runs a health check, then opens the app.
.DESCRIPTION
  Uses winget (falls back to Chocolatey, then manual-download instructions).
  It never creates logins, tokens or console registrations: the Sony sign-in is yours.
.PARAMETER DryRun
  Print what would happen, change nothing.
.PARAMETER NoLaunch
  Do not open chiaki-ng at the end.
.PARAMETER AddFirewallRule
  Optional. Adds a Private-network inbound allow rule for chiaki-ng. Needs an elevated
  (Administrator) PowerShell. Usually unnecessary: click Allow on the Windows Firewall
  prompt the first time the app runs.
#>
[CmdletBinding()]
param(
    [switch]$DryRun,
    [switch]$NoLaunch,
    [switch]$AddFirewallRule
)
$ErrorActionPreference = 'Stop'
$WingetId = 'StreetPea.chiaki-ng'
$ChocoId  = 'chiaki-ng'
$Here     = Split-Path -Parent $MyInvocation.MyCommand.Path

function Step([string]$m) { Write-Host "`n==> $m" }
function Run([string]$desc, [scriptblock]$action) {
    if ($DryRun) { Write-Host "+ $desc" } else { & $action }
}
function Test-Installed {
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        $out = winget list --id $WingetId -e --accept-source-agreements 2>$null | Out-String
        if ($out -match [regex]::Escape($WingetId)) { return 'winget' }
    }
    if (Get-Command choco -ErrorAction SilentlyContinue) {
        $out = choco list --local-only --exact $ChocoId 2>$null | Out-String
        if ($out -match "(?m)^$ChocoId\s") { return 'choco' }
    }
    return $null
}

Step 'chiaki-ng'
$how = Test-Installed
if ($how -eq 'winget') {
    Write-Host 'Already installed. Checking for a newer release...'
    Run "winget upgrade --id=$WingetId -e" {
        winget upgrade --id=$WingetId -e --accept-package-agreements --accept-source-agreements
        # 0 = upgraded; "no applicable update" is also fine.
        if ($LASTEXITCODE -ne 0) { Write-Host 'Already on the latest version (or update skipped).' }
    }
}
elseif ($how -eq 'choco') {
    Write-Host 'Already installed. Checking for a newer release...'
    Run "choco upgrade $ChocoId -y (needs an Administrator shell)" {
        choco upgrade $ChocoId -y
        if ($LASTEXITCODE -ne 0) { Write-Host 'Update skipped (Chocolatey usually needs an Administrator shell).' }
    }
}
elseif (Get-Command winget -ErrorAction SilentlyContinue) {
    Write-Host 'Installing the latest release...'
    Run "winget install --id=$WingetId -e" {
        winget install --id=$WingetId -e --accept-package-agreements --accept-source-agreements
        if ($LASTEXITCODE -ne 0) { throw "winget exited with code $LASTEXITCODE" }
    }
}
elseif (Get-Command choco -ErrorAction SilentlyContinue) {
    Write-Host 'Installing the latest release...'
    Run "choco install $ChocoId -y (needs an Administrator shell)" {
        choco install $ChocoId -y
        if ($LASTEXITCODE -ne 0) { throw "choco exited with code $LASTEXITCODE" }
    }
}
else {
    Write-Host @'
Neither winget nor Chocolatey was found.
Manual route: download "chiaki-ng-win_x64-MSYS2-installer.exe" (or the portable zip;
use the win_arm64 files on ARM PCs) from
  https://github.com/chiaki-ng/chiaki-ng/releases/latest
run it, then run this script again.
'@
    exit 1
}

if ($AddFirewallRule) {
    Step 'Windows Firewall rule (Private networks only)'
    $candidates = @(
        "$env:ProgramFiles\chiaki-ng\chiaki.exe",
        "${env:ProgramFiles(x86)}\chiaki-ng\chiaki.exe",
        "$env:LOCALAPPDATA\Programs\chiaki-ng\chiaki.exe"
    )
    $exe = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $exe) {
        Write-Host 'Could not locate chiaki.exe. Skip this and click Allow on the firewall prompt at first launch.'
    }
    else {
        $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
        if (-not $isAdmin -and -not $DryRun) { throw 'Re-run this in an elevated (Administrator) PowerShell to add the firewall rule.' }
        Run "New-NetFirewallRule 'chiaki-ng (PS5 Remote Play)' for $exe, Private profile" {
            New-NetFirewallRule -DisplayName 'chiaki-ng (PS5 Remote Play)' -Direction Inbound `
                -Program $exe -Profile Private -Action Allow | Out-Null
        }
    }
}

Step 'Health check'
if ($DryRun) { Write-Host "+ $Here\bin\doctor.ps1" }
else { try { & (Join-Path $Here 'bin\doctor.ps1') } catch { Write-Host "Health check skipped: $($_.Exception.Message)" } }

Step 'Almost done'
Write-Host @'
Before you sign in, make sure the PS5 is ready (details: docs\PS5_SETUP.md):
  PS5 > Settings > System > Remote Play > Enable Remote Play
  PS5 > Settings > System > Power Saving > Features Available in Rest Mode:
        Stay Connected to the Internet + Enable Turning On PS5 from Network

Then, in chiaki-ng (opening now), your only steps are:
  1. Add / register your console (it should appear by itself).
  2. Sign in to your PlayStation account when the sign-in window opens.
  3. On the PS5: Settings > System > Remote Play > Link Device, and type the code shown.
  4. First launch: click Allow on the Windows Firewall prompt for PRIVATE networks.
  5. In chiaki-ng Settings make sure Disable Video and Disable Audio are OFF, so the
     stream shows and plays here at full quality (doctor.ps1 warns if they are on).
(Remote Play only needs the PlayStation login. EA/game accounts are already on the PS5.)

Can't read the link code yourself? Send the console owner this message:
  "Ready to register my PS5 Remote Play. Please sign in as my profile on the PS5, open Settings > System > Remote Play > Link Device, and tell me the 8-digit code (it expires in a few minutes)."
Plug in or pair your DualSense any time. Re-run this installer later to update.
'@

# Optional: ping the console owner for the Link Device code (only if they sent a notify.conf).
$notifyConf = Join-Path (Split-Path -Parent $Here) 'notify.conf'
if ((Test-Path $notifyConf) -and -not $DryRun -and [Environment]::UserInteractive) {
    $ans = Read-Host 'Need the PS5 link code from the owner? Send them a notification now? [y/N]'
    if ($ans -match '^[yY]') { try { & (Join-Path $Here 'bin\ask-owner-for-code.ps1') } catch { Write-Host 'Could not send the notification; ask the owner directly.' } }
}

if (-not $NoLaunch) {
    if ($DryRun) { Write-Host '+ launch chiaki-ng' }
    else { & (Join-Path $Here 'bin\ps5-remoteplay.ps1') }
}
