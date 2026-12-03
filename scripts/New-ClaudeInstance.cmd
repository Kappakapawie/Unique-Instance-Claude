@echo off
rem Double-click: asks for the account email and makes a "Claude - <email>" shortcut.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0New-ClaudeInstance.ps1" %*
pause
