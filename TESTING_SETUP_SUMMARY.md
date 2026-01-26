# How to Test Locally and Setup - Summary

## Quick Answer

**Want to test on Windows?** → See [QUICK_SETUP.md](QUICK_SETUP.md) (5 minutes)

**Want detailed testing steps?** → See [LOCAL_TESTING.md](LOCAL_TESTING.md) (comprehensive)

**Want to understand what was built?** → See [IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md)

---

## Three Ways to Get Started

### 1. Fastest Way (Windows - 3 minutes)

```powershell
# Install PowerShell 7 if needed
winget install Microsoft.PowerShell

# Restart terminal, then install Clawdbot
iwr -useb https://clawd.bot/install.ps1 | iex

# Run onboarding
clawdbot onboard --install-daemon
```

✅ Done! [Full guide →](QUICK_SETUP.md)

### 2. Development Testing (Any OS - 5 minutes)

```bash
# Clone and build
git clone https://github.com/shanselman/clawdbot.git
cd clawdbot
git checkout copilot/implement-application-overview

pnpm install
pnpm build

# Test PowerShell scripts (requires PowerShell 7)
pwsh
Import-Module ./scripts/ClawdbotHelpers.psm1 -Force
Get-Command -Module ClawdbotHelpers
```

✅ Done! [Full guide →](LOCAL_TESTING.md)

### 3. Just Testing Scripts (No Install - 2 minutes)

```powershell
# Clone repo
git clone https://github.com/shanselman/clawdbot.git
cd clawdbot
git checkout copilot/implement-application-overview

# Test PowerShell syntax
Get-Command -Syntax ./scripts/install.ps1
Get-Command -Syntax ./scripts/windows-daemon.ps1

# Import helper module
Import-Module ./scripts/ClawdbotHelpers.psm1 -Force

# Check functions
Get-Command -Module ClawdbotHelpers

# Run health check (won't modify anything)
./scripts/examples/Check-ClawdbotHealth.ps1
```

