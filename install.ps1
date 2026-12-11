param(
  # Don't start the model server minimized whenever you log in.
  [switch]$NoAutostart
)
$ErrorActionPreference = "Stop"

function Update-Path {
  $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User")
}

# The installers run in their own PowerShell, as their docs do, so an `exit`
# in them doesn't end this script.
function Install-Tool($Name, $Url) {
  if (Get-Command $Name -ErrorAction SilentlyContinue) {
    Write-Host "$Name is already installed"
    return
  }
  Write-Host "Installing $Name"
  powershell -NoProfile -ExecutionPolicy Bypass -Command "irm $Url | iex"
  if ($LASTEXITCODE) { throw "The $Name installer failed with exit code $LASTEXITCODE" }
  Update-Path
}

Install-Tool pi https://pi.dev/install.ps1
Install-Tool llama https://llama.app/install.ps1

$agentDir = if ($env:PI_CODING_AGENT_DIR) { $env:PI_CODING_AGENT_DIR } else { Join-Path $HOME ".pi/agent" }
$agentDir = [IO.Path]::GetFullPath($agentDir)
$source = Join-Path $PSScriptRoot "agent"

# ReadAllText instead of Get-Content: Windows PowerShell reads UTF-8 without a
# BOM as the ANSI code page.
foreach ($file in Get-ChildItem $source -Recurse -File) {
  $relative = $file.FullName.Substring($source.Length + 1)
  $target = Join-Path $agentDir $relative
  $content = [IO.File]::ReadAllText($file.FullName).Replace("__AGENT_DIR__", $agentDir.Replace("\", "/"))
  New-Item -ItemType Directory -Force (Split-Path $target) | Out-Null
  if ((Test-Path $target) -and [IO.File]::ReadAllText($target) -ne $content) {
    Copy-Item $target "$target.bak" -Force
    Write-Host "Backed up $target to $target.bak"
  }
  [IO.File]::WriteAllText($target, $content)
}
Write-Host "Wrote pi's config to $agentDir"

# Pi Web, a chat window for pi. Pinned like the packages in agent/settings.json.
$piWebVersion = "0.22.1"
$piWebDir = Join-Path (npm root -g) "@agegr/pi-web"
$installed = if (Test-Path "$piWebDir/package.json") { ([IO.File]::ReadAllText("$piWebDir/package.json") | ConvertFrom-Json).version }
if ($installed -eq $piWebVersion) {
  Write-Host "Pi Web $piWebVersion is already installed"
} else {
  # npm can't replace the files of a server that's running.
  if ($installed) { node "$piWebDir/bin/pi-web.js" stop }
  Write-Host "Installing Pi Web $piWebVersion"
  npm install -g "@agegr/pi-web@$piWebVersion"
  if ($LASTEXITCODE) { throw "npm couldn't install Pi Web" }
}

# An .ico file can hold a PNG as it is: a header, one entry, then the PNG.
$png = [IO.File]::ReadAllBytes("$piWebDir/public/icons/icon-192.png")
$icon = Join-Path $env:LOCALAPPDATA "pi-web.ico"
$writer = New-Object IO.BinaryWriter([IO.File]::Create($icon))
foreach ($value in 0, 1, 1) { $writer.Write([uint16]$value) }
$writer.Write([byte[]](192, 192, 0, 0))
foreach ($value in 1, 32) { $writer.Write([uint16]$value) }
foreach ($value in $png.Length, 22) { $writer.Write([uint32]$value) }
$writer.Write($png)
$writer.Dispose()

$shell = New-Object -ComObject WScript.Shell
$programs = [Environment]::GetFolderPath("Programs")
$shortcut = $shell.CreateShortcut((Join-Path $programs "Pi.lnk"))
# --headless gives the script and the Pi Web server it starts no window.
$shortcut.TargetPath = Join-Path $env:SystemRoot "System32\conhost.exe"
$shortcut.Arguments = "--headless powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$(Join-Path $PSScriptRoot "open-pi.ps1")`""
$shortcut.IconLocation = $icon
$shortcut.Save()
$shortcut = $shell.CreateShortcut((Join-Path $programs "Update Pi.lnk"))
$shortcut.TargetPath = "powershell.exe"
$shortcut.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$(Join-Path $PSScriptRoot "update.ps1")`""
$shortcut.Save()
Write-Host "Added Pi and Update Pi to the Start menu"

$serverArgs = "-NoProfile -ExecutionPolicy Bypass -File `"$(Join-Path $PSScriptRoot "start-llama.ps1")`""

if (-not $NoAutostart) {
  $startup = [Environment]::GetFolderPath("Startup")
  $shortcut = $shell.CreateShortcut((Join-Path $startup "llama-server for pi.lnk"))
  $shortcut.TargetPath = "powershell.exe"
  $shortcut.Arguments = $serverArgs
  $shortcut.WindowStyle = 7
  $shortcut.Save()
  Write-Host "llama-server now starts minimized when you log in"
}

$client = New-Object Net.Sockets.TcpClient
try {
  $client.Connect("127.0.0.1", 9318)
  Write-Host "llama-server is already running"
} catch {
  Start-Process powershell.exe -ArgumentList $serverArgs
  Write-Host "Started llama-server in a new window"
} finally {
  $client.Dispose()
}
