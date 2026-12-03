# Design

`scripts/New-ClaudeInstance.ps1` makes one shortcut per account (desktop and
Start menu), named `Claude XX` with `XX` the first two letters of the email
(`-Short` overrides). Its icon is a coloured square with those letters,
written to `%LOCALAPPDATA%\ClaudeInstances\<slug>.ico`; the colour comes from
a hash of the account. Data folders and profiles stay keyed by email, so
renaming the shortcut keeps the sign-in.

- **Desktop** (default): starts the Claude desktop app with
  `--user-data-dir=%APPDATA%\Claude-<slug>`. Electron allows one copy per data
  folder, so each account gets its own copy, sign-in and settings. Classic
  install: `%LOCALAPPDATA%\AnthropicClaude\claude.exe`. Store install: the
  `claude-desktop.exe` app execution alias (decision 0003).
- **Web** (fallback): a separate Edge profile with claude.ai as an app window;
  no local folders.
- **Remove**: deletes the shortcuts; keeps data folders.
