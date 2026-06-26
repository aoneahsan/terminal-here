# Changelog

All notable changes to this project will be documented in this file.

## [2.0.0] - 2024

### 🚀 Major Release - Complete Redesign

### Added
- **Interactive Installation Mode** with guided menus
- **Express Installation** for quick one-click setup
- **Silent Installation** mode for automated deployments
- **Custom Installation** with granular control
- **Advanced Options** menu in interactive mode
- **Progress Indicators** during installation
- **Colored Output** for better readability
- **Menu System** for user choices
- **Comprehensive Verification Tool** with detailed diagnostics
- **Enhanced Uninstaller** with interactive options
- **Backup Management** system
- **Pre-flight Checks** for system requirements
- **Command-line Parameters** for automation
  - `-Silent` - Run without prompts
  - `-SkipTerminalInstall` - Skip Terminal installation check
  - `-KeepBackup` - Preserve backup files
  - `-Detailed` - Detailed verification output

### Enhanced
- **Error Handling** - Comprehensive try-catch blocks
- **User Feedback** - Clear, actionable messages
- **Registry Backups** - Automatic with timestamp
- **Installation Verification** - Multi-step validation
- **Documentation** - Complete rewrite with examples
- **Code Quality** - Modular functions, better structure
- **User Experience** - Interactive prompts and confirmations

### Fixed
- Registry key creation error handling
- Windows Terminal path detection
- Winget availability checks
- Admin privilege validation
- PowerShell version compatibility

### Changed
- Menu text updated for clarity:
  - "Open Terminal here" (was "Open new Terminal Here")
  - "Open Terminal here in new tab" (was "Open Terminal Here In Tab")
- Batch files now include installation mode selection
- Verification tool provides comprehensive report
- Uninstaller shows what will be removed before proceeding

---

## [1.0.0] - 2024 (Initial Release)

### Added
- Basic PowerShell installer script
- Simple batch file launcher
- Windows Terminal installation via winget
- Registry key creation for context menu
- Basic uninstaller
- Simple verification checks
- README documentation
- Quick start guide

### Features
- Add context menu to folder backgrounds
- Add context menu to folders
- Two menu options (new window, new tab)
- Automatic registry backup
- Basic error handling

---

## Version Numbering

This project follows [Semantic Versioning](https://semver.org/):
- **Major**: Breaking changes or major feature additions
- **Minor**: New features, backwards compatible
- **Patch**: Bug fixes, minor improvements

---

## Upgrade Guide

### From v1.0 to v2.0

**Breaking Changes:**
- None - v2.0 is fully backwards compatible

**New Features Available:**
- Interactive installation modes
- Enhanced verification tool
- Advanced customization options
- Better error handling

**Recommended Actions:**
1. Uninstall v1.0: Run `uninstall-wt-context.ps1`
2. Download v2.0 files
3. Run `install.bat` and choose your preferred mode
4. Verify with `verify-installation.ps1 -Detailed`

**Migration is Optional:**
- v1.0 installations continue to work
- v2.0 adds features but doesn't break existing setups
- You can reinstall anytime without issues

---

## Future Roadmap

### Planned Features (v2.1)
- [ ] Custom icon support
- [ ] Profile selection in context menu
- [ ] Position customization
- [ ] Multi-language support
- [ ] Theme-aware icons

### Under Consideration (v3.0)
- [ ] GUI installer
- [ ] Windows Terminal Preview support
- [ ] PowerShell 7+ exclusive features
- [ ] Advanced customization wizard
- [ ] Integration with other terminals (WSL, Git Bash)

### Community Requests
- [ ] Portable/non-admin installation mode
- [ ] Context menu for drives
- [ ] Custom command support
- [ ] Keyboard shortcut integration

---

## Contributing

See something that could be improved? Found a bug? Have a feature idea?

**Ways to contribute:**
1. Report bugs via GitHub issues
2. Suggest features in discussions
3. Submit pull requests
4. Improve documentation
5. Share with others

---

## Credits

### Version 2.0 Contributors
- Lead Developer: [Your Name]
- Community feedback and testing

### Special Thanks
- Microsoft Windows Terminal Team
- PowerShell community
- All users who provided feedback

---

<div align="center">

**[⬆ Back to Top](#changelog)**

</div>
