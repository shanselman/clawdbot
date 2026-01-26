---
summary: "Complete guide to using Clawdbot with PowerShell 7+ on Windows"
read_when:
  - Using Clawdbot on Windows with PowerShell
  - Setting up Windows daemon with Task Scheduler
  - PowerShell scripts and automation
---

# Windows PowerShell 7+ Guide

This guide covers using Clawdbot on Windows with **PowerShell 7+** (pwsh). While WSL2 is recommended for the full Linux experience, native Windows with PowerShell 7 is fully supported.

## Prerequisites

### PowerShell 7+

Clawdbot's Windows scripts require **PowerShell 7 or later** (pwsh, not Windows PowerShell 5.1).

**Check your version:**
```powershell
$PSVersionTable.PSVersion
```

**Install PowerShell 7:**
```powershell
# Via winget
winget install Microsoft.PowerShell

# Or download from
# https://aka.ms/powershell
```

### Node.js 22+

Clawdbot requires Node.js 22 or later.

**Install via winget:**
```powershell
winget install OpenJS.NodeJS.LTS
```

**Verify installation:**
```powershell
node --version  # Should show v22.x.x or higher
npm --version
```

## Installation

### Quick Install (Recommended)

```powershell
# Install Clawdbot globally via npm
iwr -useb https://clawd.bot/install.ps1 | iex
```

This will:
- Check for Node.js 22+ (install via winget if missing)
- Install Clawdbot globally via npm
- Run health check (`clawdbot doctor`)
- Show next steps

### Install with Daemon

```powershell
iwr -useb https://clawd.bot/install.ps1 | iex -InstallDaemon
```

This also installs the Windows Task Scheduler daemon for auto-start.

### Git Install (Development)

For local development or git-based updates:

```powershell
# Clone and build
git clone https://github.com/clawdbot/clawdbot.git
cd clawdbot

# Install dependencies (prefer pnpm)
pnpm install
pnpm ui:build
pnpm build

# Run from source
pnpm clawdbot onboard
```

Or use the installer:

```powershell
iwr -useb https://clawd.bot/install.ps1 | iex -InstallMethod git -GitDir "C:\clawdbot"
```

## Daemon Management

Clawdbot uses **Windows Task Scheduler** for daemon management on Windows.

### Install Daemon

```powershell
clawdbot daemon install
```

This creates a Task Scheduler task that:
- Runs at user login
- Starts the Gateway on port 18789
- Restarts automatically if it crashes
- Logs to `$env:USERPROFILE\.clawd\logs\gateway.log`

### Check Status

```powershell
clawdbot daemon status
```

### Control Daemon

```powershell
# Start
clawdbot daemon start

# Stop
clawdbot daemon stop

# Restart
clawdbot daemon restart

# Uninstall
clawdbot daemon uninstall
```

### Manual Daemon Script

For advanced control, use the PowerShell daemon script directly:

```powershell
# Status with health check
.\scripts\windows-daemon.ps1 -Action status

# Restart
.\scripts\windows-daemon.ps1 -Action restart

# Custom port
.\scripts\windows-daemon.ps1 -Action install -Port 8080
```

## PowerShell Helper Module

Clawdbot includes a PowerShell module with convenient functions.

### Load the Module

```powershell
Import-Module .\scripts\ClawdbotHelpers.psm1
```

Add to your profile for permanent access:

```powershell
# Add to $PROFILE
Import-Module "C:\path\to\clawdbot\scripts\ClawdbotHelpers.psm1"
```

### Available Functions

```powershell
# Check if installed
Test-ClawdbotInstalled

# Get version
Get-ClawdbotVersion

# Gateway status
Get-ClawdbotGatewayStatus

# Start gateway (foreground)
Start-ClawdbotGateway -Port 18789 -Verbose

# Install daemon
Install-ClawdbotDaemon

# View logs
Show-ClawdbotLogs -Tail 50
Show-ClawdbotLogs -Follow  # Live tail

# Edit config
Edit-ClawdbotConfig -Editor 'code'  # VS Code
Edit-ClawdbotConfig -Editor 'notepad++'

# Quick setup
Initialize-Clawdbot -InstallDaemon
```

### Aliases

```powershell
clawd-status     # Get-ClawdbotGatewayStatus
clawd-logs       # Show-ClawdbotLogs
clawd-config     # Edit-ClawdbotConfig
clawd-init       # Initialize-Clawdbot
```

## GitHub Copilot CLI Integration

Use GitHub Copilot CLI for command suggestions and explanations.

### Setup

```powershell
# Install GitHub CLI
winget install GitHub.cli

# Install Copilot extension
gh extension install github/gh-copilot

# Authenticate
gh auth login
```

### Usage

```powershell
# Get command suggestions
gh copilot suggest "list all running processes using more than 1GB RAM"

# Explain a command
gh copilot explain "Get-Process | Where-Object {$_.WorkingSet -gt 1GB}"
```

### PowerShell Aliases

Add to `$PROFILE`:

```powershell
function ghcs { gh copilot suggest $args }
function ghce { gh copilot explain $args }

# Usage
ghcs "find large files in current directory"
ghce "Get-ChildItem -Recurse | Where-Object {$_.Length -gt 100MB}"
```

See also: [GitHub Copilot CLI skill](/skills/github-copilot-cli)

## Common Operations

### First-Time Setup

```powershell
# 1. Install Clawdbot
iwr -useb https://clawd.bot/install.ps1 | iex

# 2. Run onboarding wizard
clawdbot onboard --install-daemon

# 3. Verify installation
clawdbot --version
clawdbot daemon status
```

### Start Gateway Manually

