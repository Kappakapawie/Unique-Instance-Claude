# Decisions

Append-only, newest at the bottom.

## 0001: Specs and tickets live in docs/specs/

Work is tracked as local markdown instead of GitHub issues, so the plan stays
in the repo next to the code. Format: `docs/agents/issue-tracker.md`.

## 0002: Decision log replaces ADRs

Decisions are short entries in this file instead of one file each in
`docs/adr/`, to keep them in one place and cheap to write.

## 0003: Desktop mode starts the Store app through its `claude-desktop.exe` alias

The Store/MSIX Claude app registers `claude-desktop.exe` in
`%LOCALAPPDATA%\Microsoft\WindowsApps`; started with `--user-data-dir`, it runs
a second, separate copy (tested 2026-12-03 on version 18.19841.1). Desktop mode
uses it and becomes the default, since only the desktop app has local folders.

## 0004: Accounts are told apart by a short name on the shortcut and icon

The desktop app's window title is always "Claude" and can't be set from
outside, so each account's shortcut is named `Claude XX` (first two letters of
the email) and gets a generated icon with those letters, visible on the taskbar.

## 0005: Same first letters: the short name grows to 3, then 4 letters

Two emails can start with the same two letters. The script checks the Start
menu for an existing `Claude XX` shortcut that points at another account's data
folder and then takes 3, then 4 letters, so the two-letter default stays short
in the common case (user request, 2026-12-03).
