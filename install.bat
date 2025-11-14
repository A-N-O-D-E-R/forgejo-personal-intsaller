@echo off
REM Universal wrapper script for dependency checker (Windows)
REM Runs the PowerShell dependency checker

setlocal

REM Get the directory where this script is located
set "SCRIPT_DIR=%~dp0"

REM Check if PowerShell is available and run the PowerShell script
where powershell.exe >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    powershell.exe -ExecutionPolicy Bypass -File "%SCRIPT_DIR%check-deps.ps1" %*
    exit /b %ERRORLEVEL%
) else (
    echo Error: PowerShell is not available.
    echo Please run check-deps.ps1 directly or install PowerShell.
    exit /b 1
)
