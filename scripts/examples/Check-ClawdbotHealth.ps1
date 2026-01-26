<#
.SYNOPSIS
    System health check and diagnostics for Clawdbot on Windows
.DESCRIPTION
    Performs comprehensive health checks for Clawdbot installation on Windows
.EXAMPLE
    .\Check-ClawdbotHealth.ps1
#>

[CmdletBinding()]
param()

$ErrorActionPreference = 'Continue'

function Write-Info { param([string]$msg) Write-Host "ℹ️  $msg" -ForegroundColor Cyan }
function Write-Success { param([string]$msg) Write-Host "✅ $msg" -ForegroundColor Green }
function Write-Warning { param([string]$msg) Write-Host "⚠️  $msg" -ForegroundColor Yellow }
function Write-ErrorMsg { param([string]$msg) Write-Host "❌ $msg" -ForegroundColor Red }

function Test-Command {
    param([string]$Command)
    try {
        $null = Get-Command $Command -ErrorAction Stop
        return $true
    } catch {
        return $false
    }
}

Write-Host ""
Write-Host "🦞 Clawdbot Health Check" -ForegroundColor Magenta
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
Write-Host ""

$checks = @{
    Passed = 0
    Failed = 0
    Warnings = 0
}

# PowerShell version
Write-Host "PowerShell Version" -ForegroundColor White
if ($PSVersionTable.PSVersion.Major -ge 7) {
    Write-Success "PowerShell $($PSVersionTable.PSVersion) (OK)"
    $checks.Passed++
} else {
    Write-ErrorMsg "PowerShell $($PSVersionTable.PSVersion) (Need 7+)"
    $checks.Failed++
}
Write-Host ""

# Node.js
Write-Host "Node.js" -ForegroundColor White
if (Test-Command node) {
    $nodeVersion = & node --version
    if ($nodeVersion -match 'v(\d+)\.') {
        $major = [int]$matches[1]
        if ($major -ge 22) {
            Write-Success "Node.js $nodeVersion (OK)"
            $checks.Passed++
        } else {
            Write-ErrorMsg "Node.js $nodeVersion (Need v22+)"
            $checks.Failed++
        }
    }
} else {
    Write-ErrorMsg "Node.js not found"
    Write-Info "Install: winget install OpenJS.NodeJS.LTS"
    $checks.Failed++
}
Write-Host ""

# npm
Write-Host "npm" -ForegroundColor White
if (Test-Command npm) {
    $npmVersion = & npm --version
    Write-Success "npm $npmVersion (OK)"
    $checks.Passed++
} else {
    Write-ErrorMsg "npm not found"
    $checks.Failed++
}
Write-Host ""

# Clawdbot
Write-Host "Clawdbot CLI" -ForegroundColor White
if (Test-Command clawdbot) {
    $clawdbotVersion = & clawdbot --version 2>&1 | Select-Object -First 1
    Write-Success "Clawdbot $clawdbotVersion (OK)"
    $checks.Passed++
} else {
    Write-ErrorMsg "Clawdbot not found"
    Write-Info "Install: iwr -useb https://clawd.bot/install.ps1 | iex"
    $checks.Failed++
}
Write-Host ""

# Config file
Write-Host "Configuration" -ForegroundColor White
$configPath = "$env:USERPROFILE\.clawd\config.json"
if (Test-Path $configPath) {
    try {
        $config = Get-Content $configPath | ConvertFrom-Json
        Write-Success "Config file exists ($configPath)"
        $checks.Passed++
    } catch {
        Write-Warning "Config file exists but may be invalid"
        $checks.Warnings++
    }
} else {
    Write-Warning "Config file not found"
    Write-Info "Run: clawdbot onboard"
    $checks.Warnings++
}
Write-Host ""

# Gateway status
Write-Host "Gateway Service" -ForegroundColor White
try {
    $response = Invoke-WebRequest -Uri "http://127.0.0.1:18789/health" `
        -TimeoutSec 2 `
        -UseBasicParsing `
        -ErrorAction Stop
    Write-Success "Gateway is running (port 18789)"
    $checks.Passed++
} catch {
    Write-Warning "Gateway is not responding"
    Write-Info "Start with: clawdbot daemon start"
    $checks.Warnings++
}
Write-Host ""

# Task Scheduler daemon
Write-Host "Task Scheduler Daemon" -ForegroundColor White
try {
    $task = Get-ScheduledTask -TaskName "ClawdbotGateway" -TaskPath "\Clawdbot\" -ErrorAction Stop
    if ($task.State -eq 'Running') {
        Write-Success "Daemon is running"
        $checks.Passed++
    } elseif ($task.State -eq 'Ready') {
        Write-Warning "Daemon is installed but not running"
        Write-Info "Start with: clawdbot daemon start"
        $checks.Warnings++
    } else {
        Write-Warning "Daemon state: $($task.State)"
        $checks.Warnings++
    }
} catch {
    Write-Warning "Daemon not installed"
    Write-Info "Install with: clawdbot daemon install"
    $checks.Warnings++
}
Write-Host ""

# GitHub CLI (optional)
Write-Host "GitHub CLI (Optional)" -ForegroundColor White
if (Test-Command gh) {
    $ghVersion = & gh --version 2>&1 | Select-Object -First 1
    Write-Success "GitHub CLI installed ($ghVersion)"
    
    # Check Copilot extension
    $extensions = & gh extension list 2>&1
    if ($extensions -like "*github/gh-copilot*") {
        Write-Success "Copilot extension installed"
    } else {
        Write-Info "Copilot extension not installed"
        Write-Info "Install: gh extension install github/gh-copilot"
    }
    $checks.Passed++
} else {
    Write-Info "GitHub CLI not found (optional)"
    Write-Info "Install: winget install GitHub.cli"
}
Write-Host ""

# Disk space
Write-Host "Disk Space" -ForegroundColor White
$drive = (Get-Item $env:USERPROFILE).PSDrive
$freeSpace = [math]::Round($drive.Free / 1GB, 2)
if ($freeSpace -gt 5) {
    Write-Success "Free space: $freeSpace GB (OK)"
    $checks.Passed++
} elseif ($freeSpace -gt 1) {
    Write-Warning "Free space: $freeSpace GB (Low)"
    $checks.Warnings++
} else {
    Write-ErrorMsg "Free space: $freeSpace GB (Critical)"
    $checks.Failed++
}
Write-Host ""

# Summary
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
Write-Host "Summary" -ForegroundColor Magenta
Write-Host "  Passed: $($checks.Passed)" -ForegroundColor Green
if ($checks.Warnings -gt 0) {
    Write-Host "  Warnings: $($checks.Warnings)" -ForegroundColor Yellow
}
if ($checks.Failed -gt 0) {
    Write-Host "  Failed: $($checks.Failed)" -ForegroundColor Red
}
Write-Host ""

if ($checks.Failed -eq 0 -and $checks.Warnings -eq 0) {
    Write-Success "All checks passed! Clawdbot is ready to use. 🦞"
} elseif ($checks.Failed -eq 0) {
    Write-Warning "Some optional checks have warnings. Review above for details."
} else {
    Write-ErrorMsg "Some critical checks failed. Please address the issues above."
    exit 1
}

Write-Host ""
