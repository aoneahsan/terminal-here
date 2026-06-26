#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Remove Windows Terminal Explorer context menu integration
.DESCRIPTION
    Interactive uninstaller for Windows Terminal context menu entries.
    Safely removes registry entries added by install-wt-context.ps1
.PARAMETER Silent
    Run in silent mode without prompts
.PARAMETER KeepBackup
    Keep registry backups after uninstallation
.EXAMPLE
    .\uninstall-wt-context.ps1
    .\uninstall-wt-context.ps1 -Silent
.NOTES
    Author: Community Script
    Version: 2.0
    Requires: Administrator privileges
#>

param(
    [switch]$Silent = $false,
    [switch]$KeepBackup = $false
)

# ============================================================================
# UI FUNCTIONS
# ============================================================================

function Write-Header {
    param([string]$Text, [string]$Color = "Cyan")
    Write-Host ""
    Write-Host ("=" * 70) -ForegroundColor $Color
    Write-Host " $Text" -ForegroundColor $Color
    Write-Host ("=" * 70) -ForegroundColor $Color
    Write-Host ""
}

function Write-Success {
    param([string]$Message)
    Write-Host "[SUCCESS] $Message" -ForegroundColor Green
}

function Write-Info {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor Cyan
}

function Write-Warning {
    param([string]$Message)
    Write-Host "[WARNING] $Message" -ForegroundColor Yellow
}

function Write-Error {
    param([string]$Message)
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

function Write-Step {
    param([string]$Message)
    Write-Host ""
    Write-Host ">> $Message" -ForegroundColor Magenta
    Write-Host ("-" * 70) -ForegroundColor DarkGray
}

function Get-UserChoice {
    param(
        [string]$Prompt,
        [array]$ValidChoices,
        [string]$Default = ""
    )

    do {
        if ($Default) {
            $input = Read-Host "$Prompt (default: $Default)"
            if ([string]::IsNullOrWhiteSpace($input)) { return $Default }
        } else {
            $input = Read-Host $Prompt
        }
    } while ($ValidChoices -notcontains $input)

    return $input
}

# ============================================================================
# VALIDATION FUNCTIONS
# ============================================================================

function Test-Administrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]$identity
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-InstalledEntries {
    $entries = @(
        "Registry::HKEY_CLASSES_ROOT\Directory\Background\shell\WindowsTerminalNew",
        "Registry::HKEY_CLASSES_ROOT\Directory\Background\shell\WindowsTerminalTab",
        "Registry::HKEY_CLASSES_ROOT\Directory\shell\WindowsTerminalNew",
        "Registry::HKEY_CLASSES_ROOT\Directory\shell\WindowsTerminalTab"
    )

    $found = @()
    foreach ($entry in $entries) {
        if (Test-Path $entry) {
            $found += $entry
        }
    }

    return $found
}

# ============================================================================
# UNINSTALLATION FUNCTIONS
# ============================================================================

function Remove-ContextMenuEntry {
    param([string]$Path)

    try {
        if (Test-Path $Path) {
            Remove-Item -Path $Path -Recurse -Force -ErrorAction Stop
            return $true
        }
        return $false
    } catch {
        Write-Error "Failed to remove: $Path - $_"
        return $false
    }
}

function Start-Uninstallation {
    param([bool]$ShowProgress = $true)

    Write-Step "Scanning for installed entries"

    $installedEntries = Get-InstalledEntries

    if ($installedEntries.Count -eq 0) {
        Write-Info "No context menu entries found."
        Write-Info "Windows Terminal context menu is not installed or already removed."
        return $false
    }

    Write-Info "Found $($installedEntries.Count) context menu entries:"
    foreach ($entry in $installedEntries) {
        $name = Split-Path $entry -Leaf
        Write-Host "  - $name" -ForegroundColor Gray
    }

    Write-Host ""

    if (-not $Silent) {
        $confirm = Get-UserChoice -Prompt "Remove all entries? (y/n)" -ValidChoices @("y", "n", "Y", "N") -Default "y"
        if ($confirm -like "n") {
            Write-Info "Uninstallation cancelled."
            return $false
        }
    }

    Write-Step "Removing context menu entries"

    $removedCount = 0
    $failedCount = 0

    foreach ($entry in $installedEntries) {
        $name = Split-Path $entry -Leaf
        Write-Host "  Removing: $name" -ForegroundColor Gray -NoNewline

        if (Remove-ContextMenuEntry -Path $entry) {
            Write-Host " [OK]" -ForegroundColor Green
            $removedCount++
        } else {
            Write-Host " [FAILED]" -ForegroundColor Red
            $failedCount++
        }
    }

    Write-Host ""

    if ($removedCount -eq $installedEntries.Count) {
        Write-Success "All entries removed successfully! ($removedCount/$($installedEntries.Count))"
        return $true
    } elseif ($removedCount -gt 0) {
        Write-Warning "Partial removal: $removedCount/$($installedEntries.Count) entries removed"
        Write-Warning "$failedCount entries could not be removed"
        return $true
    } else {
        Write-Error "Failed to remove any entries"
        return $false
    }
}

