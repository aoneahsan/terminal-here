# Test script without strict admin requirement
# This will attempt to add registry keys and report what happens

Write-Host "Testing Windows Terminal Context Menu Installation" -ForegroundColor Cyan
Write-Host "=" * 60 -ForegroundColor Cyan
Write-Host ""

# Check admin status
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
Write-Host "Running as Administrator: $isAdmin" -ForegroundColor $(if($isAdmin){"Green"}else{"Yellow"})

# Check Windows Terminal
Write-Host ""
Write-Host "Checking Windows Terminal..." -ForegroundColor Cyan
$wt = Get-Command wt.exe -ErrorAction SilentlyContinue
if ($wt) {
    Write-Host "[OK] Windows Terminal found at: $($wt.Source)" -ForegroundColor Green
} else {
    Write-Host "[ERROR] Windows Terminal not found" -ForegroundColor Red
}

# Check registry keys
Write-Host ""
Write-Host "Checking existing registry entries..." -ForegroundColor Cyan

$registryPaths = @(
    "Registry::HKEY_CLASSES_ROOT\Directory\Background\shell\WindowsTerminalNew",
    "Registry::HKEY_CLASSES_ROOT\Directory\Background\shell\WindowsTerminalTab",
    "Registry::HKEY_CLASSES_ROOT\Directory\shell\WindowsTerminalNew",
    "Registry::HKEY_CLASSES_ROOT\Directory\shell\WindowsTerminalTab"
)

$existingKeys = 0
foreach ($path in $registryPaths) {
    if (Test-Path $path) {
        Write-Host "[OK] Found: $path" -ForegroundColor Green
        $existingKeys++

        # Show the command
        $cmdPath = "$path\command"
        if (Test-Path $cmdPath) {
            $cmd = (Get-ItemProperty -Path $cmdPath).'(default)'
            Write-Host "  Command: $cmd" -ForegroundColor Gray
        }
    } else {
        Write-Host "[--] Not found: $path" -ForegroundColor Yellow
    }
}

Write-Host ""
if ($existingKeys -eq 4) {
    Write-Host "[OK] All context menu entries are installed!" -ForegroundColor Green
} elseif ($existingKeys -gt 0) {
    Write-Host "[!!] Partial installation detected ($existingKeys of 4 entries)" -ForegroundColor Yellow
} else {
    Write-Host "[INFO] No context menu entries found - not yet installed" -ForegroundColor Cyan
}

# If admin, offer to install
Write-Host ""
if (-not $isAdmin) {
    Write-Host "To install, please run install-wt-context.ps1 as Administrator" -ForegroundColor Yellow
    Write-Host "Right-click install.bat and select 'Run as administrator'" -ForegroundColor Yellow
} else {
    Write-Host "You have admin privileges. Ready to install!" -ForegroundColor Green
    $response = Read-Host "Would you like to install now? (y/n)"
    if ($response -eq 'y') {
        Write-Host ""
        Write-Host "Starting installation..." -ForegroundColor Cyan
        & "$PSScriptRoot\install-wt-context.ps1"
    }
}

Write-Host ""
