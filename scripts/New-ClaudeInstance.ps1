<#
.SYNOPSIS
  Creates a second Claude for another account, with its own taskbar icon.

.DESCRIPTION
  Mode "Desktop" (default): starts a second Claude desktop app with its own
  data folder, so it can sign in to another account and work in local
  folders. Works with the classic install (%LOCALAPPDATA%\AnthropicClaude)
  and the Store/MSIX app (through its claude-desktop.exe alias).

  Mode "Web" (fallback): a separate Edge profile that opens claude.ai as an
  app window. No access to local folders. Sign in there with your second
  account, then use Edge's "Install this site as an app" so it gets its own
  taskbar icon.

  Mode "Remove": deletes the shortcuts this script made (keeps profiles/data).

  -Email names the shortcut and window after the account, e.g.
  "Claude - you@example.com", and gives that account its own profile.
  Without -Email or -Name, the script asks for the email.

.EXAMPLE
  .\New-ClaudeInstance.ps1 -Email you@example.com
  .\New-ClaudeInstance.ps1 -Mode Web -Email work@example.com
  .\New-ClaudeInstance.ps1 -Mode Remove -Email you@example.com
#>
param(
  [ValidateSet('Desktop', 'Web', 'Remove')]
  [string]$Mode = 'Desktop',
  [string]$Email,
  [string]$Name
)

if (-not $Name) {
  if (-not $Email) { $Email = (Read-Host 'Email of the Claude account').Trim() }
  if (-not $Email) { throw 'An email (or -Name) is needed to name the shortcut.' }
  $Name = "Claude - $Email"
}

$ErrorActionPreference = 'Stop'
$startMenu = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'
$desktop   = [Environment]::GetFolderPath('Desktop')
$slug      = ($Name -replace '[^A-Za-z0-9]+', '-').Trim('-')

function New-Shortcut($Path, $Target, $Arguments, $Icon) {
  $shell = New-Object -ComObject WScript.Shell
  $lnk = $shell.CreateShortcut($Path)
  $lnk.TargetPath = $Target
  $lnk.Arguments = $Arguments
  if ($Icon) { $lnk.IconLocation = $Icon }
  $lnk.Save()
  Write-Host "Shortcut: $Path"
}

function Add-Shortcuts($Target, $Arguments, $Icon) {
  foreach ($dir in @($startMenu, $desktop)) {
    New-Shortcut (Join-Path $dir "$Name.lnk") $Target $Arguments $Icon
  }
}

function Find-Edge {
  $paths = @(
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
  )
  $paths | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
}

# Classic install first; otherwise the Store app's execution alias, which runs
# the packaged Claude.exe and passes arguments through (decision 0003).
function Find-ClaudeDesktop {
  $classic = Join-Path $env:LOCALAPPDATA 'AnthropicClaude\claude.exe'
  if (Test-Path $classic) { return @{ Exe = $classic; Icon = "$classic,0" } }
  $alias = Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\claude-desktop.exe'
  $pkg = Get-AppxPackage -Name 'Claude' -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($pkg -and (Test-Path $alias)) {
    $icon = Join-Path $pkg.InstallLocation 'app\Claude.exe'
    return @{ Exe = $alias; Icon = "$icon,0" }
  }
}

switch ($Mode) {
  'Web' {
    $edge = Find-Edge
    if (-not $edge) { throw 'Microsoft Edge not found.' }
    $launchArgs = "--profile-directory=`"$slug`" --app=https://claude.ai"
    Add-Shortcuts $edge $launchArgs "$edge,0"
    Start-Process $edge $launchArgs
    Write-Host ''
    Write-Host 'Next, in the window that opened:'
    Write-Host '  1. Sign in with your second account.'
    Write-Host '  2. Menu (...) > Apps > Install this site as an app.'
    Write-Host '  3. Right-click the new taskbar icon > Pin to taskbar.'
  }

  'Desktop' {
    $found = Find-ClaudeDesktop
    if (-not $found) {
      throw 'Claude desktop app not found. Install it from claude.ai/download or the Microsoft Store, then run this again.'
    }
    $exe = $found.Exe
    $data = Join-Path $env:APPDATA "Claude-$slug"
    New-Item -ItemType Directory -Force -Path $data | Out-Null
    $launchArgs = "--user-data-dir=`"$data`""
    Add-Shortcuts $exe $launchArgs $found.Icon
    Start-Process $exe $launchArgs
    Write-Host ''
    Write-Host "Data folder: $data"
    Write-Host 'In the window that opened, sign in with this account.'
    Write-Host 'If no second window opened (the first one just came to the front),'
    Write-Host 'this Claude version does not allow two copies; -Mode Web is a fallback'
    Write-Host 'without local folder access.'
  }

  'Remove' {
    foreach ($dir in @($startMenu, $desktop)) {
      $p = Join-Path $dir "$Name.lnk"
      if (Test-Path $p) { Remove-Item $p; Write-Host "Removed: $p" }
    }
  }
}
