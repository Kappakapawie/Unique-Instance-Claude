# Session log

Newest at the top.

## 2026-12-03 (cloud session, later)

**Done**
- Short names grow to 3, then 4 letters when another account already has the
  same `Claude XX` shortcut (decision 0005). Written in the cloud, **not run on
  Windows yet**.

**Next**
1. Pull this branch, then run the test from the local session's "Next" step 1
   with two accounts. To check the new rule, also try two emails that start
   with the same two letters.

**Blockers**: none.

**Spec status**: no specs.

## 2026-12-03 (local session on the PC)

**Done**
- Grill settled: G1 metric (two desktop-app windows, two accounts, local
  folders, own taskbar icons); M1 = second account in the desktop app, active.
- Found the Store app's `claude-desktop.exe` alias; `--user-data-dir` runs a
  second copy. Tested by hand (`%APPDATA%\Claude-test`): sign-in, local
  folders and separate taskbar icon all work (decision 0003).
- Desktop mode is now the default and supports the Store app; the error
  message no longer points to Web mode.
- Short names: shortcut `Claude XX` (first two letters of the email, `-Short`
  overrides) with a generated letter icon (decision 0004).

**Next**
1. Run `scripts\New-ClaudeInstance.cmd` once per account; check each shortcut
   opens its own window and the pinned taskbar icon shows its letters. If so,
   mark M1 done.
2. The hand test's data folder `%APPDATA%\Claude-test` is not used by the
   script's shortcuts; delete it once the new shortcuts are signed in.

**Blockers**: none.

**Spec status**: no specs (small changes, done directly).

## 2026-12-03 (cloud session)

**Done**
- Bootstrap: agent skills in `.claude/skills/`, `docs/agents/` config, doc stubs.
- Tested on the user's PC:
  - Web mode works, but it is just claude.ai in Edge: **no access to local
    folders**, so it does not meet the user's need (a second account that can
    work in folders on the PC).
  - Desktop mode stops with "Claude is installed as a Store/MSIX app"; the
    user's Claude desktop app is the Store version (18.19841.1, Dec 1 2026,
    the newest). The script's message wrongly suggests `-Mode Web`.
- Remote Control: the PC lists its folders, but they are not offered to cloud
  sessions, even on the newest app version. Work continues in a local session.

**Next** (in a local Claude Code session on the PC)
0. User requirement: the second account must run in the **Claude desktop app**,
   not the web version (Web mode is a fallback only). The installed app is the
   Store/MSIX version, so step 2 decides whether that is possible.
1. Finish the grill: settle G1's metric and M1. Proposed: M1 = "a second
   account can work in local folders"; Web mode stays but stops being the default.
2. Look up the Store package facts (`Get-AppxPackage *Claude*`, its manifest's
   Applications, app execution aliases in `%LOCALAPPDATA%\Microsoft\WindowsApps`,
   `where.exe claude`) to see if the Store app can start a second copy with
   its own data folder.
3. Add a terminal mode: a shortcut that opens Claude Code with its own
   `CLAUDE_CONFIG_DIR` per account, in a chosen folder. Proposed fallback that
   should work regardless of the app.
4. Fix the Desktop-mode error message so it no longer points to Web mode.

**Blockers**: none for a local session.

**Spec status**: no specs yet.
