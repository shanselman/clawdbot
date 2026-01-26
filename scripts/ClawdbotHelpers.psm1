<#
.SYNOPSIS
    PowerShell helper utilities for Clawdbot
.DESCRIPTION
    Collection of helper functions for managing Clawdbot on Windows with PowerShell 7+
#>

# Color output helpers
function Write-ClawdbotInfo {
    param([string]$Message)
    Write-Host "ℹ️  $Message" -ForegroundColor Cyan
}

function Write-ClawdbotSuccess {
    param([string]$Message)
    Write-Host "✅ $Message" -ForegroundColor Green
}

function Write-ClawdbotWarning {
    param([string]$Message)
    Write-Host "⚠️  $Message" -ForegroundColor Yellow
}

function Write-ClawdbotError {
    param([string]$Message)
    Write-Host "❌ $Message" -ForegroundColor Red
}

# Check if Clawdbot is installed
function Test-ClawdbotInstalled {
    try {
        $null = Get-Command clawdbot -ErrorAction Stop
        return $true
    } catch {
        return $false
    }
}

# Get Clawdbot version
function Get-ClawdbotVersion {
    if (-not (Test-ClawdbotInstalled)) {
        Write-ClawdbotError "Clawdbot is not installed"
        return $null
    }
    
    try {
        $version = & clawdbot --version 2>&1 | Select-Object -First 1
        return $version
    } catch {
        return $null
    }
}

# Check gateway status
function Get-ClawdbotGatewayStatus {
    param(
        [int]$Port = 18789
    )
    
    try {
        $response = Invoke-WebRequest -Uri "http://127.0.0.1:$Port/health" `
            -TimeoutSec 2 `
            -UseBasicParsing `
            -ErrorAction Stop
        
        if ($response.StatusCode -eq 200) {
            return @{
                Running = $true
                Port = $Port
                StatusCode = $response.StatusCode
            }
        }
    } catch {
        return @{
            Running = $false
            Port = $Port
            Error = $_.Exception.Message
        }
    }
}

# Start Clawdbot gateway (foreground)
function Start-ClawdbotGateway {
    param(
        [int]$Port = 18789,
        [string]$Bind = 'loopback',
        [switch]$Verbose
    )
    
    if (-not (Test-ClawdbotInstalled)) {
        Write-ClawdbotError "Clawdbot is not installed"
        return
    }
    
    $args = @('gateway', 'run', '--port', $Port, '--bind', $Bind)
    if ($Verbose) {
        $args += '--verbose'
    }
    
    Write-ClawdbotInfo "Starting gateway on port $Port..."
    & clawdbot @args
}

# Install Clawdbot daemon
function Install-ClawdbotDaemon {
    param(
        [int]$Port = 18789
    )
    
    if (-not (Test-ClawdbotInstalled)) {
        Write-ClawdbotError "Clawdbot is not installed"
        return $false
    }
    
    Write-ClawdbotInfo "Installing Clawdbot daemon..."
    try {
        & clawdbot daemon install
        Write-ClawdbotSuccess "Daemon installed successfully"
        return $true
    } catch {
        Write-ClawdbotError "Failed to install daemon: $_"
        return $false
    }
}

# Get Clawdbot config path
function Get-ClawdbotConfigPath {
    $configPath = "$env:USERPROFILE\.clawd\config.json"
    return $configPath
}

# Open Clawdbot config in editor
function Edit-ClawdbotConfig {
    param(
        [string]$Editor = 'notepad'
    )
    
    $configPath = Get-ClawdbotConfigPath
    
    if (-not (Test-Path $configPath)) {
        Write-ClawdbotWarning "Config file not found: $configPath"
        Write-ClawdbotInfo "Run 'clawdbot onboard' to create configuration"
        return
    }
    
    & $Editor $configPath
}

# Show Clawdbot logs
function Show-ClawdbotLogs {
    param(
        [int]$Tail = 50,
        [switch]$Follow
    )
    
    $logPath = "$env:USERPROFILE\.clawd\logs\gateway.log"
    
    if (-not (Test-Path $logPath)) {
        Write-ClawdbotWarning "Log file not found: $logPath"
        return
    }
    
    if ($Follow) {
        Get-Content $logPath -Tail $Tail -Wait
    } else {
        Get-Content $logPath -Tail $Tail
    }
}

# Quick setup function
function Initialize-Clawdbot {
    [CmdletBinding()]
    param(
        [switch]$InstallDaemon,
        [switch]$SkipOnboarding
    )
    
    Write-Host ""
    Write-Host "🦞 Clawdbot Quick Setup" -ForegroundColor Magenta
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    Write-Host ""
    
    # Check installation
    if (-not (Test-ClawdbotInstalled)) {
        Write-ClawdbotError "Clawdbot is not installed"
        Write-ClawdbotInfo "Install with: iwr -useb https://clawd.bot/install.ps1 | iex"
        return
    }
    
    $version = Get-ClawdbotVersion
    Write-ClawdbotSuccess "Clawdbot installed: $version"
    
    # Run onboarding
    if (-not $SkipOnboarding) {
        Write-Host ""
        Write-ClawdbotInfo "Starting onboarding wizard..."
        if ($InstallDaemon) {
            & clawdbot onboard --install-daemon
        } else {
            & clawdbot onboard
        }
    }
    
    # Install daemon if requested
    if ($InstallDaemon -and $SkipOnboarding) {
        Write-Host ""
        $installed = Install-ClawdbotDaemon
        if (-not $installed) {
            return
        }
    }
    
    Write-Host ""
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    Write-ClawdbotSuccess "Setup complete! 🦞"
    Write-Host ""
    Write-ClawdbotInfo "Next steps:"
    Write-Host "  • Check status: Get-ClawdbotGatewayStatus"
    Write-Host "  • View logs: Show-ClawdbotLogs"
    Write-Host "  • Edit config: Edit-ClawdbotConfig"
    Write-Host ""
}

# Aliases for convenience
Set-Alias -Name clawd-status -Value Get-ClawdbotGatewayStatus
Set-Alias -Name clawd-logs -Value Show-ClawdbotLogs
Set-Alias -Name clawd-config -Value Edit-ClawdbotConfig
Set-Alias -Name clawd-init -Value Initialize-Clawdbot

# Export functions
Export-ModuleMember -Function @(
    'Write-ClawdbotInfo',
    'Write-ClawdbotSuccess',
    'Write-ClawdbotWarning',
    'Write-ClawdbotError',
    'Test-ClawdbotInstalled',
    'Get-ClawdbotVersion',
    'Get-ClawdbotGatewayStatus',
    'Start-ClawdbotGateway',
    'Install-ClawdbotDaemon',
    'Get-ClawdbotConfigPath',
    'Edit-ClawdbotConfig',
    'Show-ClawdbotLogs',
    'Initialize-Clawdbot'
) -Alias @(
    'clawd-status',
    'clawd-logs',
    'clawd-config',
    'clawd-init'
)
