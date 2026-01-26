<#
.SYNOPSIS
    Windows Task Scheduler daemon management for Clawdbot Gateway
.DESCRIPTION
    Install, uninstall, and manage Clawdbot Gateway as a Windows Task Scheduler task
.PARAMETER Action
    Action to perform: install, uninstall, status, start, stop, restart
.PARAMETER Port
    Gateway port (default: 18789)
.PARAMETER LogFile
    Path to log file (default: $env:USERPROFILE\.clawd\logs\gateway.log)
.EXAMPLE
    ./windows-daemon.ps1 -Action install
.EXAMPLE
    ./windows-daemon.ps1 -Action status
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateSet('install', 'uninstall', 'status', 'start', 'stop', 'restart')]
    [string]$Action,

    [Parameter()]
    [int]$Port = 18789,

    [Parameter()]
    [string]$LogFile = "$env:USERPROFILE\.clawd\logs\gateway.log"
)

$ErrorActionPreference = 'Stop'
$TaskName = "ClawdbotGateway"
$TaskPath = "\Clawdbot\"

function Write-Info { param([string]$msg) Write-Host "ℹ️  $msg" -ForegroundColor Cyan }
function Write-Success { param([string]$msg) Write-Host "✅ $msg" -ForegroundColor Green }
function Write-Warning { param([string]$msg) Write-Host "⚠️  $msg" -ForegroundColor Yellow }
function Write-ErrorMsg { param([string]$msg) Write-Host "❌ $msg" -ForegroundColor Red }

function Get-ClawdbotPath {
    try {
        $clawdbotCmd = Get-Command clawdbot -ErrorAction Stop
        return $clawdbotCmd.Source
    } catch {
        # Try common npm global locations
        $npmPrefix = & npm config get prefix 2>$null
        if ($npmPrefix) {
            $possiblePaths = @(
                "$npmPrefix\clawdbot.cmd",
                "$npmPrefix\clawdbot.ps1",
                "$npmPrefix\node_modules\.bin\clawdbot.cmd"
            )
            foreach ($path in $possiblePaths) {
                if (Test-Path $path) {
                    return $path
                }
            }
        }
        
        # Try user local bin (for git installs)
        $localBin = "$env:USERPROFILE\.local\bin\clawdbot.ps1"
        if (Test-Path $localBin) {
            return $localBin
        }
        
        throw "Could not find clawdbot executable"
    }
}

function Get-TaskStatus {
    try {
        $task = Get-ScheduledTask -TaskName $TaskName -TaskPath $TaskPath -ErrorAction Stop
        $info = Get-ScheduledTaskInfo -TaskName $TaskName -TaskPath $TaskPath -ErrorAction Stop
        
        return @{
            Exists = $true
            State = $task.State
            Enabled = $task.Settings.Enabled
            LastRunTime = $info.LastRunTime
            LastTaskResult = $info.LastTaskResult
            NextRunTime = $info.NextRunTime
        }
    } catch {
        return @{ Exists = $false }
    }
}

