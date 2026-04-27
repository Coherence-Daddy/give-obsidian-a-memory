@echo off
REM Claude x Ollama Brain - one-click installer (Windows launcher)
REM Double-click this file. It hands off to PowerShell.

cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1"
pause
