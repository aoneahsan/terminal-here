#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Install Windows Terminal and add Explorer context menu integration
.DESCRIPTION
    Interactive installer for Windows Terminal with customizable context menu options.
    Supports both automatic and manual installation modes.
.PARAMETER Silent
    Run in silent mode without prompts
.PARAMETER SkipTerminalInstall
    Skip Windows Terminal installation check
.EXAMPLE
    .\install-wt-context.ps1
    .\install-wt-context.ps1 -Silent
.NOTES
    Author: Community Script
    Version: 2.0
    Requires: Administrator privileges, Windows 10/11
#>

param(
    [switch]$Silent = $false,
    [switch]$SkipTerminalInstall = $false
)

# ============================================================================
# CONFIGURATION
# ============================================================================

$script:Config = @{
    Version = "2.0"
    BackupEnabled = $true
    ColorSupport = $true
}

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

function Show-Menu {
    param(
        [string]$Title,
        [array]$Options
    )

    Write-Host ""
    Write-Host $Title -ForegroundColor Cyan
    Write-Host ("-" * 70) -ForegroundColor DarkGray

    for ($i = 0; $i -lt $Options.Count; $i++) {
        Write-Host "  [$($i + 1)] $($Options[$i])" -ForegroundColor White
    }
    Write-Host ""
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

function Show-Progress {
    param([string]$Activity, [string]$Status, [int]$PercentComplete)
    Write-Progress -Activity $Activity -Status $Status -PercentComplete $PercentComplete
}

# ============================================================================
# VALIDATION FUNCTIONS
# ============================================================================

function Test-Administrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]$identity
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Test-WindowsTerminal {
    try {
        $wt = Get-Command wt.exe -ErrorAction SilentlyContinue
        return $null -ne $wt
    } catch {
        return $false
    }
}

function Test-Winget {
    try {
        $winget = Get-Command winget -ErrorAction SilentlyContinue
        return $null -ne $winget
    } catch {
        return $false
    }
}

function Get-WindowsTerminalPath {
    $wt = Get-Command wt.exe -ErrorAction SilentlyContinue
    if ($wt) { return $wt.Source }

    # Try common paths
    $paths = @(
        "$env:LOCALAPPDATA\Microsoft\WindowsApps\wt.exe",
        "$env:ProgramFiles\WindowsApps\Microsoft.WindowsTerminal_*\wt.exe"
    )

    foreach ($path in $paths) {
        $resolved = Resolve-Path $path -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($resolved) { return $resolved.Path }
    }

    return $null
}

# ============================================================================
# BACKUP FUNCTIONS
# ============================================================================

function New-RegistryBackup {
    if (-not $script:Config.BackupEnabled) { return $null }

    Write-Info "Creating registry backup..."
    $timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $backupPath = "$env:TEMP\wt-context-backup-$timestamp.reg"

    try {
        $keys = @(
            "HKEY_CLASSES_ROOT\Directory\Background\shell",
            "HKEY_CLASSES_ROOT\Directory\shell"
        )

        foreach ($key in $keys) {
            reg export $key "$backupPath" /y 2>&1 | Out-Null
        }

        if (Test-Path $backupPath) {
            Write-Success "Backup created: $backupPath"
            return $backupPath
        }
    } catch {
        Write-Warning "Could not create backup: $_"
    }

    return $null
}

# ============================================================================
# INSTALLATION FUNCTIONS
# ============================================================================

function Install-WindowsTerminal {
    Write-Step "Installing Windows Terminal"

    if (Test-WindowsTerminal) {
        Write-Success "Windows Terminal is already installed"
        return $true
    }

    Write-Info "Windows Terminal not found. Attempting installation..."

    if (-not (Test-Winget)) {
        Write-Error "winget (Windows Package Manager) not found!"
        Write-Info "Please install Windows Terminal manually from:"
        Write-Info "https://aka.ms/terminal"
        Write-Info "or Microsoft Store"
        return $false
    }

    try {
        Write-Info "Installing via winget..."
        Show-Progress -Activity "Installing Windows Terminal" -Status "Downloading..." -PercentComplete 30

        $result = winget install Microsoft.WindowsTerminal --silent --accept-package-agreements --accept-source-agreements 2>&1

        Show-Progress -Activity "Installing Windows Terminal" -Status "Complete" -PercentComplete 100
        Write-Progress -Activity "Installing Windows Terminal" -Completed

        if ($LASTEXITCODE -eq 0 -or (Test-WindowsTerminal)) {
            Write-Success "Windows Terminal installed successfully"
            return $true
        } else {
            throw "Installation failed with exit code: $LASTEXITCODE"
        }
    } catch {
        Write-Error "Failed to install Windows Terminal: $_"
        Write-Info "Please install manually from: https://aka.ms/terminal"
        return $false
    }
}