function Install-GatewayDaemon {
    Write-Info "Installing Clawdbot Gateway as Windows Task Scheduler task..."
    
    # Verify clawdbot is installed
    try {
        $clawdbotPath = Get-ClawdbotPath
        Write-Success "Found clawdbot: $clawdbotPath"
    } catch {
        Write-ErrorMsg "Clawdbot is not installed or not in PATH"
        Write-Info "Install clawdbot first: iwr -useb https://clawd.bot/install.ps1 | iex"
        exit 1
    }
    
    # Create log directory
    $logDir = Split-Path -Parent $LogFile
    if (-not (Test-Path $logDir)) {
        New-Item -ItemType Directory -Path $logDir -Force | Out-Null
        Write-Info "Created log directory: $logDir"
    }
    
    # Check if task already exists
    $status = Get-TaskStatus
    if ($status.Exists) {
        Write-Warning "Task already exists. Uninstalling first..."
        Unregister-ScheduledTask -TaskName $TaskName -TaskPath $TaskPath -Confirm:$false
    }
    
    # Create the task action
    $pwshPath = (Get-Command pwsh).Source
    $actionArgs = "-NoProfile -WindowStyle Hidden -Command `"& { clawdbot gateway run --port $Port --bind loopback *>> '$LogFile' 2>&1 }`""
    
    $action = New-ScheduledTaskAction `
        -Execute $pwshPath `
        -Argument $actionArgs
    
    # Create trigger (at logon)
    $trigger = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
    
    # Create settings
    $settings = New-ScheduledTaskSettingsSet `
        -AllowStartIfOnBatteries `
        -DontStopIfGoingOnBatteries `
        -StartWhenAvailable `
        -RestartCount 3 `
        -RestartInterval (New-TimeSpan -Minutes 1) `
        -ExecutionTimeLimit (New-TimeSpan -Days 365)
    
    # Create principal (run as current user)
    $principal = New-ScheduledTaskPrincipal `
        -UserId $env:USERNAME `
        -LogonType S4U `
        -RunLevel Limited
    
    # Register the task
    $task = Register-ScheduledTask `
        -TaskName $TaskName `
        -TaskPath $TaskPath `
        -Action $action `
        -Trigger $trigger `
        -Settings $settings `
        -Principal $principal `
        -Description "Clawdbot Gateway - Personal AI Assistant control plane"
    
    Write-Success "Task registered successfully"
    
    # Start the task
    Write-Info "Starting gateway..."
    Start-ScheduledTask -TaskName $TaskName -TaskPath $TaskPath
    
    Start-Sleep -Seconds 2
    
    $newStatus = Get-TaskStatus
    if ($newStatus.State -eq 'Running') {
        Write-Success "Gateway is running"
    } else {
        Write-Warning "Gateway state: $($newStatus.State)"
    }
    
    Write-Host ""
    Write-Info "Gateway will start automatically at login"
    Write-Info "Log file: $LogFile"
    Write-Info "Port: $Port"
    Write-Host ""
    Write-Info "Check status: ./windows-daemon.ps1 -Action status"
    Write-Info "View logs: Get-Content '$LogFile' -Tail 50 -Wait"
}

function Uninstall-GatewayDaemon {
    Write-Info "Uninstalling Clawdbot Gateway task..."
    
    $status = Get-TaskStatus
    if (-not $status.Exists) {
        Write-Warning "Task not found"
        return
    }
    
    # Stop if running
    if ($status.State -eq 'Running') {
        Write-Info "Stopping task..."
        Stop-ScheduledTask -TaskName $TaskName -TaskPath $TaskPath -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 1
    }
    
    # Unregister
    Unregister-ScheduledTask -TaskName $TaskName -TaskPath $TaskPath -Confirm:$false
    Write-Success "Task uninstalled successfully"
}

function Show-TaskStatus {
    $status = Get-TaskStatus
    
    Write-Host ""
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    Write-Host "Clawdbot Gateway Status" -ForegroundColor Magenta
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    Write-Host ""
    
    if (-not $status.Exists) {
        Write-Warning "Task not installed"
        Write-Info "Install with: ./windows-daemon.ps1 -Action install"
        return
    }
    
    Write-Host "Task Name       : $TaskName"
    Write-Host "Task Path       : $TaskPath"
    Write-Host "State           : $($status.State)" -ForegroundColor $(
        if ($status.State -eq 'Running') { 'Green' }
        elseif ($status.State -eq 'Ready') { 'Yellow' }
        else { 'Red' }
    )
    Write-Host "Enabled         : $($status.Enabled)"
    Write-Host "Last Run        : $($status.LastRunTime)"
    Write-Host "Last Result     : $($status.LastTaskResult)"
    Write-Host "Next Run        : $($status.NextRunTime)"
    Write-Host ""
    
    # Check if gateway is responding
    Write-Info "Checking gateway health..."
    try {
        $response = Invoke-WebRequest -Uri "http://127.0.0.1:$Port/health" -TimeoutSec 2 -UseBasicParsing -ErrorAction Stop
        if ($response.StatusCode -eq 200) {
            Write-Success "Gateway is responding on port $Port"
        }
    } catch {
        Write-Warning "Gateway is not responding on port $Port"
    }
    
    Write-Host ""
    Write-Info "Log file: $LogFile"
    if (Test-Path $LogFile) {
        Write-Info "Recent logs (last 10 lines):"
        Write-Host ""
        Get-Content $LogFile -Tail 10 | ForEach-Object { Write-Host "  $_" -ForegroundColor Gray }
    }
    Write-Host ""
}

function Start-GatewayTask {
    Write-Info "Starting gateway..."
    
    $status = Get-TaskStatus
    if (-not $status.Exists) {
        Write-ErrorMsg "Task not installed. Install first with -Action install"
        exit 1
    }
    
    if ($status.State -eq 'Running') {
        Write-Warning "Gateway is already running"
        return
    }
    
    Start-ScheduledTask -TaskName $TaskName -TaskPath $TaskPath
    Start-Sleep -Seconds 2
    
    $newStatus = Get-TaskStatus
    if ($newStatus.State -eq 'Running') {
        Write-Success "Gateway started"
    } else {
        Write-Warning "Gateway state: $($newStatus.State)"
    }
}

function Stop-GatewayTask {
    Write-Info "Stopping gateway..."
    
    $status = Get-TaskStatus
    if (-not $status.Exists) {
        Write-ErrorMsg "Task not installed"
        exit 1
    }
    
    if ($status.State -ne 'Running') {
        Write-Warning "Gateway is not running"
        return
    }
    
    Stop-ScheduledTask -TaskName $TaskName -TaskPath $TaskPath
    Start-Sleep -Seconds 2
    
    Write-Success "Gateway stopped"
}

function Restart-GatewayTask {
    Stop-GatewayTask
    Start-Sleep -Seconds 1
    Start-GatewayTask
}

# Main execution
switch ($Action) {
    'install' { Install-GatewayDaemon }
    'uninstall' { Uninstall-GatewayDaemon }
    'status' { Show-TaskStatus }
    'start' { Start-GatewayTask }
    'stop' { Stop-GatewayTask }
    'restart' { Restart-GatewayTask }
}
