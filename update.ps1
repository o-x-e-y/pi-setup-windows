# Pulls this repo and runs install.ps1 again. The "Update Pi" shortcut in the
# Start menu runs this.
$ErrorActionPreference = "Stop"
try {
  git -C $PSScriptRoot pull --ff-only
  if ($LASTEXITCODE) { throw "git pull failed" }
  $autostart = Join-Path ([Environment]::GetFolderPath("Startup")) "llama-server for pi.lnk"
  & (Join-Path $PSScriptRoot "install.ps1") -NoAutostart:(-not (Test-Path $autostart))
} catch {
  Write-Host $_ -ForegroundColor Red
}
Read-Host "Press Enter to close"
