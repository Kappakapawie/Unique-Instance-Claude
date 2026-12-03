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
