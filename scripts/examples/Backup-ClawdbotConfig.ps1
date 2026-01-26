<#
.SYNOPSIS
    Automated backup of Clawdbot configuration
.DESCRIPTION
    Creates timestamped backups of Clawdbot config and auth profiles
.PARAMETER BackupDir
    Directory to store backups (default: Documents\ClawdbotBackups)
.PARAMETER Compress
    Create a ZIP archive instead of copying files
.EXAMPLE
    .\Backup-ClawdbotConfig.ps1
.EXAMPLE
    .\Backup-ClawdbotConfig.ps1 -BackupDir "D:\Backups" -Compress
#>

[CmdletBinding()]
param(
    [string]$BackupDir = "$env:USERPROFILE\Documents\ClawdbotBackups",
    [switch]$Compress
)

$ErrorActionPreference = 'Stop'

function Write-Info { param([string]$msg) Write-Host "ℹ️  $msg" -ForegroundColor Cyan }
function Write-Success { param([string]$msg) Write-Host "✅ $msg" -ForegroundColor Green }
function Write-ErrorMsg { param([string]$msg) Write-Host "❌ $msg" -ForegroundColor Red }

Write-Host ""
Write-Host "🦞 Clawdbot Configuration Backup" -ForegroundColor Magenta
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
Write-Host ""

# Verify Clawdbot config exists
$configDir = "$env:USERPROFILE\.clawd"
if (-not (Test-Path $configDir)) {
    Write-ErrorMsg "Clawdbot config directory not found: $configDir"
    Write-Info "Run 'clawdbot onboard' to create configuration"
    exit 1
}

# Create backup directory
if (-not (Test-Path $BackupDir)) {
    New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null
    Write-Info "Created backup directory: $BackupDir"
}

# Generate timestamp
$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backupName = "clawdbot-backup-$timestamp"

# Files to backup
$filesToBackup = @(
    @{ Path = "$configDir\config.json"; Name = "config.json" },
    @{ Path = "$configDir\auth-profiles.json"; Name = "auth-profiles.json" },
    @{ Path = "$configDir\.env"; Name = ".env" }
)

if ($Compress) {
    # Create ZIP archive
    $zipPath = Join-Path $BackupDir "$backupName.zip"
    $tempDir = Join-Path $env:TEMP $backupName
    
    try {
        # Create temp directory
        New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
        
        # Copy files to temp
        foreach ($file in $filesToBackup) {
            if (Test-Path $file.Path) {
                Copy-Item $file.Path -Destination (Join-Path $tempDir $file.Name)
                Write-Info "Added: $($file.Name)"
            }
        }
        
        # Create ZIP
        Compress-Archive -Path "$tempDir\*" -DestinationPath $zipPath -Force
        Write-Success "Backup created: $zipPath"
        
        # Show size
        $size = (Get-Item $zipPath).Length / 1KB
        Write-Info "Size: $([math]::Round($size, 2)) KB"
        
    } finally {
        # Cleanup temp
        if (Test-Path $tempDir) {
            Remove-Item $tempDir -Recurse -Force
        }
    }
    
} else {
    # Create directory backup
    $backupPath = Join-Path $BackupDir $backupName
    New-Item -ItemType Directory -Path $backupPath -Force | Out-Null
    
    foreach ($file in $filesToBackup) {
        if (Test-Path $file.Path) {
            $dest = Join-Path $backupPath $file.Name
            Copy-Item $file.Path -Destination $dest
            Write-Info "Backed up: $($file.Name)"
        }
    }
    
    Write-Success "Backup created: $backupPath"
}

Write-Host ""
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
Write-Success "Backup complete!"
Write-Host ""

# Show recent backups
Write-Info "Recent backups:"
Get-ChildItem $BackupDir -Filter "clawdbot-backup-*" | 
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 5 |
    ForEach-Object {
        $age = (Get-Date) - $_.LastWriteTime
        $ageStr = if ($age.TotalHours -lt 24) {
            "$([math]::Round($age.TotalHours, 1)) hours ago"
        } else {
            "$([math]::Round($age.TotalDays, 1)) days ago"
        }
        Write-Host "  $($_.Name) - $ageStr" -ForegroundColor Gray
    }

Write-Host ""
