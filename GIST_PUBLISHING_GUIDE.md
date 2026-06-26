# GitHub Gist Publishing Guide

## 📦 How to Publish This as a GitHub Gist

### Step 1: Create the Gist

1. Go to https://gist.github.com
2. Sign in to your GitHub account
3. You'll see a form to create a new gist

### Step 2: Add Files

Add each file individually to the gist:

**File 1: README.md**
- Filename: `README.md`
- Content: Copy from `README.md`

**File 2: install-wt-context.ps1**
- Filename: `install-wt-context.ps1`
- Content: Copy from `install-wt-context.ps1`

**File 3: uninstall-wt-context.ps1**
- Filename: `uninstall-wt-context.ps1`
- Content: Copy from `uninstall-wt-context.ps1`

**File 4: install.bat**
- Filename: `install.bat`
- Content: Copy from `install.bat`

**File 5: uninstall.bat**
- Filename: `uninstall.bat`
- Content: Copy from `uninstall.bat`

### Step 3: Configure Gist Settings

- **Description**: `Windows Terminal Context Menu Installer - Add right-click terminal access to Windows Explorer`
- **Visibility**: Choose "Public" (so others can access it)
- Click **"Create public gist"** or **"Create secret gist"**

### Step 4: Get Your Gist URL

After creation, you'll get a URL like:
```
https://gist.github.com/YOUR_USERNAME/GIST_ID
```

### Step 5: Update LinkedIn Posts

1. Open `LINKEDIN_POST.md` or `LINKEDIN_POST_SHORT.md`
2. Replace `[Your Gist URL]` with your actual gist URL
3. Post to LinkedIn!

## 🔗 Direct Download Links

You can provide users with direct links to individual files:

**Raw file URL format:**
```
https://gist.githubusercontent.com/YOUR_USERNAME/GIST_ID/raw/FILENAME
```

**Example usage in README:**
```markdown
Download: [install-wt-context.ps1](https://gist.githubusercontent.com/YOUR_USERNAME/GIST_ID/raw/install-wt-context.ps1)
```

## 💡 Tips

1. **Test Before Publishing**: Run the scripts on your machine first to ensure they work
2. **Add Tags**: When posting on LinkedIn, use relevant hashtags from the post template
3. **Engage**: Respond to comments and questions about the script
4. **Update**: If you improve the script, update the gist (it maintains version history)
5. **Star Count**: GitHub gists can be starred - encourage people to star if they find it useful

## 📊 Track Engagement

- Gists show view count and star count
- Check the "Revisions" tab to see version history
- Monitor forks to see who's using/modifying it

## 🎯 Sharing Options

**Direct link to gist:**
```
https://gist.github.com/YOUR_USERNAME/GIST_ID
```

**Clone command for developers:**
```bash
git clone https://gist.github.com/YOUR_USERNAME/GIST_ID.git windows-terminal-context
```

**One-liner install (update README with this after publishing):**
```powershell
irm https://gist.githubusercontent.com/YOUR_USERNAME/GIST_ID/raw/install-wt-context.ps1 | iex
```

## ✅ Pre-Publishing Checklist

- [ ] Test install.bat on your machine
- [ ] Test uninstall.bat to ensure clean removal
- [ ] Verify all files are included
- [ ] Check README for completeness
- [ ] Ensure no personal/sensitive information in files
- [ ] Test on Windows 10 and/or Windows 11 if possible
- [ ] Prepare social media posts
- [ ] Have responses ready for common questions

---

Good luck with your gist! 🚀
