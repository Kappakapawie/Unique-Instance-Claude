# Unique Instance Claude

Run Claude with two accounts at the same time on Windows, each as its own
program on the taskbar.

## Use

In PowerShell, in this folder:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\New-ClaudeInstance.ps1 -Mode Web
```

| Mode | What it does | Status |
|------|--------------|--------|
| `Web` | Separate Edge profile with claude.ai as an app window. Install it as an app for its own taskbar icon. | Reliable |
| `Desktop` | Second Claude desktop app with its own data folder (`--user-data-dir`). | Experimental, untested |
| `Remove` | Deletes the shortcuts the script made. | - |

`-Name "Claude Work"` changes the shortcut name and profile.

## Known limits

- The Claude desktop app normally allows only one copy at a time; a second
  launch just focuses the first window. `Desktop` mode tries to get round this
  with a separate data folder and may not work on every version.
- The Store/MSIX version of Claude can't take a data folder; use `Web`.
- Windows groups taskbar icons by app identity, so two desktop-app copies may
  still share one icon. An installed web app always gets its own.

## Status

Written without access to a Windows PC; not yet tested. See `docs/` once the
first local session has set it up.