function Add-ContextMenuEntry {
    param(
        [string]$BaseKey,
        [string]$MenuName,
        [string]$MenuText,
        [string]$Command,
        [string]$Icon,
        [int]$Position = $null
    )

    try {
        $menuKey = "$BaseKey\$MenuName"

        # Create main menu key
        if (-not (Test-Path $menuKey)) {
            New-Item -Path $menuKey -Force | Out-Null
        }

        # Set menu text and icon
        Set-ItemProperty -Path $menuKey -Name "(Default)" -Value $MenuText -Force
        Set-ItemProperty -Path $menuKey -Name "Icon" -Value $Icon -Force

        # Optional: Set position
        if ($null -ne $Position) {
            Set-ItemProperty -Path $menuKey -Name "Position" -Value $Position -Force
        }

        # Create command subkey
        $commandKey = "$menuKey\command"
        if (-not (Test-Path $commandKey)) {
            New-Item -Path $commandKey -Force | Out-Null
        }

        # Set command
        Set-ItemProperty -Path $commandKey -Name "(Default)" -Value $Command -Force

        return $true
    } catch {
        Write-Error "Failed to create registry entry: $_"
        return $false
    }
}

function Install-ContextMenuEntries {
    param(
        [bool]$IncludeBackground = $true,
        [bool]$IncludeFolder = $true,
        [bool]$IncludeNewWindow = $true,
        [bool]$IncludeNewTab = $true
    )

    Write-Step "Installing Context Menu Entries"

    $wtPath = Get-WindowsTerminalPath
    if (-not $wtPath) {
        Write-Error "Cannot locate Windows Terminal executable!"
        Write-Info "Please restart your computer and try again."
        return $false
    }

    Write-Info "Using Windows Terminal at: $wtPath"

    $successCount = 0
    $totalOperations = 0

    # Define menu entries
    $entries = @()

    if ($IncludeNewWindow) {
        $entries += @{
            Name = "WindowsTerminalNew"
            Text = "Open Terminal here"
            Command = 'wt.exe -d "%V"'
            Description = "New Window"
        }
    }

    if ($IncludeNewTab) {
        $entries += @{
            Name = "WindowsTerminalTab"
            Text = "Open Terminal here in new tab"
            Command = 'wt.exe -w 0 new-tab -d "%V"'
            Description = "New Tab"
        }
    }

    # Install to background context menu
    if ($IncludeBackground) {
        $baseKey = "Registry::HKEY_CLASSES_ROOT\Directory\Background\shell"
        Write-Info "Adding to folder background context menu..."

        foreach ($entry in $entries) {
            $totalOperations++
            Write-Host "  - Adding: $($entry.Text) ($($entry.Description))" -ForegroundColor Gray

            if (Add-ContextMenuEntry -BaseKey $baseKey -MenuName $entry.Name -MenuText $entry.Text -Command $entry.Command -Icon "wt.exe") {
                $successCount++
                Write-Host "    [OK]" -ForegroundColor Green
            } else {
                Write-Host "    [FAILED]" -ForegroundColor Red
            }
        }
    }

    # Install to folder context menu
    if ($IncludeFolder) {
        $baseKey = "Registry::HKEY_CLASSES_ROOT\Directory\shell"
        Write-Info "Adding to folder context menu..."

        foreach ($entry in $entries) {
            $totalOperations++
            Write-Host "  - Adding: $($entry.Text) ($($entry.Description))" -ForegroundColor Gray

            if (Add-ContextMenuEntry -BaseKey $baseKey -MenuName $entry.Name -MenuText $entry.Text -Command $entry.Command -Icon "wt.exe") {
                $successCount++
                Write-Host "    [OK]" -ForegroundColor Green
            } else {
                Write-Host "    [FAILED]" -ForegroundColor Red
            }
        }
    }

    Write-Host ""
    if ($successCount -eq $totalOperations) {
        Write-Success "All context menu entries installed successfully! ($successCount/$totalOperations)"
        return $true
    } elseif ($successCount -gt 0) {
        Write-Warning "Partial installation: $successCount/$totalOperations entries installed"
        return $true
    } else {
        Write-Error "Installation failed: 0/$totalOperations entries installed"
        return $false
    }
}

