<#
.SYNOPSIS  Removes chiaki-ng. Keeps your login/registration unless -PurgeConfig is given.
.PARAMETER PurgeConfig
  Also deletes HKCU:\Software\Chiaki (where chiaki-ng's Qt settings are normally kept on
  Windows, including console keys and PSN tokens). Check the key exists first.
#>
[CmdletBinding()]
param([switch]$PurgeConfig)
$ErrorActionPreference = 'Stop'

if (Get-Command winget -ErrorAction SilentlyContinue) {
    winget uninstall --id=StreetPea.chiaki-ng -e
}
elseif (Get-Command choco -ErrorAction SilentlyContinue) {
    choco uninstall chiaki-ng -y
}
else {
    Write-Host 'Remove chiaki-ng from Settings > Apps (or delete the portable folder).'
}

Get-NetFirewallRule -DisplayName 'chiaki-ng (PS5 Remote Play)' -ErrorAction SilentlyContinue |
    ForEach-Object { Write-Host 'Removing firewall rule (needs Administrator)...'; $_ | Remove-NetFirewallRule }

if ($PurgeConfig) {
    if (Test-Path 'HKCU:\Software\Chiaki') {
        Remove-Item 'HKCU:\Software\Chiaki' -Recurse -Force
        Write-Host 'Deleted HKCU:\Software\Chiaki'
    }
    else { Write-Host 'No HKCU:\Software\Chiaki key found; nothing to delete.' }
}
else {
    Write-Host 'Settings and login kept. Use -PurgeConfig to delete them.'
}
