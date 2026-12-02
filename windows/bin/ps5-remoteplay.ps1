<#
.SYNOPSIS  Starts chiaki-ng. Extra arguments are passed through (when launched by path).
#>
# 1. On PATH or a usual install folder
$cmd = Get-Command chiaki.exe -ErrorAction SilentlyContinue
$exe = if ($cmd) { $cmd.Source } else {
    @("$env:ProgramFiles\chiaki-ng\chiaki.exe",
      "${env:ProgramFiles(x86)}\chiaki-ng\chiaki.exe",
      "$env:LOCALAPPDATA\Programs\chiaki-ng\chiaki.exe") |
      Where-Object { Test-Path $_ } | Select-Object -First 1
}
if ($exe) { Start-Process -FilePath $exe -ArgumentList $args; return }

# 2. Start-menu entry (works right after install, before PATH refreshes)
$app = Get-StartApps -ErrorAction SilentlyContinue | Where-Object { $_.Name -like '*chiaki*' } | Select-Object -First 1
if ($app) { Start-Process "shell:AppsFolder\$($app.AppID)"; return }

Write-Host 'Could not find chiaki-ng. Open "chiaki-ng" from the Start menu (or run your portable copy).'
exit 1
