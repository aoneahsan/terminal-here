@echo off
echo ============================================
echo Windows Terminal Context Menu Installer
echo ============================================
echo.
echo This will add Windows Terminal to your
echo right-click context menu.
echo.
echo Press any key to continue...
pause >nul

powershell.exe -ExecutionPolicy Bypass -File "%~dp0install-wt-context.ps1"

echo.
echo ============================================
echo Installation Complete!
echo ============================================
echo.
echo Right-click in any folder to see:
echo  - Open new Terminal Here
echo  - Open Terminal Here In Tab
echo.
pause
