# ============================================================================
# Windows Terminal Context Menu - Installation Verification Tool
# ============================================================================

param(
    [switch]$Detailed = $false
)

# UI Functions
function Write-Header {
    param([string]$Text, [string]$Color = "Cyan")
    Write-Host ""
    Write-Host ("=" * 75) -ForegroundColor $Color
    Write-Host " $Text" -ForegroundColor $Color
    Write-Host ("=" * 75) -ForegroundColor $Color
    Write-Host ""
}

function Write-Success { Write-Host "[OK]     $args" -ForegroundColor Green }
function Write-Fail { Write-Host "[FAIL]   $args" -ForegroundColor Red }
function Write-Info { Write-Host "[INFO]   $args" -ForegroundColor Cyan }
function Write-Warn { Write-Host "[WARN]   $args" -ForegroundColor Yellow }

function Write-TestResult {
    param([bool]$Passed, [string]$Message, [string]$Details = "")

    if ($Passed) {
        Write-Success $Message
        if ($Details -and $Detailed) {
            Write-Host "         $Details" -ForegroundColor DarkGray
        }
    } else {
        Write-Fail $Message
        if ($Details) {
            Write-Host "         $Details" -ForegroundColor DarkGray
        }
    }
}

# ============================================================================
# VERIFICATION TESTS
# ============================================================================

Write-Header "Windows Terminal Context Menu - Verification Report"

$script:testsPassed = 0
$script:testsFailed = 0
$script:testsWarning = 0

function Test-Component {
    param([string]$Name, [scriptblock]$Test)

    Write-Host ""
    Write-Host "Testing: $Name" -ForegroundColor Yellow
    Write-Host ("-" * 75) -ForegroundColor DarkGray

    try {
        & $Test
    } catch {
        Write-Fail "Test error: $_"
        $script:testsFailed++
    }
}

# Test 1: Windows Terminal Installation
Test-Component "Windows Terminal Installation" {
    $wt = Get-Command wt.exe -ErrorAction SilentlyContinue

    if ($wt) {
        Write-TestResult -Passed $true -Message "Windows Terminal is installed" -Details "Path: $($wt.Source)"

        # Try to get version
        try {
            $version = (Get-AppxPackage -Name Microsoft.WindowsTerminal).Version
            if ($version) {
                Write-Info "Version: $version"
            }
        } catch {
            # Version check failed, but terminal exists
        }

        $script:testsPassed++
    } else {
        Write-TestResult -Passed $false -Message "Windows Terminal not found" -Details "Install from https://aka.ms/terminal"
        $script:testsFailed++
    }
}

# Test 2: Registry Entries
Test-Component "Context Menu Registry Entries" {
    $entries = @(
        @{
            Path = "Registry::HKEY_CLASSES_ROOT\Directory\Background\shell\WindowsTerminalNew"
            Name = "Background - New Window"
            Expected = 'wt.exe -d "%V"'
        },
        @{
            Path = "Registry::HKEY_CLASSES_ROOT\Directory\Background\shell\WindowsTerminalTab"
            Name = "Background - New Tab"
            Expected = 'wt.exe -w 0 new-tab -d "%V"'
        },
        @{
            Path = "Registry::HKEY_CLASSES_ROOT\Directory\shell\WindowsTerminalNew"
            Name = "Folder - New Window"
            Expected = 'wt.exe -d "%V"'
        },
        @{
            Path = "Registry::HKEY_CLASSES_ROOT\Directory\shell\WindowsTerminalTab"
            Name = "Folder - New Tab"
            Expected = 'wt.exe -w 0 new-tab -d "%V"'
        }
    )

    $foundCount = 0

    foreach ($entry in $entries) {
        $exists = Test-Path $entry.Path

        if ($exists) {
            # Check command
            $cmdPath = "$($entry.Path)\command"
            $command = $null

            if (Test-Path $cmdPath) {
                try {
                    $command = (Get-ItemProperty -Path $cmdPath -ErrorAction SilentlyContinue).'(default)'
                } catch {}
            }

            $menuText = $null
            try {
                $menuText = (Get-ItemProperty -Path $entry.Path -ErrorAction SilentlyContinue).'(default)'
            } catch {}

            Write-TestResult -Passed $true -Message $entry.Name -Details "Text: '$menuText'"

            if ($Detailed -and $command) {
                Write-Host "         Command: $command" -ForegroundColor DarkGray
            }

            $foundCount++
            $script:testsPassed++
        } else {
            Write-TestResult -Passed $false -Message $entry.Name -Details "Registry key not found"
            $script:testsFailed++
        }
    }

    if ($foundCount -eq 4) {
        Write-Host ""
        Write-Success "All $foundCount context menu entries are present!"
    } elseif ($foundCount -gt 0) {
        Write-Host ""
        Write-Warn "Partial installation: $foundCount of 4 entries found"
        $script:testsWarning++
    } else {
        Write-Host ""
        Write-Fail "No context menu entries found!"
    }
}

