# Downloads this repo and runs its install.ps1. The "Update Pi" shortcut in the
# Start menu runs this.
$ErrorActionPreference = "Stop"
trap {
  Write-Host $_ -ForegroundColor Red
  Read-Host "Press Enter to close"
  exit 1
}
$download = Join-Path $env:TEMP "pi-setup-update"
if (Test-Path $download) { Remove-Item $download -Recurse -Force }
New-Item -ItemType Directory $download | Out-Null
$zip = Join-Path $download "pi-setup-windows.zip"
Write-Host "Downloading pi-setup-windows"
Invoke-WebRequest https://github.com/o-x-e-y/pi-setup-windows/archive/refs/heads/main.zip -OutFile $zip -UseBasicParsing
Expand-Archive $zip $download
$autostart = Join-Path ([Environment]::GetFolderPath("Startup")) "llama-server for pi.lnk"
& (Join-Path $download "pi-setup-windows-main/install.ps1") -NoAutostart:(-not (Test-Path $autostart))
Remove-Item $download -Recurse -Force
