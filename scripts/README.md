# Windows PowerShell 7+ Implementation

This directory contains the complete Windows PowerShell 7+ implementation for Clawdbot, including installation scripts, daemon management, helper utilities, and example automation.

## 📁 Files

### Installation & Setup

- **`install.ps1`** - Main installation script for Windows
  - Installs Node.js 22+ via winget if needed
  - Supports npm or git installation methods
  - Runs health checks and optionally installs daemon
  - Usage: `iwr -useb https://clawd.bot/install.ps1 | iex`

- **`windows-daemon.ps1`** - Task Scheduler daemon management
  - Install, uninstall, start, stop, restart, status
  - Creates scheduled tasks for auto-start at login
  - Manages log files and health checks
  - Usage: `.\windows-daemon.ps1 -Action status`

- **`ClawdbotHelpers.psm1`** - PowerShell helper module
  - Convenient functions for common operations
  - Gateway status checks, log viewing, config editing
  - Import in profile for persistent access
  - Usage: `Import-Module .\ClawdbotHelpers.psm1`

- **`ClawdbotProfile.example.ps1`** - Example PowerShell profile
  - Ready-to-use profile configuration
  - Includes shortcuts, aliases, and prompt customization
  - GitHub Copilot CLI integration
  - Copy sections to your `$PROFILE`

### Example Scripts

Located in `scripts/examples/`:

- **`Backup-ClawdbotConfig.ps1`** - Automated config backup
  - Creates timestamped backups of config and auth profiles
  - Supports ZIP compression
  - Shows recent backup history
  - Can be run manually or via scheduled task

- **`Check-ClawdbotHealth.ps1`** - System diagnostics
  - Comprehensive health checks
  - Verifies PowerShell 7+, Node.js 22+, npm, Clawdbot CLI
  - Checks gateway status and daemon
  - Reports disk space and optional components

## 🚀 Quick Start

### 1. Install PowerShell 7+

```powershell
winget install Microsoft.PowerShell
```

### 2. Install Clawdbot

```powershell
iwr -useb https://clawd.bot/install.ps1 | iex
```

### 3. Run Onboarding

```powershell
clawdbot onboard --install-daemon
```

### 4. Verify Installation

```powershell
.\scripts\examples\Check-ClawdbotHealth.ps1
```

## 📖 Documentation

Comprehensive guides available in `docs/platforms/`:

- **[Windows PowerShell Guide](../docs/platforms/windows-powershell.md)** - Complete setup and usage guide
- **[Windows (WSL2)](../docs/platforms/windows.md)** - WSL2 installation alternative
- **[GitHub Copilot SDK](../docs/providers/github-copilot-sdk.md)** - Advanced Copilot integration

## 🛠 Usage Examples

### Daemon Management

```powershell
# Install daemon
clawdbot daemon install

# Check status
clawdbot daemon status

# Start/stop/restart
clawdbot daemon start
clawdbot daemon stop
clawdbot daemon restart
```

### Helper Functions

```powershell
# Import helpers
Import-Module .\scripts\ClawdbotHelpers.psm1

# Quick status
Get-ClawdbotGatewayStatus

# View logs
Show-ClawdbotLogs -Follow

# Edit config
Edit-ClawdbotConfig -Editor code
```

### GitHub Copilot CLI

```powershell
# Install GitHub CLI + Copilot extension
winget install GitHub.cli
gh extension install github/gh-copilot

# Get command suggestions
gh copilot suggest "list all running docker containers"

# Explain a command
gh copilot explain "Get-Process | Where-Object {$_.WorkingSet -gt 1GB}"
```

### Automation Examples

```powershell
# Backup config
.\scripts\examples\Backup-ClawdbotConfig.ps1 -Compress

# Health check
.\scripts\examples\Check-ClawdbotHealth.ps1

# Schedule daily backup
$action = New-ScheduledTaskAction -Execute 'pwsh' `
  -Argument '-File "C:\clawdbot\scripts\examples\Backup-ClawdbotConfig.ps1" -Compress'
$trigger = New-ScheduledTaskTrigger -Daily -At 2am
Register-ScheduledTask -TaskName "Clawdbot Daily Backup" `
  -Action $action -Trigger $trigger
```

## 🧪 Testing

A GitHub Actions workflow is included for automated testing on Windows:

- **`.github/workflows/windows-powershell.yml`**
  - Tests PowerShell script syntax
  - Validates helper module exports
  - Checks daemon script parsing
  - Verifies documentation
  - Runs on every push to Windows-related files

## 🔧 Architecture

```
┌─────────────────────────────────────────────┐
│   Windows PowerShell 7+                      │
│   • install.ps1 (Installation)               │
│   • windows-daemon.ps1 (Service mgmt)        │
│   • ClawdbotHelpers.psm1 (Utilities)         │
└────────────────┬────────────────────────────┘
                 │
                 ▼
         ┌───────────────────┐
         │  Windows Task      │
         │  Scheduler         │
         │  (Auto-start)      │
         └────────┬──────────┘
                  │
                  ▼
         ┌───────────────────┐
         │  Clawdbot Gateway │
         │  (Node.js)         │
         │  Port: 18789       │
         └───────────────────┘
```

## 📝 Key Features

### ✅ Native Windows Support
- No WSL2 required (though still supported)
- Full PowerShell 7+ integration
- Windows Task Scheduler daemon
- Native path handling

### ✅ GitHub Copilot Integration
- **CLI Tool** - Command suggestions and explanations
- **SDK Support** - Programmatic agent integration (foundation)
- **Model Provider** - Use Copilot models for chat

### ✅ Helper Functions
- Gateway status checks
- Log viewing and tailing
- Config editing
- Quick setup

### ✅ Automation Examples
- Config backup scripts
- Health check diagnostics
- Scheduled tasks
- Profile customization

## 🔐 Security Notes

- Task Scheduler runs tasks as the current user
- No admin privileges required for standard operation
- Daemon install may require admin for first-time setup
- Auth profiles stored in `$env:USERPROFILE\.clawd\`

## 🐛 Troubleshooting

### Command Not Found

```powershell
# Check npm global bin
npm config get prefix

# Add to PATH
$npmPrefix = npm config get prefix
$env:Path += ";$npmPrefix"
```

### Permission Errors

```powershell
# Run PowerShell as Administrator
Start-Process pwsh -Verb RunAs
```

### Gateway Not Starting

```powershell
# View logs
Get-Content "$env:USERPROFILE\.clawd\logs\gateway.log" -Tail 50

# Manual start
clawdbot gateway run --port 18789 --verbose
```

### Health Check

```powershell
# Run diagnostics
.\scripts\examples\Check-ClawdbotHealth.ps1

# Or use built-in doctor
clawdbot doctor
```

## 📚 Additional Resources

- [Clawdbot Website](https://clawdbot.com)
- [Documentation](https://docs.clawd.bot)
- [Getting Started](https://docs.clawd.bot/start/getting-started)
- [GitHub Repository](https://github.com/clawdbot/clawdbot)
- [Discord Community](https://discord.gg/clawd)

## 🤝 Contributing

Contributions welcome! When adding Windows PowerShell scripts:

1. Use PowerShell 7+ syntax (not Windows PowerShell 5.1)
2. Include proper parameter validation and help
3. Add color output for better UX
4. Test on Windows 11 and Windows 10
5. Update documentation
6. Add to CI workflow if needed

## 📄 License

MIT License - see [LICENSE](../LICENSE) for details

---

**Made with 🦞 for Windows users**
