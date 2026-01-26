# Example PowerShell profile configuration for Clawdbot users
# Copy relevant sections to your $PROFILE

# ═══════════════════════════════════════════════════════════════
# Clawdbot PowerShell Profile Configuration
# ═══════════════════════════════════════════════════════════════

# Import Clawdbot helpers (update path to your installation)
$ClawdbotHelpersPath = "$env:USERPROFILE\clawdbot\scripts\ClawdbotHelpers.psm1"
if (Test-Path $ClawdbotHelpersPath) {
    Import-Module $ClawdbotHelpersPath
    Write-Host "✅ Clawdbot helpers loaded" -ForegroundColor Green
}

# ─────────────────────────────────────────────────────────────────
# GitHub Copilot CLI Shortcuts
# ─────────────────────────────────────────────────────────────────

function ghcs {
    <#
    .SYNOPSIS
        Shortcut for 'gh copilot suggest'
    .EXAMPLE
        ghcs "list all docker containers"
    #>
    gh copilot suggest $args
}

function ghce {
    <#
    .SYNOPSIS
        Shortcut for 'gh copilot explain'
    .EXAMPLE
        ghce "docker ps -a"
    #>
    gh copilot explain $args
}

# ─────────────────────────────────────────────────────────────────
# Clawdbot Shortcuts
# ─────────────────────────────────────────────────────────────────

function clawd {
    <#
    .SYNOPSIS
        Shortcut for 'clawdbot'
    .EXAMPLE
        clawd --version
        clawd agent --message "Hello"
    #>
    clawdbot $args
}

function clawd-start {
    <#
    .SYNOPSIS
        Start Clawdbot gateway daemon
    #>
    clawdbot daemon start
}

function clawd-stop {
    <#
    .SYNOPSIS
        Stop Clawdbot gateway daemon
    #>
    clawdbot daemon stop
}

function clawd-restart {
    <#
    .SYNOPSIS
        Restart Clawdbot gateway daemon
    #>
    clawdbot daemon restart
}

function clawd-tail {
    <#
    .SYNOPSIS
        Tail Clawdbot logs
    .PARAMETER Lines
        Number of lines to show (default: 50)
    .PARAMETER Follow
        Follow log output
    #>
    param(
        [int]$Lines = 50,
        [switch]$Follow
    )
    
    $logPath = "$env:USERPROFILE\.clawd\logs\gateway.log"
    if (Test-Path $logPath) {
        if ($Follow) {
            Get-Content $logPath -Tail $Lines -Wait
        } else {
            Get-Content $logPath -Tail $Lines
        }
    } else {
        Write-Host "Log file not found: $logPath" -ForegroundColor Yellow
    }
}

function clawd-ask {
    <#
    .SYNOPSIS
        Ask Clawdbot a question
    .EXAMPLE
        clawd-ask "What's the weather in Seattle?"
    #>
    param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Question
    )
    
    clawdbot agent --message $Question --thinking high
}

# ─────────────────────────────────────────────────────────────────
# Clawdbot Message Shortcuts
# ─────────────────────────────────────────────────────────────────

function clawd-send {
    <#
    .SYNOPSIS
        Send a message via Clawdbot
    .EXAMPLE
        clawd-send -To "+1234567890" -Message "Hello from PowerShell!"
    #>
    param(
        [Parameter(Mandatory)]
        [string]$To,
        
        [Parameter(Mandatory)]
        [string]$Message
    )
    
    clawdbot message send --to $To --message $Message
}

# ─────────────────────────────────────────────────────────────────
# Prompt Customization
# ─────────────────────────────────────────────────────────────────

function prompt {
    $status = Get-ClawdbotGatewayStatus -ErrorAction SilentlyContinue
    $indicator = if ($status -and $status.Running) { 
        "🦞" 
    } else { 
        "" 
    }
    
    $location = $($executionContext.SessionState.Path.CurrentLocation)
    $promptString = "$indicator PS $location> "
    
    if ($null -ne $host.UI.RawUI) {
        $host.UI.RawUI.WindowTitle = "PowerShell - $location"
    }
    
    $promptString
}

# ─────────────────────────────────────────────────────────────────
# Auto-completion (future enhancement)
# ─────────────────────────────────────────────────────────────────

# TODO: Add tab completion for clawdbot commands
# Register-ArgumentCompleter -CommandName clawdbot -ScriptBlock { ... }

# ─────────────────────────────────────────────────────────────────
# Environment Variables
# ─────────────────────────────────────────────────────────────────

# Set custom config location (uncomment if needed)
# $env:CLAWDBOT_STATE_DIR = "D:\clawdbot-state"

# Set log level (uncomment if needed)
# $env:CLAWDBOT_LOG_LEVEL = "debug"

# ─────────────────────────────────────────────────────────────────
# Startup Message
# ─────────────────────────────────────────────────────────────────

Write-Host ""
Write-Host "🦞 Clawdbot PowerShell Environment" -ForegroundColor Magenta
Write-Host "─────────────────────────────────────────────────────" -ForegroundColor DarkGray

if (Get-Command clawdbot -ErrorAction SilentlyContinue) {
    $version = & clawdbot --version 2>$null | Select-Object -First 1
    Write-Host "  Version: $version" -ForegroundColor Cyan
    
    $status = Get-ClawdbotGatewayStatus -ErrorAction SilentlyContinue
    if ($status -and $status.Running) {
        Write-Host "  Gateway: Running on port $($status.Port)" -ForegroundColor Green
    } else {
        Write-Host "  Gateway: Not running" -ForegroundColor Yellow
        Write-Host "  Start with: clawd-start" -ForegroundColor Gray
    }
} else {
    Write-Host "  Clawdbot not found in PATH" -ForegroundColor Yellow
    Write-Host "  Install: iwr -useb https://clawd.bot/install.ps1 | iex" -ForegroundColor Gray
}

Write-Host ""
Write-Host "  Type 'clawd-ask \"your question\"' to start" -ForegroundColor Gray
Write-Host "  Type 'ghcs \"command description\"' for Copilot suggestions" -ForegroundColor Gray
Write-Host ""

# ═══════════════════════════════════════════════════════════════
# End Clawdbot Configuration
# ═══════════════════════════════════════════════════════════════
