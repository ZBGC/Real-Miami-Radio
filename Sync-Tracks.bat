@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Sync-Tracks.ps1" %*
pause
