@echo off
if not exist "%~dp0protect.ps1" (echo yro7e - DS: copy the whole folder first, then open this file again. & pause & exit /b 1)
start "" /min "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0protect.ps1"
