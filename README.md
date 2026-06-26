# 🚀 Windows Terminal Context Menu Installer

**One-click access to Windows Terminal from anywhere in Windows Explorer!**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![Windows](https://img.shields.io/badge/Platform-Windows%2010%2F11-0078D6?logo=windows)](https://www.microsoft.com/windows)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?logo=powershell)](https://docs.microsoft.com/powershell/)

---

## ✨ Features

### 🎯 Smart Installation
- **Interactive Installation** - Choose exactly what you want with guided menus
- **Express Installation** - One-click setup with recommended settings
- **Silent Installation** - Perfect for automated deployments
- **Auto-Detection** - Automatically installs Windows Terminal if not present

### 🛡️ Safe & Reliable
- **Registry Backup** - Automatic backup before any changes
- **Easy Uninstallation** - Complete removal with one click
- **No Side Effects** - Only modifies context menu entries
- **Verification Tool** - Built-in diagnostics to check installation

### 🎨 Context Menu Options
- **"Open Terminal here"** - Opens Windows Terminal in a new window
- **"Open Terminal here in new tab"** - Opens a new tab in existing window
- Works on both **folder backgrounds** and **folders themselves**

### ⚙️ Customization
- Choose which context menu locations to add (background, folders, or both)
- Select which menu options to install (new window, new tab, or both)
- Customize installation behavior with command-line parameters

---

## 📋 Requirements

- **OS**: Windows 10 (Build 19041+) or Windows 11
- **Permissions**: Administrator privileges
- **Tools**: PowerShell 5.1+ (included in Windows)
- **Package Manager**: winget (for automatic Windows Terminal installation)

---

## 🎯 Quick Start

### Method 1: One-Click Installation (Easiest)

1. **Download** all files from this gist
2. **Right-click** `install.bat`
3. Select **"Run as administrator"**
4. Choose your installation mode and follow prompts

### Method 2: PowerShell Direct

```powershell
# Download and run (replace with your gist URL)
irm YOUR_GIST_RAW_URL/install-wt-context.ps1 | iex

# Or download and run locally
powershell -ExecutionPolicy Bypass -File .\install-wt-context.ps1
```

### Method 3: Silent Installation

```powershell
# For automated deployments
powershell -ExecutionPolicy Bypass -File .\install-wt-context.ps1 -Silent
```

---

## 🎨 Installation Modes

### 1️⃣ Express Installation (Recommended)
- **Best for**: First-time users who want quick setup
- **What it does**: Installs everything with optimal settings
- **Time**: ~30 seconds

### 2️⃣ Interactive Installation
- **Best for**: Users who want control over options
- **What it does**: Guided menu to choose:
  - Which context menu locations (background/folders)
  - Which menu options (new window/new tab)
  - Whether to create backups
- **Time**: ~1-2 minutes

### 3️⃣ Silent Installation
- **Best for**: IT administrators, automated deployments
- **What it does**: Installs everything without prompts
- **Time**: ~20 seconds

---

## 📸 What You Get

After installation, **right-click** in any folder or on any folder to see:

```
┌─────────────────────────────────────────┐
│  📂 Open                                │
│  ✂️  Cut                                 │
│  📋 Copy                                │
│  ─────────────────────────────          │
│  ⚡ Open Terminal here                  │  ← Opens in new window
│  📑 Open Terminal here in new tab       │  ← Opens as new tab
│  ─────────────────────────────          │
│  🔗 Create shortcut                     │
│  🗑️  Delete                              │
│  ✏️  Rename                              │
│  📄 Properties                          │
└─────────────────────────────────────────┘
```

---

## 🔧 Advanced Usage

### Command-Line Parameters

#### Installer (`install-wt-context.ps1`)

```powershell
# Silent installation without prompts
.\install-wt-context.ps1 -Silent

# Skip Windows Terminal installation check
.\install-wt-context.ps1 -SkipTerminalInstall

# Combine parameters
.\install-wt-context.ps1 -Silent -SkipTerminalInstall
```

#### Uninstaller (`uninstall-wt-context.ps1`)

```powershell
# Silent uninstallation
.\uninstall-wt-context.ps1 -Silent

# Keep backup files after uninstall
.\uninstall-wt-context.ps1 -KeepBackup

# Combine parameters
.\uninstall-wt-context.ps1 -Silent -KeepBackup
```

#### Verification (`verify-installation.ps1`)

```powershell
# Quick verification
.\verify-installation.ps1

# Detailed verification with full diagnostics
.\verify-installation.ps1 -Detailed
```

---

## 🗑️ Uninstallation

### Using Batch File
1. Right-click `uninstall.bat`
2. Select **"Run as administrator"**
3. Choose uninstallation mode

### Using PowerShell
```powershell
# Interactive uninstallation
.\uninstall-wt-context.ps1

# Silent uninstallation
.\uninstall-wt-context.ps1 -Silent
```

### What Gets Removed
- ✅ All context menu registry entries
- ✅ Menu icons and commands

### What Stays
- ✅ Windows Terminal application
- ✅ Your Windows Terminal settings and profiles
- ✅ Registry backup files (optional to delete)

---

## 🔍 Verification

Check if everything is installed correctly:

```powershell
# Run verification tool
.\verify-installation.ps1

# Get detailed report
.\verify-installation.ps1 -Detailed
```

The verification tool checks:
- ✅ Windows Terminal installation
- ✅ All registry entries
- ✅ Icon configuration
- ✅ Backup files
- ✅ System requirements

---

## 🛠️ How It Works

### Under the Hood

1. **Detection Phase**
   - Checks if Windows Terminal is installed
   - Verifies PowerShell and winget availability
   - Scans for existing context menu entries

2. **Installation Phase**
   - Installs Windows Terminal via winget (if needed)
   - Creates registry backup to `%TEMP%`
   - Adds registry keys to:
     ```
     HKEY_CLASSES_ROOT\Directory\Background\shell\
     HKEY_CLASSES_ROOT\Directory\shell\
     ```

3. **Verification Phase**
   - Tests all registry entries
   - Verifies commands are correct
   - Displays installation status

### Registry Keys Created

| Key Name | Location | Command | Purpose |
|----------|----------|---------|---------|
| `WindowsTerminalNew` | Background | `wt.exe -d "%V"` | New window from folder background |
| `WindowsTerminalTab` | Background | `wt.exe -w 0 new-tab -d "%V"` | New tab from folder background |
| `WindowsTerminalNew` | Folder | `wt.exe -d "%V"` | New window from folder |
| `WindowsTerminalTab` | Folder | `wt.exe -w 0 new-tab -d "%V"` | New tab from folder |

---

## 🛡️ Safety Features

### Automatic Backups
- Registry backed up to `%TEMP%\wt-context-backup-TIMESTAMP.reg`
- Restore anytime by double-clicking backup file
- Backups are managed during uninstallation

### Pre-Flight Checks
- ✅ Administrator privilege verification
- ✅ PowerShell version check
- ✅ Windows version compatibility
- ✅ Existing installation detection

### Error Handling
- Graceful failure with clear error messages
- No partial installations (all-or-nothing)
- Rollback capability via backups

---

## 💡 Tips & Tricks

### Pro Tips
- **New Window vs Tab**: Hold `Shift` while right-clicking to access "New Tab" faster
- **Default Profile**: Windows Terminal opens with your default profile
- **Custom Profiles**: Configure in Windows Terminal settings (`Ctrl+,`)
- **Keyboard Shortcut**: After opening, use `Ctrl+Shift+T` for new tabs

### Customization Ideas
- Edit registry values to change menu text
- Modify commands to open specific profiles
- Add custom icons by changing icon paths
- Set menu position with `Position` registry value

### Troubleshooting
- **Menu doesn't appear**: Restart Windows Explorer
  ```cmd
  taskkill /f /im explorer.exe && start explorer.exe
  ```
- **"wt.exe not found"**: Restart computer after installation
- **Access denied**: Ensure running as Administrator
- **Menu items duplicated**: Run uninstaller first, then reinstall

---

## 📂 File Structure

```
windows-terminal-context-menu/
├── 📄 README.md                    # This file
├── 📄 QUICKSTART.md               # Quick 3-step guide
├── 📄 LICENSE                     # MIT License
│
├── 🔧 install.bat                 # Interactive launcher (CMD)
├── 🔧 install-wt-context.ps1      # Main installer (PowerShell)
│
├── 🗑️ uninstall.bat               # Uninstaller launcher (CMD)
├── 🗑️ uninstall-wt-context.ps1    # Main uninstaller (PowerShell)
│
└── 🔍 verify-installation.ps1     # Verification tool
```

---

## 🐛 Troubleshooting Guide

### Issue: Context menu doesn't appear

**Solution 1**: Restart Windows Explorer
```cmd
taskkill /f /im explorer.exe
start explorer.exe
```

**Solution 2**: Run verification tool
```powershell
.\verify-installation.ps1 -Detailed
```

**Solution 3**: Check if entries exist
```powershell
reg query "HKCR\Directory\Background\shell\WindowsTerminalNew"
```

---

### Issue: "Windows Terminal not found" after installation

**Solution**: Restart your computer, then run:
```powershell
winget install Microsoft.WindowsTerminal
```

---

### Issue: "Access Denied" errors

**Causes**:
- Not running as Administrator
- Antivirus blocking registry modifications
- User Account Control (UAC) restrictions

**Solution**:
1. Right-click script → "Run as administrator"
2. Temporarily disable antivirus
3. Check UAC settings

---

### Issue: "winget not found"

**Solution**:
1. Update Windows to latest version
2. Install App Installer from Microsoft Store
3. Or download Windows Terminal manually: https://aka.ms/terminal

---

### Issue: Menu items appear but don't work

**Check**: Windows Terminal path
```powershell
where.exe wt.exe
```

**Solution**: Reinstall Windows Terminal
```powershell
winget uninstall Microsoft.WindowsTerminal
winget install Microsoft.WindowsTerminal
```

---

## 🤝 Contributing

Contributions welcome! Here's how you can help:

- 🐛 **Report bugs** - Open an issue with details
- 💡 **Suggest features** - Share your ideas
- 📝 **Improve docs** - Fix typos, add examples
- 🔧 **Submit PRs** - Fork, modify, and submit

---

## 📜 License

This project is licensed under the **MIT License** - free for personal and commercial use.

```
MIT License - Copyright (c) 2024

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
```

---

## 🌟 Show Your Support

If this tool helped you, please:
- ⭐ **Star this gist**
- 🔄 **Share with others**
- 💬 **Leave feedback**
- 🐛 **Report issues**

---

## 📞 Support

- **Issues**: Open an issue on this gist
- **Questions**: Comment on this gist
- **Feature Requests**: Open an issue with [Feature Request] tag

---

## 🎯 Related Projects

- [Windows Terminal](https://github.com/microsoft/terminal) - The terminal application itself
- [Oh My Posh](https://ohmyposh.dev/) - Prompt theme engine
- [PowerShell](https://github.com/PowerShell/PowerShell) - Cross-platform automation tool

---

## 📊 Stats

- **Version**: 2.0
- **Last Updated**: 2024
- **Compatibility**: Windows 10/11
- **Languages**: PowerShell, Batch
- **Lines of Code**: ~1000+

---

## 🙏 Acknowledgments

- Microsoft for Windows Terminal
- The open-source community
- All contributors and users

---

<div align="center">

**Made with ❤️ for the Windows Terminal community**

[⬆ Back to Top](#-windows-terminal-context-menu-installer)

</div>
