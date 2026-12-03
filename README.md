# Unique Instance Claude

Run Claude with two accounts at the same time on Windows, each as its own
program on the taskbar.

## Use

Double-click `scripts\New-ClaudeInstance.cmd`, type the account's email, and
a shortcut named `Claude XX` appears on the desktop and in the Start menu,
where `XX` is the first two letters of the email (3 or 4 if another account
already has those two). Its icon shows those letters
in a colour of its own. Start the account from that shortcut and pin it to the
taskbar, so you can see which Claude you are in. Run it once per account.

Or in PowerShell, in this folder:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\New-ClaudeInstance.ps1 -Email you@example.com
```

| Mode | What it does | Status |
|------|--------------|--------|
| `Desktop` (default) | Second Claude desktop app with its own data folder (`--user-data-dir`), so it has its own sign-in and local folders. Works with the classic and the Store install. | Works (Store app 18.19841.1) |
| `Web` | Separate Edge profile with claude.ai as an app window. No local folders. | Fallback |
| `Remove` | Deletes the shortcuts the script made. | - |

`-Email` gives the account its own data folder and its short name;
`-Short KAP` sets other letters, `-Name "Claude Work"` the whole shortcut name.
The app's own window title stays "Claude"; the short name is on the shortcut
and taskbar icon.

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
