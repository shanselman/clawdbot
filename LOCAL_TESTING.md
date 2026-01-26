# Local Testing and Setup Guide

## How to Test the Windows PowerShell 7 Implementation Locally

This guide shows you how to test the new Windows PowerShell 7 and GitHub Copilot features both on Windows and during development on macOS/Linux.

---

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Testing on Windows](#testing-on-windows)
3. [Testing on macOS/Linux (Development)](#testing-on-macoslinux-development)
4. [Verification Checklist](#verification-checklist)
5. [Troubleshooting](#troubleshooting)

---

## Prerequisites

### For Windows Testing

You need:
- **Windows 10 or 11** (22H2 or later recommended)
- **PowerShell 7+** (not Windows PowerShell 5.1)
- **Git for Windows** (if testing git install method)
- **Admin privileges** (optional, for some daemon operations)

### For Development Testing (macOS/Linux)

You need:
- **PowerShell 7+** (cross-platform)
- **Git**
- **Node.js 22+**
- **pnpm** (recommended)

---

## Testing on Windows

### Step 1: Install PowerShell 7

Check if you have PowerShell 7+:

```powershell
$PSVersionTable.PSVersion
```

If you see version 5.x, install PowerShell 7:

```powershell
# Via winget (recommended)
winget install Microsoft.PowerShell

# Or download from
# https://aka.ms/powershell
```

**Restart your terminal** after installation.

### Step 2: Clone the Repository

```powershell
# Clone the repo
git clone https://github.com/shanselman/clawdbot.git
cd clawdbot

# Switch to the implementation branch
git checkout copilot/implement-application-overview
```

### Step 3: Test PowerShell Scripts (Syntax Check)

```powershell
# Test install script can be parsed
Get-Command -Syntax .\scripts\install.ps1

# Test daemon script
Get-Command -Syntax .\scripts\windows-daemon.ps1

# Test helper module
Import-Module .\scripts\ClawdbotHelpers.psm1 -Force

# Verify functions are exported
Get-Command -Module ClawdbotHelpers
```

Expected output: List of functions like `Test-ClawdbotInstalled`, `Get-ClawdbotGatewayStatus`, etc.

### Step 4: Test Install Script (npm method)

**Option A: Full install (installs Clawdbot globally)**

```powershell
# This will actually install Clawdbot
.\scripts\install.ps1
```

**Option B: Review script without installing**

```powershell
# Just read the script to understand what it does
Get-Content .\scripts\install.ps1 | Select-Object -First 50
```

### Step 5: Test Install Script (git method)

```powershell
# Install dependencies
pnpm install

# Build the project
pnpm build

# Test the CLI works
node dist/entry.js --version
```

### Step 6: Test Helper Module Functions

```powershell
# Import the module
Import-Module .\scripts\ClawdbotHelpers.psm1 -Force

# Test functions (these won't modify anything if Clawdbot isn't installed)
Test-ClawdbotInstalled
Get-ClawdbotVersion
Get-ClawdbotGatewayStatus
Get-ClawdbotConfigPath
```

### Step 7: Test Example Scripts

```powershell
# Test backup script (dry run - just view)
Get-Help .\scripts\examples\Backup-ClawdbotConfig.ps1 -Full

# Test health check script
.\scripts\examples\Check-ClawdbotHealth.ps1
```

Expected output: Health check results showing installed components.

### Step 8: Test Daemon Management (Optional - Requires Clawdbot)

**Only if you've installed Clawdbot:**

```powershell
# Install daemon
clawdbot daemon install

# Check status
clawdbot daemon status

# Or use PowerShell script directly
.\scripts\windows-daemon.ps1 -Action status
```

### Step 9: Test GitHub Copilot CLI Integration

```powershell
# Install GitHub CLI if not already installed
winget install GitHub.cli

# Install Copilot extension
gh extension install github/gh-copilot

# Authenticate
gh auth login

# Test Copilot CLI
gh copilot suggest "list all running docker containers"
gh copilot explain "docker ps -a"
```

### Step 10: Test Profile Template

```powershell
# View the example profile
Get-Content .\scripts\ClawdbotProfile.example.ps1

# Test importing it (doesn't modify your profile)
. .\scripts\ClawdbotProfile.example.ps1

# Check if aliases work
Get-Alias clawd-status
Get-Alias clawd-logs
```

---

## Testing on macOS/Linux (Development)

Even if you're not on Windows, you can test the PowerShell scripts since PowerShell 7 is cross-platform.

### Step 1: Install PowerShell 7

**macOS:**
```bash
brew install powershell
```

**Linux (Ubuntu/Debian):**
```bash
wget https://github.com/PowerShell/PowerShell/releases/download/v7.4.1/powershell_7.4.1-1.deb_amd64.deb
sudo dpkg -i powershell_7.4.1-1.deb_amd64.deb
sudo apt-get install -f
```

### Step 2: Clone and Build

```bash
git clone https://github.com/shanselman/clawdbot.git
cd clawdbot
git checkout copilot/implement-application-overview

pnpm install
pnpm build
```

### Step 3: Test PowerShell Scripts (Cross-Platform)

```bash
# Start PowerShell
pwsh

# Now in PowerShell:
```

```powershell
# Test script syntax
Get-Command -Syntax ./scripts/install.ps1

# Import helper module
Import-Module ./scripts/ClawdbotHelpers.psm1 -Force

# Test functions
Get-Command -Module ClawdbotHelpers
```

### Step 4: Test Documentation Links

```bash
# Verify all new docs exist
ls -la docs/platforms/windows*.md
ls -la docs/providers/github-copilot*.md
ls -la skills/github-copilot-cli/SKILL.md

# Check for broken internal links (requires a markdown linter)
find docs -name "*.md" -type f
```

### Step 5: Lint and Format

```bash
# Lint TypeScript (for SDK integration)
pnpm lint

# Build TypeScript
pnpm build

# Run tests
pnpm test
```

### Step 6: Test CI Workflow Locally (Optional)

Use [act](https://github.com/nektos/act) to run GitHub Actions locally:

```bash
# Install act
brew install act  # macOS
# or download from https://github.com/nektos/act

# Run Windows workflow
act -j test-powershell-scripts
```

---

## Verification Checklist

Use this checklist to verify everything works:

### PowerShell Scripts

- [ ] `install.ps1` parses without syntax errors
- [ ] `windows-daemon.ps1` parses without syntax errors
- [ ] `ClawdbotHelpers.psm1` imports successfully
- [ ] All helper functions are exported
- [ ] Example scripts run without errors
- [ ] Profile template loads without errors

### Documentation

- [ ] `docs/platforms/windows-powershell.md` exists and is readable
- [ ] `docs/providers/github-copilot-sdk.md` exists and is readable
- [ ] `docs/platforms/windows.md` references new PowerShell guide
- [ ] `skills/github-copilot-cli/SKILL.md` exists
- [ ] `scripts/README.md` provides clear overview
- [ ] `IMPLEMENTATION_SUMMARY.md` is comprehensive

### Integration

- [ ] Helper module functions work with installed Clawdbot
- [ ] Daemon install/status/start/stop work
- [ ] GitHub CLI + Copilot extension work
- [ ] Profile shortcuts function correctly
- [ ] Backup script creates backups
- [ ] Health check script reports correctly

### CI/CD

- [ ] GitHub Actions workflow validates PowerShell syntax
- [ ] Workflow tests module imports
- [ ] Workflow runs full install pipeline

---

## Troubleshooting

### "Cannot be loaded because running scripts is disabled"

This is PowerShell's execution policy. Fix it:

```powershell
# Check current policy
Get-ExecutionPolicy

# Set to allow local scripts (run as Admin)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### "Module ClawdbotHelpers not found"

Make sure you're using the full path:

```powershell
# Use full path
Import-Module C:\path\to\clawdbot\scripts\ClawdbotHelpers.psm1 -Force
```

### "Command not found: clawdbot"

The CLI isn't installed or not in PATH:

```powershell
# Check npm global bin location
npm config get prefix

# Add to PATH (adjust path as needed)
$env:Path += ";$env:APPDATA\npm"
```

### "Node.js version too old"

You need Node.js 22+:

```powershell
# Check version
node --version

# Install newer version
winget install OpenJS.NodeJS.LTS
```

### "schtasks: Access denied"

Some daemon operations require admin privileges:

```powershell
# Run PowerShell as Administrator
Start-Process pwsh -Verb RunAs
```

---

## Quick Test Script

Here's a one-liner to test everything:

```powershell
# Quick validation script
$tests = @(
    @{ Name = "PowerShell 7+"; Test = { $PSVersionTable.PSVersion.Major -ge 7 } },
    @{ Name = "Install script syntax"; Test = { $null -ne (Get-Command -Syntax ./scripts/install.ps1 -ErrorAction SilentlyContinue) } },
    @{ Name = "Daemon script syntax"; Test = { $null -ne (Get-Command -Syntax ./scripts/windows-daemon.ps1 -ErrorAction SilentlyContinue) } },
    @{ Name = "Helper module"; Test = { Import-Module ./scripts/ClawdbotHelpers.psm1 -Force -ErrorAction SilentlyContinue; $? } },
    @{ Name = "Docs exist"; Test = { (Test-Path docs/platforms/windows-powershell.md) -and (Test-Path docs/providers/github-copilot-sdk.md) } }
)

foreach ($test in $tests) {
    $result = & $test.Test
    $status = if ($result) { "✅" } else { "❌" }
    Write-Host "$status $($test.Name)"
}
```

---

## Next Steps After Testing

Once you've verified everything works:

1. **If on Windows:**
   - Run `clawdbot onboard --install-daemon`
   - Test messaging channels (WhatsApp, Telegram, etc.)
   - Try the GitHub Copilot CLI integration
   - Set up your PowerShell profile with shortcuts

2. **If developing:**
   - Run the full test suite: `pnpm test`
   - Check coverage: `pnpm test:coverage`
   - Lint everything: `pnpm lint`
   - Build docs: `pnpm docs:build`

3. **Submit feedback:**
   - Test on different Windows versions (10, 11)
   - Report any issues or improvements
   - Share automation scripts you create

---

## Developer Testing Workflow

For contributors testing changes:

```powershell
# 1. Clone and checkout
git clone https://github.com/shanselman/clawdbot.git
cd clawdbot
git checkout copilot/implement-application-overview

# 2. Install and build
pnpm install
pnpm build

# 3. Test PowerShell scripts
pwsh
Import-Module ./scripts/ClawdbotHelpers.psm1 -Force
Get-Command -Module ClawdbotHelpers

# 4. Run TypeScript tests
pnpm test

# 5. Test install flow (npm method)
npm install -g .
clawdbot --version

# 6. Test daemon (if on Windows)
clawdbot daemon install
clawdbot daemon status

# 7. Clean up
npm uninstall -g clawdbot
```

---

## Resources

- **Main Docs:** [docs/platforms/windows-powershell.md](docs/platforms/windows-powershell.md)
- **SDK Guide:** [docs/providers/github-copilot-sdk.md](docs/providers/github-copilot-sdk.md)
- **Scripts README:** [scripts/README.md](scripts/README.md)
- **Implementation Summary:** [IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md)

---

## Support

If you encounter issues:

1. Check [Troubleshooting](#troubleshooting) section above
2. Run health check: `.\scripts\examples\Check-ClawdbotHealth.ps1`
3. View logs: `Get-Content "$env:USERPROFILE\.clawd\logs\gateway.log" -Tail 50`
4. Run doctor: `clawdbot doctor`
5. Open an issue on GitHub with details

---

**Happy Testing! 🦞**
