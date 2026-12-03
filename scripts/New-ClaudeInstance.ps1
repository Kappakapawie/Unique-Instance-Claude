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

  -Email gives the account its own profile/data folder and a short name: the
  first two letters of the email, e.g. "Claude KA" for kappa@example.com.
  If another account already has those letters, it takes 3, then 4 letters.
  The shortcut gets that name and an icon showing the letters, so each
  account is easy to tell apart on the taskbar. -Short sets other letters
  (e.g. -Short KAP); -Name sets the whole shortcut name.
  Without -Email or -Name, the script asks for the email.

.EXAMPLE
  .\New-ClaudeInstance.ps1 -Email you@example.com
  .\New-ClaudeInstance.ps1 -Email work@example.com -Short WRK
  .\New-ClaudeInstance.ps1 -Mode Web -Email work@example.com
  .\New-ClaudeInstance.ps1 -Mode Remove -Email you@example.com
#>
param(
  [ValidateSet('Desktop', 'Web', 'Remove')]
  [string]$Mode = 'Desktop',
  [string]$Email,
  [string]$Short,
  [string]$Name
)

if (-not $Name -and -not $Email) {
  $Email = (Read-Host 'Email of the Claude account').Trim()
  if (-not $Email) { throw 'An email (or -Name) is needed to name the shortcut.' }
}
$ErrorActionPreference = 'Stop'
$startMenu = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'
$desktop   = [Environment]::GetFolderPath('Desktop')

# The account's shortcut "Claude XX", if one exists: $null if free, $true if it
# belongs to the account with this slug, $false if another account has it.
function Test-ShortcutOwner($ShortcutName, $Slug) {
  $p = Join-Path $startMenu "$ShortcutName.lnk"
  if (-not (Test-Path $p)) { return $null }
  $lnkArgs = (New-Object -ComObject WScript.Shell).CreateShortcut($p).Arguments
  return ($lnkArgs -like "*\$Slug`"*") -or ($lnkArgs -like "*`"$Slug`"*")
}

$autoShort = -not $Short
if ($autoShort) {
  $source = if ($Email) { $Email.Split('@')[0] } else { $Name -replace '^Claude\b', '' }
  $letters = $source -replace '[^A-Za-z0-9]', ''
  $Short = $letters.Substring(0, [Math]::Min(2, $letters.Length))
}
$Short = $Short.ToUpper()

# The data folder/profile follows the email, so renaming the shortcut keeps it.
if ($Email) { $idName = "Claude - $Email" }

# Two accounts with the same first letters: use 3, then 4 letters, so each
# keeps its own shortcut (decision 0005).
if ($autoShort -and $Email -and -not $Name) {
  $slugFor = ($idName -replace '[^A-Za-z0-9]+', '-').Trim('-')
  $maxLen = [Math]::Min(4, $letters.Length)
  for ($len = $Short.Length; $len -le $maxLen; $len++) {
    $try = $letters.Substring(0, $len).ToUpper()
    if ((Test-ShortcutOwner "Claude $try" $slugFor) -ne $false) { $Short = $try; break }
    if ($len -eq $maxLen) {
      throw "Another account already uses 'Claude $try'. Pick other letters with -Short."
    }
  }
}
if (-not $Name) { $Name = "Claude $Short" }
if (-not $Email) { $idName = $Name }
$slug      = ($idName -replace '[^A-Za-z0-9]+', '-').Trim('-')
$iconDir   = Join-Path $env:LOCALAPPDATA 'ClaudeInstances'
$iconPath  = Join-Path $iconDir "$slug.ico"

