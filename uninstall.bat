@echo off
setlocal enabledelayedexpansion

REM ============================================================================
REM Windows Terminal Context Menu Uninstaller - Launcher
REM ============================================================================

title Windows Terminal Context Menu Uninstaller

color 0E
cls

echo.
echo ================================================================================
echo  Windows Terminal Context Menu Uninstaller
echo ================================================================================
echo.
echo  This will remove Windows Terminal context menu entries from Explorer.
echo.
echo  What will be removed:
echo    - "Open Terminal here" menu entries
echo    - "Open Terminal here in new tab" menu entries
echo.
echo  What will NOT be removed:
echo    - Windows Terminal application itself
echo    - Your Windows Terminal settings and profiles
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
echo  Uninstallation Options
echo ================================================================================
echo.
echo  [1] Interactive Uninstallation (Recommended)
echo      - Shows what will be removed
echo      - Asks for confirmation
echo      - Manages backup files
echo.
echo  [2] Silent Uninstallation
echo      - No prompts, automatic removal
echo      - Keeps backup files
echo.
echo  [3] Exit
echo.
echo ================================================================================
echo.

set /p choice="Enter your choice [1-3]: "

if "%choice%"=="1" (
    echo.
    echo [*] Starting Interactive Uninstallation...
    powershell.exe -ExecutionPolicy Bypass -File "%~dp0uninstall-wt-context.ps1"
) else if "%choice%"=="2" (
    echo.
    echo [*] Starting Silent Uninstallation...
    powershell.exe -ExecutionPolicy Bypass -File "%~dp0uninstall-wt-context.ps1" -Silent
) else if "%choice%"=="3" (
    echo.
    echo Uninstallation cancelled.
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