✅ Done! [Full guide →](LOCAL_TESTING.md#step-3-test-powershell-scripts-syntax-check)

---

## What You're Testing

This branch adds:

### 🪟 Windows PowerShell 7+ Support
- Native Windows installation (no WSL2 required)
- Task Scheduler daemon for auto-start
- PowerShell helper module with utilities
- Example automation scripts

### 🤖 GitHub Copilot Integration
- CLI skill for command suggestions
- SDK foundation for agentic workflows
- PowerShell-specific examples

### 📚 Documentation
- Complete Windows PowerShell guide
- GitHub Copilot SDK guide
- Testing and setup guides

---

## Verification Checklist

Quick checklist to ensure everything works:

- [ ] PowerShell 7+ installed (`$PSVersionTable.PSVersion`)
- [ ] Scripts parse without errors
- [ ] Helper module imports successfully
- [ ] Example scripts run
- [ ] Documentation is readable
- [ ] (Optional) Full install works
- [ ] (Optional) Daemon installs and starts
- [ ] (Optional) GitHub Copilot CLI works

---

## Key Files to Test

### PowerShell Scripts
- `scripts/install.ps1` - Installation script
- `scripts/windows-daemon.ps1` - Daemon management
- `scripts/ClawdbotHelpers.psm1` - Helper functions
- `scripts/ClawdbotProfile.example.ps1` - Profile template
- `scripts/examples/Backup-ClawdbotConfig.ps1` - Backup automation
- `scripts/examples/Check-ClawdbotHealth.ps1` - Health diagnostics

### Documentation
- `docs/platforms/windows-powershell.md` - Windows guide
- `docs/providers/github-copilot-sdk.md` - SDK guide
- `skills/github-copilot-cli/SKILL.md` - CLI skill
- `LOCAL_TESTING.md` - Testing guide (this helps you!)
- `QUICK_SETUP.md` - Fast setup guide

### TypeScript
- `src/providers/github-copilot-sdk.ts` - SDK integration
- `src/daemon/schtasks.ts` - Existing Task Scheduler (no changes)

---

## Common Testing Scenarios

### Scenario 1: "I'm a Windows user, I want to use Clawdbot"

→ Follow [QUICK_SETUP.md](QUICK_SETUP.md)

Install globally via npm method, run onboarding, start using it.

### Scenario 2: "I'm developing, need to test PowerShell scripts"

→ Follow [LOCAL_TESTING.md](LOCAL_TESTING.md)

Clone repo, install PowerShell 7, test script syntax and imports.

### Scenario 3: "I want to test GitHub Copilot integration"

→ See [GitHub Copilot CLI section](LOCAL_TESTING.md#step-9-test-github-copilot-cli-integration)

Install GitHub CLI + Copilot extension, test suggestions.

### Scenario 4: "I'm on macOS/Linux, can I test?"

→ Yes! See [Testing on macOS/Linux](LOCAL_TESTING.md#testing-on-macoslinux-development)

Install PowerShell 7 (cross-platform), test scripts, build TypeScript.

### Scenario 5: "I just want to verify docs are good"

→ Read through:
- `docs/platforms/windows-powershell.md`
- `docs/providers/github-copilot-sdk.md`

Check for clarity, completeness, broken links.

---

## Troubleshooting

### Can't run PowerShell scripts?

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Module won't import?

```powershell
# Use full path
Import-Module C:\path\to\clawdbot\scripts\ClawdbotHelpers.psm1 -Force
```

### Clawdbot command not found?

```powershell
# Check PATH
npm config get prefix
$env:Path += ";$env:APPDATA\npm"
```

More troubleshooting → [LOCAL_TESTING.md#troubleshooting](LOCAL_TESTING.md#troubleshooting)

---

## Testing Environment Matrix

| Platform | PowerShell Scripts | Full Install | Daemon | Notes |
|----------|-------------------|--------------|--------|-------|
| **Windows 10/11** | ✅ | ✅ | ✅ | Primary target |
| **macOS** | ✅ | ✅ | ⚠️ | Uses launchd, not Task Scheduler |
| **Linux** | ✅ | ✅ | ⚠️ | Uses systemd, not Task Scheduler |
| **WSL2** | ✅ | ✅ | ⚠️ | Uses systemd inside WSL |

✅ = Fully supported  
⚠️ = Works but uses different daemon system

---

## Next Steps After Testing

### If everything works:
1. ✅ Mark verification checklist complete
2. ✅ Try real-world scenarios (send messages, use Copilot)
3. ✅ Provide feedback or report issues

### If you find issues:
1. 🔍 Check [Troubleshooting](LOCAL_TESTING.md#troubleshooting)
2. 🔍 Run health check: `./scripts/examples/Check-ClawdbotHealth.ps1`
3. 🔍 Check logs: `Get-Content "$env:USERPROFILE\.clawd\logs\gateway.log" -Tail 50`
4. 🐛 Report issue with details

---

## Documentation Map

```
clawdbot/
├── QUICK_SETUP.md              ← Start here (fast setup)
├── LOCAL_TESTING.md            ← Testing guide (detailed)
├── IMPLEMENTATION_SUMMARY.md   ← What was built
├── scripts/
│   ├── README.md               ← Scripts overview
│   ├── install.ps1             ← Windows installer
│   ├── windows-daemon.ps1      ← Daemon management
│   ├── ClawdbotHelpers.psm1    ← Helper functions
│   ├── ClawdbotProfile.example.ps1  ← Profile template
│   └── examples/
│       ├── Backup-ClawdbotConfig.ps1    ← Backup script
│       └── Check-ClawdbotHealth.ps1     ← Health check
├── docs/
│   ├── platforms/
│   │   ├── windows-powershell.md        ← Windows guide
│   │   └── windows.md                   ← Updated Windows doc
│   └── providers/
│       ├── github-copilot.md            ← Copilot provider
│       └── github-copilot-sdk.md        ← Copilot SDK
├── skills/
│   └── github-copilot-cli/
│       └── SKILL.md                     ← Copilot CLI skill
└── src/
    └── providers/
        └── github-copilot-sdk.ts        ← SDK integration
```

---

## Support Resources

- 📘 **Quick Setup**: [QUICK_SETUP.md](QUICK_SETUP.md)
- 🔬 **Testing Guide**: [LOCAL_TESTING.md](LOCAL_TESTING.md)
- 📊 **Implementation**: [IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md)
- 📖 **Scripts**: [scripts/README.md](scripts/README.md)
- 🪟 **Windows Guide**: [docs/platforms/windows-powershell.md](docs/platforms/windows-powershell.md)
- 🤖 **Copilot SDK**: [docs/providers/github-copilot-sdk.md](docs/providers/github-copilot-sdk.md)

---

## One-Liner Health Check

Want to quickly verify everything?

```powershell
./scripts/examples/Check-ClawdbotHealth.ps1
```

Shows status of:
- PowerShell version
- Node.js version
- Clawdbot installation
- Gateway status
- Daemon status
- Optional components

---

**Ready to test? Pick a guide above and start! 🦞**
