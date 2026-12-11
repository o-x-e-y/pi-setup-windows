# Opens Pi Web in a window of its own, first starting it and the model server
# if they aren't running. The "Pi" shortcut in the Start menu runs this with no
# console, so errors show in a message box.
$ErrorActionPreference = "Stop"
trap {
  Add-Type -AssemblyName PresentationFramework
  [Windows.MessageBox]::Show("$_", "Pi") | Out-Null
  exit 1
}

function Test-Port($Port) {
  $client = New-Object Net.Sockets.TcpClient
  try {
    $client.Connect("127.0.0.1", $Port)
    $true
  } catch {
    $false
  } finally {
    $client.Dispose()
  }
}

if (-not (Test-Port 9318)) {
  Start-Process powershell.exe -WindowStyle Minimized -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$(Join-Path $PSScriptRoot "start-llama.ps1")`""
}

if (-not (Test-Port 30141)) {
  $piWeb = Join-Path (npm root -g) "@agegr/pi-web/bin/pi-web.js"
  $log = Join-Path $env:LOCALAPPDATA "pi-web.log"
  $env:PI_WEB_SKIP_VERSION_CHECK = "1"
  # -NoNewWindow keeps it on this script's hidden console, which stays open
  # after the script ends.
  Start-Process node -ArgumentList "`"$piWeb`" --no-open" -WorkingDirectory $HOME -NoNewWindow -RedirectStandardOutput $log -RedirectStandardError "$log.err"
  for ($i = 0; $i -lt 60 -and -not (Test-Port 30141); $i++) {
    Start-Sleep -Milliseconds 500
  }
  if (-not (Test-Port 30141)) {
    throw "Pi Web didn't start. Its output is in $log and $log.err."
  }
}

Start-Process msedge "--app=http://127.0.0.1:30141"
