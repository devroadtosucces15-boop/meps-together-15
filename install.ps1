# Windows entry point. Runs windows\install.ps1 and passes options through
# (for example: .\install.ps1 -DryRun).
$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSEdition -eq 'Core' -and -not $IsWindows) {
    Write-Host 'This installer is for Windows. On Linux, run ./install.sh'
    exit 1
}
& (Join-Path $PSScriptRoot 'windows\install.ps1') @args