function Test-Installation {
    Write-Step "Verifying Installation"

    $registryPaths = @(
        "Registry::HKEY_CLASSES_ROOT\Directory\Background\shell\WindowsTerminalNew",
        "Registry::HKEY_CLASSES_ROOT\Directory\Background\shell\WindowsTerminalTab",
        "Registry::HKEY_CLASSES_ROOT\Directory\shell\WindowsTerminalNew",
        "Registry::HKEY_CLASSES_ROOT\Directory\shell\WindowsTerminalTab"
    )

    $found = 0
    foreach ($path in $registryPaths) {
        if (Test-Path $path) {
            $found++
        }
    }

    Write-Info "Found $found out of $($registryPaths.Count) registry entries"

    if ($found -gt 0) {
        Write-Success "Installation verified!"
        return $true
    } else {
        Write-Warning "No registry entries found. Installation may have failed."
        return $false
    }
}

# ============================================================================
# INTERACTIVE MODE
# ============================================================================

function Start-InteractiveInstallation {
    Write-Header "Windows Terminal Context Menu Installer v$($script:Config.Version)"

    Write-Host "Welcome! This installer will add Windows Terminal to your Explorer context menu."
    Write-Host ""
    Write-Host "Features:" -ForegroundColor Cyan
    Write-Host "  - Quick access to Windows Terminal from any folder" -ForegroundColor White
    Write-Host "  - Open in new window or new tab" -ForegroundColor White
    Write-Host "  - Safe and reversible installation" -ForegroundColor White
    Write-Host "  - Automatic backup of registry settings" -ForegroundColor White

    # Main menu
    do {
        Show-Menu -Title "Choose Installation Mode" -Options @(
            "Express Installation (Recommended)",
            "Custom Installation",
            "Advanced Options",
            "Exit"
        )

        $choice = Get-UserChoice -Prompt "Enter your choice [1-4]" -ValidChoices @("1", "2", "3", "4")

        switch ($choice) {
            "1" {
                # Express installation
                Write-Header "Express Installation"
                Start-ExpressInstallation
                return
            }
            "2" {
                # Custom installation
                Write-Header "Custom Installation"
                Start-CustomInstallation
                return
            }
            "3" {
                # Advanced options
                Show-AdvancedOptions
            }
            "4" {
                Write-Info "Installation cancelled by user."
                exit 0
            }
        }
    } while ($true)
}

function Start-ExpressInstallation {
    Write-Info "Express installation will:"
    Write-Host "  1. Check/Install Windows Terminal" -ForegroundColor White
    Write-Host "  2. Create registry backup" -ForegroundColor White
    Write-Host "  3. Add all context menu options" -ForegroundColor White
    Write-Host ""

    $proceed = Get-UserChoice -Prompt "Proceed? (y/n)" -ValidChoices @("y", "n", "Y", "N") -Default "y"

    if ($proceed -like "n") {
        Write-Info "Installation cancelled."
        return
    }

    # Step 1: Install Windows Terminal
    if (-not $SkipTerminalInstall) {
        if (-not (Install-WindowsTerminal)) {
            Write-Error "Cannot proceed without Windows Terminal."
            pause
            return
        }
    }

    # Step 2: Create backup
    $backup = New-RegistryBackup

    # Step 3: Install context menu entries
    $success = Install-ContextMenuEntries -IncludeBackground $true -IncludeFolder $true -IncludeNewWindow $true -IncludeNewTab $true

    # Step 4: Verify
    if ($success) {
        Test-Installation
        Show-CompletionMessage -BackupPath $backup
    }
}