# Writes an .ico of a coloured rounded square with the short name on it.
# PNG-compressed icon entries (Windows Vista and later) keep it simple.
function New-BadgeIcon($Text, $Seed, $Path) {
  Add-Type -AssemblyName System.Drawing
  $palette = @('#D97757', '#2F6FDE', '#2E9E5B', '#8E44AD', '#C0392B', '#16A085', '#B7950B', '#34495E')
  $hash = 0; foreach ($c in $Seed.ToCharArray()) { $hash = ($hash * 31 + [int]$c) % 100003 }
  $color = [System.Drawing.ColorTranslator]::FromHtml($palette[$hash % $palette.Count])
  $pngs = foreach ($size in 16, 32, 48, 256) {
    $bmp = New-Object System.Drawing.Bitmap $size, $size
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
    $r = [Math]::Max(2, $size / 5); $d = 2 * $r; $e = $size - 1
    $box = New-Object System.Drawing.Drawing2D.GraphicsPath
    $box.AddArc(0, 0, $d, $d, 180, 90); $box.AddArc($e - $d, 0, $d, $d, 270, 90)
    $box.AddArc($e - $d, $e - $d, $d, $d, 0, 90); $box.AddArc(0, $e - $d, $d, $d, 90, 90)
    $box.CloseFigure()
    $g.FillPath((New-Object System.Drawing.SolidBrush $color), $box)
    $em = $size * $(if ($Text.Length -le 2) { 0.48 } else { 0.36 })
    $font = New-Object System.Drawing.Font 'Segoe UI', $em, ([System.Drawing.FontStyle]::Bold), ([System.Drawing.GraphicsUnit]::Pixel)
    $fmt = New-Object System.Drawing.StringFormat
    $fmt.Alignment = 'Center'; $fmt.LineAlignment = 'Center'
    $g.DrawString($Text, $font, [System.Drawing.Brushes]::White, (New-Object System.Drawing.RectangleF 0, 0, $size, $size), $fmt)
    $g.Dispose()
    $ms = New-Object System.IO.MemoryStream
    if ($size -ge 256) {
      $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
    } else {
      # Classic 32-bit DIB entry: header, bottom-up BGRA rows, empty AND mask.
      $w = New-Object System.IO.BinaryWriter $ms
      $w.Write([uint32]40); $w.Write([int32]$size); $w.Write([int32]($size * 2))
      $w.Write([uint16]1); $w.Write([uint16]32); $w.Write([uint32]0)
      $w.Write([uint32]0); $w.Write([int32]0); $w.Write([int32]0); $w.Write([uint32]0); $w.Write([uint32]0)
      for ($y = $size - 1; $y -ge 0; $y--) {
        for ($x = 0; $x -lt $size; $x++) {
          $px = $bmp.GetPixel($x, $y)
          $w.Write([byte]$px.B); $w.Write([byte]$px.G); $w.Write([byte]$px.R); $w.Write([byte]$px.A)
        }
      }
      $w.Write((New-Object byte[] ([Math]::Ceiling($size / 32) * 4 * $size)))
      $w.Flush()
    }
    $bmp.Dispose()
    , @($size, $ms.ToArray())
  }
  New-Item -ItemType Directory -Force -Path (Split-Path $Path) | Out-Null
  $out = New-Object System.IO.BinaryWriter ([System.IO.File]::Create($Path))
  $out.Write([uint16]0); $out.Write([uint16]1); $out.Write([uint16]$pngs.Count)
  $offset = 6 + 16 * $pngs.Count
  foreach ($p in $pngs) {
    $s = if ($p[0] -ge 256) { 0 } else { $p[0] }
    $out.Write([byte]$s); $out.Write([byte]$s); $out.Write([byte]0); $out.Write([byte]0)
    $out.Write([uint16]1); $out.Write([uint16]32)
    $out.Write([uint32]$p[1].Length); $out.Write([uint32]$offset)
    $offset += $p[1].Length
  }
  foreach ($p in $pngs) { $out.Write($p[1]) }
  $out.Close()
}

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
    New-BadgeIcon $Short $slug $iconPath
    Add-Shortcuts $edge $launchArgs "$iconPath,0"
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
    New-BadgeIcon $Short $slug $iconPath
    Add-Shortcuts $exe $launchArgs "$iconPath,0"
    Start-Process $exe $launchArgs
    Write-Host ''
    Write-Host "Data folder: $data"
    Write-Host 'In the window that opened, sign in with this account.'
    Write-Host "To see '$Short' on the taskbar, start this account from the '$Name'"
    Write-Host "shortcut, then right-click its taskbar icon > Pin to taskbar."
    Write-Host 'If no second window opened (the first one just came to the front),'
    Write-Host 'this Claude version does not allow two copies; -Mode Web is a fallback'
    Write-Host 'without local folder access.'
  }

  'Remove' {
    foreach ($dir in @($startMenu, $desktop)) {
      $p = Join-Path $dir "$Name.lnk"
      if (Test-Path $p) { Remove-Item $p; Write-Host "Removed: $p" }
    }
    if (Test-Path $iconPath) { Remove-Item $iconPath; Write-Host "Removed: $iconPath" }
  }
}
