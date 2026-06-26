# ⚡ Quick Start Guide

## 🎯 Installation in 3 Steps

### 1️⃣ Download
Download all files from this gist to a folder on your computer.

### 2️⃣ Run as Administrator
**Right-click `install.bat`** and select **"Run as administrator"**

### 3️⃣ Choose Mode
Select your installation mode:
- **[1] Express** - Quick setup (recommended)
- **[2] Interactive** - Custom options
- **[3] Silent** - Automatic

---

## ✅ Verify Installation

After installation, check if it worked:

```powershell
.\verify-installation.ps1
```

Or test manually:
1. Open **File Explorer**
2. Navigate to any folder
3. **Right-click** in the folder
4. Look for **"Open Terminal here"** options

---

## 🎨 What You Get

**Right-click anywhere** in File Explorer to see:

- ⚡ **Open Terminal here** → New window
- 📑 **Open Terminal here in new tab** → New tab

Works on:
- ✅ Folder backgrounds (right-click empty space)
- ✅ Folders themselves (right-click on folder)

---

## 🗑️ Uninstall

To remove context menu entries:

**Right-click `uninstall.bat`** → **"Run as administrator"**

---

## 🐛 Troubleshooting

### Menu doesn't appear?
Restart Windows Explorer:
```cmd
taskkill /f /im explorer.exe && start explorer.exe
```

### Need detailed diagnostics?
```powershell
.\verify-installation.ps1 -Detailed
```

### Still having issues?
- Make sure you ran as Administrator
- Restart your computer
- Check README.md for full troubleshooting guide

---

## 💡 Pro Tips

- **New Window**: Best for starting fresh terminal sessions
- **New Tab**: Best for grouping multiple terminal locations
- **Default Profile**: Windows Terminal uses your default profile
- **Customize**: Press `Ctrl+,` in Windows Terminal to configure

---

## 📚 Need More Info?

- **Full Guide**: See README.md
- **Advanced Options**: See install-wt-context.ps1 parameters
- **Verification**: Use verify-installation.ps1
- **Publishing**: See GIST_PUBLISHING_GUIDE.md

---

<div align="center">

**That's it! Enjoy faster terminal access!** 🎉

[⬆ Back to Top](#-quick-start-guide)

</div>
