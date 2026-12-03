# Unique Instance Claude

Run Claude with two accounts at the same time on Windows, each as its own
program on the taskbar.

## Use

Double-click `scripts\New-ClaudeInstance.cmd`, type the account's email, and
a shortcut named `Claude - <email>` appears on the desktop and in the Start
menu. Run it once per account.

Or in PowerShell, in this folder:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\New-ClaudeInstance.ps1 -Email you@example.com
```

| Mode | What it does | Status |
|------|--------------|--------|
| `Desktop` (default) | Second Claude desktop app with its own data folder (`--user-data-dir`), so it has its own sign-in and local folders. Works with the classic and the Store install. | Works (Store app 18.19841.1) |
| `Web` | Separate Edge profile with claude.ai as an app window. No local folders. | Fallback |
| `Remove` | Deletes the shortcuts the script made. | - |

`-Email` names the shortcut and profile after the account; `-Name "Claude Work"`
sets any other name instead.

## Known limits

- The Claude desktop app allows one copy per data folder; each account's
  shortcut uses its own folder, `%APPDATA%\Claude-<name>`. A future app
  version could change this.
- The Store app is started through its `claude-desktop.exe` alias in
  `%LOCALAPPDATA%\Microsoft\WindowsApps`.

## Status

Desktop mode tested on Windows 10 with the Store app 18.19841.1: two accounts
signed in at once, each with local folders and its own taskbar icon. See
`docs/` for goals, milestones and decisions.