# Test 3: Icon Configuration
Test-Component "Icon Configuration" {
    $iconKey = "Registry::HKEY_CLASSES_ROOT\Directory\Background\shell\WindowsTerminalNew"

    if (Test-Path $iconKey) {
        try {
            $icon = (Get-ItemProperty -Path $iconKey -ErrorAction SilentlyContinue).'Icon'
            if ($icon) {
                Write-TestResult -Passed $true -Message "Icon configured" -Details "Icon: $icon"
                $script:testsPassed++
            } else {
                Write-TestResult -Passed $false -Message "Icon not configured"
                $script:testsFailed++
            }
        } catch {
            Write-TestResult -Passed $false -Message "Could not read icon setting"
            $script:testsFailed++
        }
    } else {
        Write-Warn "Skipping (context menu not installed)"
    }
}

# Test 4: Backup Files
Test-Component "Backup Files" {
    $backupPattern = "$env:TEMP\wt-context-backup-*.reg"
    $backups = Get-ChildItem -Path $env:TEMP -Filter "wt-context-backup-*.reg" -ErrorAction SilentlyContinue

    if ($backups.Count -gt 0) {
        Write-Info "Found $($backups.Count) backup file(s)"

        if ($Detailed) {
            foreach ($backup in $backups | Select-Object -First 3) {
                $age = (Get-Date) - $backup.LastWriteTime
                $ageStr = if ($age.Days -gt 0) { "$($age.Days) days ago" }
                         elseif ($age.Hours -gt 0) { "$($age.Hours) hours ago" }
                         else { "$($age.Minutes) minutes ago" }

                Write-Host "         - $($backup.Name) (created $ageStr)" -ForegroundColor DarkGray
            }

            if ($backups.Count -gt 3) {
                Write-Host "         ... and $($backups.Count - 3) more" -ForegroundColor DarkGray
            }
        }

        $script:testsPassed++
    } else {
        Write-Info "No backup files found (optional)"
    }
}

# Test 5: System Requirements
Test-Component "System Requirements" {
    # Check OS version
    $os = Get-CimInstance Win32_OperatingSystem
    $osName = $os.Caption
    $osBuild = $os.BuildNumber

    Write-Info "OS: $osName (Build $osBuild)"

    if ($osBuild -ge 19041) {
        Write-TestResult -Passed $true -Message "Windows version supported" -Details "Build $osBuild >= 19041"
        $script:testsPassed++
    } else {
        Write-TestResult -Passed $false -Message "Windows version may not be fully supported" -Details "Build $osBuild < 19041"
        $script:testsWarning++
    }

    # Check PowerShell version
    $psVersion = $PSVersionTable.PSVersion
    Write-Info "PowerShell: $psVersion"

    if ($psVersion.Major -ge 5) {
        Write-TestResult -Passed $true -Message "PowerShell version supported" -Details "v$psVersion"
        $script:testsPassed++
    } else {
        Write-TestResult -Passed $false -Message "PowerShell version outdated" -Details "v$psVersion < 5.0"
        $script:testsFailed++
    }
}

# ============================================================================
# SUMMARY
# ============================================================================

Write-Host ""
Write-Header "Verification Summary" $(if ($testsFailed -eq 0 -and $testsWarning -eq 0) { "Green" } elseif ($testsFailed -eq 0) { "Yellow" } else { "Red" })

$totalTests = $testsPassed + $testsFailed
$passRate = if ($totalTests -gt 0) { [math]::Round(($testsPassed / $totalTests) * 100, 1) } else { 0 }

Write-Host "Test Results:" -ForegroundColor Cyan
Write-Host "  Passed:   $testsPassed" -ForegroundColor Green
Write-Host "  Failed:   $testsFailed" -ForegroundColor $(if ($testsFailed -gt 0) { "Red" } else { "Gray" })
Write-Host "  Warnings: $testsWarning" -ForegroundColor $(if ($testsWarning -gt 0) { "Yellow" } else { "Gray" })
Write-Host "  Total:    $totalTests" -ForegroundColor White
Write-Host "  Pass Rate: $passRate%" -ForegroundColor $(if ($passRate -eq 100) { "Green" } elseif ($passRate -ge 75) { "Yellow" } else { "Red" })
Write-Host ""

# Overall status
if ($testsFailed -eq 0 -and $testsWarning -eq 0) {
    Write-Host "STATUS: " -NoNewline -ForegroundColor White
    Write-Host "EXCELLENT" -ForegroundColor Green
    Write-Host ""
    Write-Host "All components are properly installed and configured!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Cyan
    Write-Host "  1. Open File Explorer" -ForegroundColor White
    Write-Host "  2. Navigate to any folder" -ForegroundColor White
    Write-Host "  3. Right-click in the folder or on a folder" -ForegroundColor White
    Write-Host "  4. Look for 'Open Terminal here' options" -ForegroundColor White
} elseif ($testsFailed -eq 0) {
    Write-Host "STATUS: " -NoNewline -ForegroundColor White
    Write-Host "GOOD" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Installation is functional but has minor warnings." -ForegroundColor Yellow
} else {
    Write-Host "STATUS: " -NoNewline -ForegroundColor White
    Write-Host "ISSUES DETECTED" -ForegroundColor Red
    Write-Host ""
    Write-Host "Some components are not properly installed." -ForegroundColor Red
    Write-Host "Try running install-wt-context.ps1 as Administrator." -ForegroundColor Yellow
}

Write-Host ""
Write-Host ("=" * 75) -ForegroundColor Cyan
Write-Host ""

# Return exit code
if ($testsFailed -eq 0) {
    exit 0
} else {
    exit 1
}