function Start-CustomInstallation {
    Write-Info "Customize your installation options:"
    Write-Host ""

    # Ask about Windows Terminal
    if (-not $SkipTerminalInstall -and -not (Test-WindowsTerminal)) {
        $installWT = Get-UserChoice -Prompt "Install Windows Terminal? (y/n)" -ValidChoices @("y", "n", "Y", "N") -Default "y"
        if ($installWT -like "y") {
            Install-WindowsTerminal
        }
    }

    # Ask about context menu locations
    Write-Host ""
    Write-Info "Where would you like to add context menu entries?"
    $includeBackground = (Get-UserChoice -Prompt "Add to folder background (right-click in empty space)? (y/n)" -ValidChoices @("y", "n", "Y", "N") -Default "y") -like "y"
    $includeFolder = (Get-UserChoice -Prompt "Add to folder itself (right-click on folder)? (y/n)" -ValidChoices @("y", "n", "Y", "N") -Default "y") -like "y"

    # Ask about menu options
    Write-Host ""
    Write-Info "Which menu options would you like?"
    $includeNewWindow = (Get-UserChoice -Prompt "Add 'Open Terminal here' (new window)? (y/n)" -ValidChoices @("y", "n", "Y", "N") -Default "y") -like "y"
    $includeNewTab = (Get-UserChoice -Prompt "Add 'Open Terminal here in new tab'? (y/n)" -ValidChoices @("y", "n", "Y", "N") -Default "y") -like "y"

    # Create backup
    Write-Host ""
    $createBackup = (Get-UserChoice -Prompt "Create registry backup? (y/n)" -ValidChoices @("y", "n", "Y", "N") -Default "y") -like "y"

    $backup = $null
    if ($createBackup) {
        $backup = New-RegistryBackup
    }

    # Install
    Write-Host ""
    $success = Install-ContextMenuEntries -IncludeBackground $includeBackground -IncludeFolder $includeFolder -IncludeNewWindow $includeNewWindow -IncludeNewTab $includeNewTab

    # Verify
    if ($success) {
        Test-Installation
        Show-CompletionMessage -BackupPath $backup
    }
}

function Show-AdvancedOptions {
    Write-Header "Advanced Options"

    Show-Menu -Title "Advanced Options" -Options @(
        "Toggle registry backup (Currently: $($script:Config.BackupEnabled))",
        "View current installation status",
        "Manual registry path input",
        "Back to main menu"
    )

    $choice = Get-UserChoice -Prompt "Enter your choice [1-4]" -ValidChoices @("1", "2", "3", "4")

    switch ($choice) {
        "1" {
            $script:Config.BackupEnabled = -not $script:Config.BackupEnabled
            Write-Success "Registry backup is now: $($script:Config.BackupEnabled)"
            pause
        }
        "2" {
            Test-Installation
            pause
        }
        "3" {
            Write-Info "This feature allows advanced users to specify custom registry paths."
            Write-Warning "Use with caution!"
            pause
        }
        "4" {
            return
        }
    }
}

function Show-CompletionMessage {
    param([string]$BackupPath)

    Write-Header "Installation Complete!" "Green"

    Write-Host "SUCCESS! Windows Terminal has been added to your context menu." -ForegroundColor Green
    Write-Host ""
    Write-Host "How to use:" -ForegroundColor Cyan
    Write-Host "  1. Open File Explorer" -ForegroundColor White
    Write-Host "  2. Navigate to any folder" -ForegroundColor White
    Write-Host "  3. Right-click in the folder or on a folder" -ForegroundColor White
    Write-Host "  4. Look for 'Open Terminal here' options" -ForegroundColor White
    Write-Host ""

    if ($BackupPath) {
        Write-Info "Registry backup saved to:"
        Write-Host "  $BackupPath" -ForegroundColor Gray
        Write-Host ""
    }

    Write-Info "To uninstall, run: uninstall-wt-context.ps1"
    Write-Host ""
    Write-Host ("=" * 70) -ForegroundColor Green
    Write-Host ""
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

# Run installation
try {
    if ($Silent) {
        # Silent mode
        Write-Header "Windows Terminal Context Menu Installer (Silent Mode)"

        if (-not $SkipTerminalInstall) {
            Install-WindowsTerminal | Out-Null
        }

        New-RegistryBackup | Out-Null
        $success = Install-ContextMenuEntries -IncludeBackground $true -IncludeFolder $true -IncludeNewWindow $true -IncludeNewTab $true

        if ($success) {
            Write-Success "Installation completed successfully!"
            exit 0
        } else {
            Write-Error "Installation failed!"
            exit 1
        }
    } else {
        # Interactive mode
        Start-InteractiveInstallation
    }
} catch {
    Write-Error "An unexpected error occurred: $_"
    Write-Host $_.ScriptStackTrace -ForegroundColor DarkGray
    pause
    exit 1
}

# Done
Write-Host ""
pause
