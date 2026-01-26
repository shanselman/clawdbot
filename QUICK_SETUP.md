# Quick Setup Guide for Windows PowerShell 7

## TL;DR - Get Started in 5 Minutes

This is the fastest way to get Clawdbot running on Windows with PowerShell 7.

---

## Prerequisites (1 minute)

1. **Windows 10/11** with admin access
2. **PowerShell 7+** (not Windows PowerShell 5.1)

Check your version:
```powershell
$PSVersionTable.PSVersion
```

If you see 5.x, install PowerShell 7:
```powershell
winget install Microsoft.PowerShell
```

Then **restart your terminal**.

---

## Option 1: Install from npm (Recommended - 3 minutes)

```powershell
# Install Clawdbot globally
iwr -useb https://clawd.bot/install.ps1 | iex

# Run onboarding wizard
clawdbot onboard --install-daemon

# Verify it works
clawdbot --version
clawdbot daemon status
```

Done! Skip to [Verify Installation](#verify-installation).

---

## Option 2: Install from Source (Development - 5 minutes)

```powershell
# Clone the repo
git clone https://github.com/shanselman/clawdbot.git
cd clawdbot
git checkout copilot/implement-application-overview

# Install pnpm if you don't have it
npm install -g pnpm

# Install dependencies and build
pnpm install
pnpm build

# Run from source
pnpm clawdbot --version

# Install daemon
pnpm clawdbot daemon install
```

---

## Verify Installation

```powershell
# Check Clawdbot is installed
clawdbot --version

# Check daemon status
clawdbot daemon status

# Run health check
.\scripts\examples\Check-ClawdbotHealth.ps1
```

You should see:
- ✅ PowerShell 7+
- ✅ Node.js 22+
- ✅ npm
- ✅ Clawdbot CLI
- ✅ Gateway running (if daemon started)

---

## Add GitHub Copilot CLI (Optional - 2 minutes)

```powershell
# Install GitHub CLI
winget install GitHub.cli

# Restart terminal, then install Copilot extension
gh extension install github/gh-copilot

# Authenticate
gh auth login

# Test it
gh copilot suggest "list all docker containers"
```

---

## Setup Your PowerShell Profile (Optional - 2 minutes)

```powershell
# Copy example to your profile
$exampleProfile = Get-Content .\scripts\ClawdbotProfile.example.ps1 -Raw
Add-Content $PROFILE $exampleProfile

# Reload profile
. $PROFILE
```

Now you have shortcuts:
- `clawd` - shortcut for `clawdbot`
- `clawd-status` - check gateway status
- `clawd-logs` - view logs
- `clawd-ask "question"` - ask Clawdbot a question
- `ghcs "command"` - GitHub Copilot suggest
- `ghce "command"` - GitHub Copilot explain

---

## What's Next?

### Configure Channels

```powershell
# Add WhatsApp, Telegram, Discord, etc.
clawdbot onboard
```

Follow the wizard to:
1. Choose messaging channels
2. Connect accounts
3. Set up AI models (Anthropic, OpenAI, GitHub Copilot)
4. Configure agent behavior

### Explore Features

```powershell
# Talk to the agent
clawdbot agent --message "What's the weather in Seattle?"

# Send a message via WhatsApp
clawdbot message send --to +1234567890 --message "Hello!"

# View all channels
clawdbot channels status

# Check logs
clawd-logs -Follow
```

### Automate Tasks

```powershell
# Backup config daily
.\scripts\examples\Backup-ClawdbotConfig.ps1 -Compress

# Schedule it
$action = New-ScheduledTaskAction -Execute 'pwsh' -Argument '-File "C:\clawdbot\scripts\examples\Backup-ClawdbotConfig.ps1" -Compress'
$trigger = New-ScheduledTaskTrigger -Daily -At 2am
Register-ScheduledTask -TaskName "Clawdbot Backup" -Action $action -Trigger $trigger
```

---

## Common Commands Cheat Sheet

```powershell
# Daemon
clawdbot daemon install          # Install auto-start service
clawdbot daemon start            # Start gateway
clawdbot daemon stop             # Stop gateway
clawdbot daemon restart          # Restart gateway
clawdbot daemon status           # Check status
clawdbot daemon uninstall        # Remove service

# Agent
clawdbot agent --message "Hi"    # Talk to agent
clawdbot agent --thinking high   # Verbose reasoning

# Gateway
clawdbot gateway run             # Start manually (foreground)
clawdbot gateway run --port 8080 # Custom port

# Channels
clawdbot channels status         # List all channels
clawdbot channels status --deep  # With probes

# Config
clawdbot config get              # View config
clawdbot config set key=value    # Update config

# Models
clawdbot models list             # Show available models
clawdbot models auth login-github-copilot  # Add Copilot

# Logs
Get-Content "$env:USERPROFILE\.clawd\logs\gateway.log" -Tail 50
Get-Content "$env:USERPROFILE\.clawd\logs\gateway.log" -Tail 20 -Wait

# Health
clawdbot doctor                  # Run diagnostics
.\scripts\examples\Check-ClawdbotHealth.ps1  # Detailed check
```

---

## Troubleshooting

### "clawdbot: command not found"

```powershell
# Check npm bin is in PATH
npm config get prefix
# Should show something like: C:\Users\YourName\AppData\Roaming\npm

# Add to PATH
$npmPath = npm config get prefix
$env:Path += ";$npmPath"

# Restart terminal
```

### Gateway won't start

```powershell
# Check port 18789 isn't in use
Get-NetTCPConnection -LocalPort 18789

# Try different port
clawdbot gateway run --port 8080

# Check logs
Get-Content "$env:USERPROFILE\.clawd\logs\gateway.log" -Tail 50
```

### PowerShell execution policy error

```powershell
# Allow local scripts (run as Admin)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Need help?

```powershell
# Run diagnostics
clawdbot doctor

# Health check
.\scripts\examples\Check-ClawdbotHealth.ps1

# View detailed guide
code .\LOCAL_TESTING.md
```

---

## Full Documentation

- **[Windows PowerShell Guide](docs/platforms/windows-powershell.md)** - Complete reference
- **[GitHub Copilot SDK](docs/providers/github-copilot-sdk.md)** - Advanced integration
- **[Local Testing Guide](LOCAL_TESTING.md)** - Testing procedures
- **[Scripts README](scripts/README.md)** - All scripts overview

---

## What You Get

✅ **Native Windows support** - No WSL2 required  
✅ **Auto-start daemon** - Runs at login via Task Scheduler  
✅ **PowerShell helpers** - Convenient functions and aliases  
✅ **GitHub Copilot CLI** - Command suggestions and explanations  
✅ **Example automation** - Backup and health check scripts  
✅ **Professional docs** - Complete guides with examples  

---

**You're ready! 🦞**

Need more detail? See [LOCAL_TESTING.md](LOCAL_TESTING.md) for comprehensive testing guide.