```powershell
# Foreground (with logs)
clawdbot gateway run --port 18789 --verbose

# Background (via Task Scheduler)
clawdbot daemon start
```

### Send Messages

```powershell
# Send to WhatsApp
clawdbot message send --to +1234567890 --message "Hello from PowerShell"

# Talk to assistant
clawdbot agent --message "What's the weather?" --thinking high
```

### View Logs

```powershell
# Last 50 lines
Get-Content "$env:USERPROFILE\.clawd\logs\gateway.log" -Tail 50

# Live tail
Get-Content "$env:USERPROFILE\.clawd\logs\gateway.log" -Tail 50 -Wait

# With helper
Show-ClawdbotLogs -Follow
```

### Configuration

```powershell
# Edit config
code "$env:USERPROFILE\.clawd\config.json"

# Or use helper
Edit-ClawdbotConfig -Editor code

# View current config
clawdbot config get

# Set values
clawdbot config set agents.defaults.model.primary "anthropic/claude-opus-4.5"
```

## Port Forwarding (Network Access)

To access the Gateway from other machines on your network, use `netsh portproxy`:

```powershell
# Run as Administrator
$GatewayPort = 18789

# Forward Windows port to localhost
netsh interface portproxy add v4tov4 `
  listenaddress=0.0.0.0 `
  listenport=$GatewayPort `
  connectaddress=127.0.0.1 `
  connectport=$GatewayPort

# Allow through firewall
New-NetFirewallRule `
  -DisplayName "Clawdbot Gateway $GatewayPort" `
  -Direction Inbound `
  -Protocol TCP `
  -LocalPort $GatewayPort `
  -Action Allow
```

Remove forwarding:

```powershell
netsh interface portproxy delete v4tov4 listenport=$GatewayPort listenaddress=0.0.0.0
```

## Environment Variables

Common environment variables for Windows:

```powershell
# Config location
$env:CLAWDBOT_STATE_DIR = "C:\clawdbot-state"

# Log level
$env:CLAWDBOT_LOG_LEVEL = "debug"

# Skip channel initialization
$env:CLAWDBOT_SKIP_CHANNELS = "1"

# Profile
$env:CLAWDBOT_PROFILE = "work"
```

Add to `$PROFILE` for persistence:

```powershell
$env:CLAWDBOT_STATE_DIR = "D:\clawdbot"
```

## Troubleshooting

### Command Not Found

```powershell
# Check npm global bin in PATH
npm config get prefix

# Should output something like: C:\Users\YourName\AppData\Roaming\npm
# Ensure this is in your PATH
```

Add to PATH:

```powershell
# Add to user PATH
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$npmPrefix = npm config get prefix
if ($userPath -notlike "*$npmPrefix*") {
    [Environment]::SetEnvironmentVariable('Path', "$userPath;$npmPrefix", 'User')
}

# Restart PowerShell
```

### Task Scheduler Permissions

If `clawdbot daemon install` fails with "access denied":

```powershell
# Run PowerShell as Administrator
Start-Process pwsh -Verb RunAs
```

Then retry:

```powershell
clawdbot daemon install
```

### Gateway Not Starting

```powershell
# Check logs
Show-ClawdbotLogs -Tail 100

# Try manual start
clawdbot gateway run --port 18789 --verbose

# Check port conflicts
Get-NetTCPConnection -LocalPort 18789
```

### Doctor Check

```powershell
clawdbot doctor

# Non-interactive mode
clawdbot doctor --non-interactive
```

## Advanced: Scheduled Tasks

Create custom scheduled tasks for automation:

```powershell
# Example: Daily backup of config
$action = New-ScheduledTaskAction `
  -Execute 'pwsh' `
  -Argument '-Command "Copy-Item $env:USERPROFILE\.clawd\config.json $env:USERPROFILE\.clawd\backups\config-$(Get-Date -Format yyyyMMdd).json"'

$trigger = New-ScheduledTaskTrigger -Daily -At 2am

Register-ScheduledTask `
  -TaskName "Clawdbot Config Backup" `
  -Action $action `
  -Trigger $trigger
```

## Profile Setup

Add to `$PROFILE` for a complete Clawdbot PowerShell environment:

```powershell
# PowerShell profile location
$PROFILE
# Usually: C:\Users\YourName\Documents\PowerShell\Microsoft.PowerShell_profile.ps1

# Add to profile
@"
# Clawdbot helpers
Import-Module "C:\clawdbot\scripts\ClawdbotHelpers.psm1"

# GitHub Copilot CLI shortcuts
function ghcs { gh copilot suggest `$args }
function ghce { gh copilot explain `$args }

# Clawdbot shortcuts
function clawd { clawdbot `$args }
function clawd-start { clawdbot daemon start }
function clawd-stop { clawdbot daemon stop }
"@ | Out-File $PROFILE -Append -Encoding UTF8
```

Reload profile:

```powershell
. $PROFILE
```

## Resources

- [Windows (WSL2) Guide](/platforms/windows) - WSL2 installation
- [GitHub Copilot CLI Skill](/skills/github-copilot-cli) - Copilot integration
- [Daemon Configuration](/gateway/daemon) - Daemon setup
- [Getting Started](/start/getting-started) - General setup guide
- [Updating](/install/updating) - Update instructions

## Notes

- PowerShell 7+ (pwsh) is required; Windows PowerShell 5.1 is not supported
- Task Scheduler runs tasks as the current user with limited privileges
- Logs are written to `$env:USERPROFILE\.clawd\logs\gateway.log`
- Config is stored at `$env:USERPROFILE\.clawd\config.json`
- WSL2 is still recommended for full compatibility, but native Windows works well for most use cases
