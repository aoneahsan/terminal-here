@echo off
setlocal enabledelayedexpansion

REM ============================================================================
REM Windows Terminal Context Menu Installer - Launcher
REM ============================================================================

title Windows Terminal Context Menu Installer

color 0B
cls

echo.
echo ================================================================================
echo  Windows Terminal Context Menu Installer
echo ================================================================================
echo.
echo  This installer will add Windows Terminal to your Explorer context menu:
echo.
echo    [*] Open Terminal here (new window)
echo    [*] Open Terminal here in new tab
echo.
echo  The installer provides:
echo    - Interactive installation with options
echo    - Automatic Windows Terminal installation (if needed)
echo    - Safe registry backup before changes
echo    - Easy uninstallation
echo.
echo ================================================================================
echo.

REM Check for admin rights
echo [*] Checking administrator privileges...
net session >nul 2>&1
if %errorLevel% neq 0 (
    color 0C
    echo.
    echo [ERROR] Administrator privileges required!
    echo.
    echo Please right-click this file and select "Run as administrator"
    echo.
    pause
    exit /b 1
)

echo [OK] Running with administrator privileges
echo.

REM Check for PowerShell
echo [*] Checking PowerShell...
where powershell.exe >nul 2>&1
if %errorLevel% neq 0 (
    color 0C
    echo.
    echo [ERROR] PowerShell not found!
    echo.
    pause
    exit /b 1
)

echo [OK] PowerShell found
echo.

REM Show options
echo ================================================================================
echo  Installation Options
echo ================================================================================
echo.
echo  [1] Express Installation (Recommended)
echo      - Quick setup with default options
echo      - Adds all context menu entries
echo.
echo  [2] Interactive Installation
echo      - Choose custom options
echo      - Select which entries to add
echo.
echo  [3] Silent Installation
echo      - No prompts, automatic installation
echo.
echo  [4] Exit
echo.
echo ================================================================================
echo.

set /p choice="Enter your choice [1-4]: "

if "%choice%"=="1" (
    echo.
    echo [*] Starting Express Installation...
    powershell.exe -ExecutionPolicy Bypass -File "%~dp0install-wt-context.ps1"
) else if "%choice%"=="2" (
    echo.
    echo [*] Starting Interactive Installation...
    powershell.exe -ExecutionPolicy Bypass -File "%~dp0install-wt-context.ps1"
) else if "%choice%"=="3" (
    echo.
    echo [*] Starting Silent Installation...
    powershell.exe -ExecutionPolicy Bypass -File "%~dp0install-wt-context.ps1" -Silent
) else if "%choice%"=="4" (
    echo.
    echo Installation cancelled.
    timeout /t 2 >nul
    exit /b 0
) else (
    echo.
    echo [ERROR] Invalid choice!
    pause
    exit /b 1
)

echo.
pause