function Find-Backups {
    $backupPattern = "$env:TEMP\wt-context-backup-*.reg"
    $backups = Get-ChildItem -Path $env:TEMP -Filter "wt-context-backup-*.reg" -ErrorAction SilentlyContinue
    return $backups
}

function Show-BackupManagement {
    Write-Step "Checking for backups"

    $backups = Find-Backups

    if ($backups.Count -eq 0) {
        Write-Info "No backup files found."
        return
    }

    Write-Info "Found $($backups.Count) backup file(s):"
    Write-Host ""

    for ($i = 0; $i -lt $backups.Count; $i++) {
        $backup = $backups[$i]
        $size = "{0:N2} KB" -f ($backup.Length / 1KB)
        $created = $backup.LastWriteTime.ToString("yyyy-MM-dd HH:mm:ss")
        Write-Host "  [$($i + 1)] $($backup.Name)" -ForegroundColor White
        Write-Host "      Created: $created | Size: $size" -ForegroundColor Gray
    }

    Write-Host ""

    if (-not $Silent -and -not $KeepBackup) {
        $deleteBackups = Get-UserChoice -Prompt "Delete backup files? (y/n)" -ValidChoices @("y", "n", "Y", "N") -Default "n"

        if ($deleteBackups -like "y") {
            Write-Info "Deleting backups..."
            foreach ($backup in $backups) {
                try {
                    Remove-Item $backup.FullName -Force
                    Write-Host "  Deleted: $($backup.Name)" -ForegroundColor Gray
                } catch {
                    Write-Warning "Could not delete: $($backup.Name)"
                }
            }
        } else {
            Write-Info "Backups preserved at: $env:TEMP"
        }
    } else {
        Write-Info "Backups preserved at: $env:TEMP"
    }
}

function Show-CompletionMessage {
    Write-Header "Uninstallation Complete!" "Green"

    Write-Host "Windows Terminal context menu entries have been removed." -ForegroundColor Green
    Write-Host ""
    Write-Host "The following has been done:" -ForegroundColor Cyan
    Write-Host "  - Removed all context menu registry entries" -ForegroundColor White
    Write-Host "  - Windows Terminal application remains installed" -ForegroundColor White
    Write-Host ""
    Write-Info "To reinstall, run: install-wt-context.ps1"
    Write-Host ""
    Write-Info "Note: Windows Terminal itself has NOT been uninstalled."
    Write-Info "To uninstall Windows Terminal, use:"
    Write-Host "  winget uninstall Microsoft.WindowsTerminal" -ForegroundColor Gray
    Write-Host ""
    Write-Host ("=" * 70) -ForegroundColor Green
    Write-Host ""
}

# ============================================================================
# INTERACTIVE MODE
# ============================================================================

function Start-InteractiveUninstallation {
    Write-Header "Windows Terminal Context Menu Uninstaller v2.0"

    Write-Host "This will remove Windows Terminal context menu entries from Explorer."
    Write-Host ""
    Write-Warning "Note: This will NOT uninstall Windows Terminal itself."
    Write-Host ""

    # Scan for entries
    $installedEntries = Get-InstalledEntries

    if ($installedEntries.Count -eq 0) {
        Write-Info "No context menu entries found to remove."
        Write-Info "Windows Terminal context menu is not installed."
        Write-Host ""
        pause
        return
    }

    # Show what will be removed
    Write-Info "The following entries will be removed:"
    foreach ($entry in $installedEntries) {
        $name = Split-Path $entry -Leaf
        Write-Host "  - $name" -ForegroundColor Yellow
    }
    Write-Host ""

    # Confirm
    $proceed = Get-UserChoice -Prompt "Proceed with uninstallation? (y/n)" -ValidChoices @("y", "n", "Y", "N") -Default "y"

    if ($proceed -like "n") {
        Write-Info "Uninstallation cancelled."
        Write-Host ""
        pause
        return
    }

    # Perform uninstallation
    $success = Start-Uninstallation -ShowProgress $true

    # Manage backups
    if ($success) {
        Write-Host ""
        Show-BackupManagement
        Write-Host ""
        Show-CompletionMessage
    }
}

# ============================================================================
# MAIN EXECUTION
# ============================================================================

# Pre-flight checks
if (-not (Test-Administrator)) {
    Write-Error "This script must be run as Administrator!"
    Write-Info "Right-click the script and select 'Run as Administrator'"
    pause
    exit 1
}

# Run uninstallation
try {
    if ($Silent) {
        # Silent mode
        Write-Header "Windows Terminal Context Menu Uninstaller (Silent Mode)"

        $success = Start-Uninstallation -ShowProgress $false

        if ($success) {
            Write-Success "Uninstallation completed successfully!"
            exit 0
        } else {
            Write-Info "No entries to remove or uninstallation cancelled."
            exit 0
        }
    } else {
        # Interactive mode
        Start-InteractiveUninstallation
    }
} catch {
    Write-Error "An unexpected error occurred: $_"
    Write-Host $_.ScriptStackTrace -ForegroundColor DarkGray
    pause
    exit 1
}

# Done
pause
