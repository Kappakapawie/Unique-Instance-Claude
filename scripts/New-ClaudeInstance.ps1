<#
.SYNOPSIS
  Creates a second Claude for another account, with its own taskbar icon.

.DESCRIPTION
  Mode "Web" (reliable): a separate Edge profile that opens claude.ai as an
  app window. Sign in there with your second account, then use Edge's
  "Install this site as an app" so it gets its own taskbar icon.

  Mode "Desktop" (experimental): starts a second Claude desktop app with its
  own data folder, so it can sign in to another account. Only works for the
  classic install in %LOCALAPPDATA%\AnthropicClaude; the Store/MSIX version
  can't take a separate data folder. Windows may still group both windows
  under one taskbar icon.

  Mode "Remove": deletes the shortcuts this script made (keeps profiles/data).

  -Email names the shortcut and window after the account, e.g.
  "Claude - you@example.com", and gives that account its own profile.
  Without -Email or -Name, the script asks for the email.

.EXAMPLE
  .\New-ClaudeInstance.ps1 -Email you@example.com
  .\New-ClaudeInstance.ps1 -Mode Desktop -Email work@example.com
  .\New-ClaudeInstance.ps1 -Mode Remove -Email you@example.com
#>
param(
  [ValidateSet('Web', 'Desktop', 'Remove')]
  [string]$Mode = 'Web',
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
    $exe = Join-Path $env:LOCALAPPDATA 'AnthropicClaude\claude.exe'
    if (-not (Test-Path $exe)) {
      if (Get-AppxPackage -Name '*Claude*' -ErrorAction SilentlyContinue) {
        throw 'Claude is installed as a Store/MSIX app, which cannot use a second data folder. Use -Mode Web.'
      }
      throw "Claude desktop not found at $exe. Use -Mode Web."
    }
    $data = Join-Path $env:APPDATA "Claude-$slug"
    New-Item -ItemType Directory -Force -Path $data | Out-Null
    $launchArgs = "--user-data-dir=`"$data`""
    Add-Shortcuts $exe $launchArgs "$exe,0"
    Start-Process $exe $launchArgs
    Write-Host ''
    Write-Host "Data folder: $data"
    Write-Host 'If no second window opened (the first one just came to the front),'
    Write-Host 'this Claude version does not allow two copies. Use -Mode Web.'
  }

  'Remove' {
    foreach ($dir in @($startMenu, $desktop)) {
      $p = Join-Path $dir "$Name.lnk"
      if (Test-Path $p) { Remove-Item $p; Write-Host "Removed: $p" }
    }
  }
}
