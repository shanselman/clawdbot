<#
.SYNOPSIS
    Clawdbot Windows PowerShell 7+ installer
.DESCRIPTION
    Installs Clawdbot on Windows with PowerShell 7+. Supports npm or git install methods.
    Can optionally install Node.js via winget if not present.
.PARAMETER InstallMethod
    Installation method: 'npm' (default) or 'git'
.PARAMETER GitDir
    Directory for git clone (only used with -InstallMethod git)
.PARAMETER Channel
    Release channel: 'stable' (default), 'beta', or 'dev'
.PARAMETER NoPrompt
    Skip interactive prompts (CI mode)
.PARAMETER InstallDaemon
    Install Windows Task Scheduler daemon after installation
.PARAMETER Help
    Show help message
.EXAMPLE
    iwr -useb https://clawd.bot/install.ps1 | iex
.EXAMPLE
    ./install.ps1 -InstallMethod git -GitDir "C:\clawdbot"
.EXAMPLE
    ./install.ps1 -InstallDaemon
#>

[CmdletBinding()]
param(
    [Parameter()]
    [ValidateSet('npm', 'git')]
    [string]$InstallMethod = $env:CLAWDBOT_INSTALL_METHOD ?? 'npm',

    [Parameter()]
    [string]$GitDir = $env:CLAWDBOT_GIT_DIR ?? "$env:USERPROFILE\clawdbot",

    [Parameter()]
    [ValidateSet('stable', 'beta', 'dev')]
    [string]$Channel = 'stable',

    [Parameter()]
    [switch]$NoPrompt,

    [Parameter()]
    [switch]$InstallDaemon,

    [Parameter()]
    [switch]$Help
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

# Color output helpers
function Write-ColorOutput {
    param([string]$Message, [string]$Color = 'White')
    Write-Host $Message -ForegroundColor $Color
}

function Write-Info { param([string]$msg) Write-ColorOutput "ℹ️  $msg" 'Cyan' }
function Write-Success { param([string]$msg) Write-ColorOutput "✅ $msg" 'Green' }
function Write-Warning { param([string]$msg) Write-ColorOutput "⚠️  $msg" 'Yellow' }
function Write-ErrorMsg { param([string]$msg) Write-ColorOutput "❌ $msg" 'Red' }

# Help
if ($Help) {
    Get-Help $MyInvocation.MyCommand.Definition -Detailed
    exit 0
}

# Banner
Write-Host ""
Write-ColorOutput "🦞 Clawdbot Windows Installer" 'Magenta'
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
Write-Host ""

# Check PowerShell version
if ($PSVersionTable.PSVersion.Major -lt 7) {
    Write-ErrorMsg "PowerShell 7+ is required. Current version: $($PSVersionTable.PSVersion)"
    Write-Info "Install PowerShell 7: https://aka.ms/powershell"
    exit 1
}

# Check for Node.js
function Test-NodeInstalled {
    try {
        $nodeVersion = & node --version 2>$null
        if ($nodeVersion -match 'v(\d+)\.') {
            $major = [int]$matches[1]
            return @{ Installed = $true; Version = $nodeVersion; Major = $major }
        }
    } catch {}
    return @{ Installed = $false }
}

$nodeCheck = Test-NodeInstalled
if (-not $nodeCheck.Installed) {
    Write-Warning "Node.js is not installed or not in PATH"
    Write-Info "Attempting to install Node.js via winget..."
    
    try {
        & winget install -e --id OpenJS.NodeJS.LTS --silent --accept-package-agreements --accept-source-agreements
        Write-Success "Node.js installed via winget"
        
        # Refresh PATH
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + 
                    [System.Environment]::GetEnvironmentVariable("Path", "User")
        
        $nodeCheck = Test-NodeInstalled
        if (-not $nodeCheck.Installed) {
            Write-ErrorMsg "Node.js installation completed but node is still not found in PATH"
            Write-Info "Please restart PowerShell and run this script again"
            exit 1
        }
    } catch {
        Write-ErrorMsg "Failed to install Node.js via winget"
        Write-Info "Please install Node.js manually from: https://nodejs.org/"
        Write-Info "Or use winget: winget install -e --id OpenJS.NodeJS.LTS"
        exit 1
    }
}

if ($nodeCheck.Major -lt 22) {
    Write-ErrorMsg "Node.js 22+ is required. Current version: $($nodeCheck.Version)"
    Write-Info "Please upgrade Node.js from: https://nodejs.org/"
    exit 1
}

Write-Success "Node.js $($nodeCheck.Version) detected"

# Check for Git (only required for git install method)
function Test-GitInstalled {
    try {
        $null = & git --version 2>$null
        return $true
    } catch {
        return $false
    }
}

if ($InstallMethod -eq 'git') {
    if (-not (Test-GitInstalled)) {
        Write-ErrorMsg "Git is required for -InstallMethod git"
        Write-Info "Install Git for Windows: https://git-scm.com/download/win"
        Write-Info "Or use winget: winget install -e --id Git.Git"
        exit 1
    }
    Write-Success "Git detected"
}

# Check for npm
function Test-NpmInstalled {
    try {
        $null = & npm --version 2>$null
        return $true
    } catch {
        return $false
    }
}

if (-not (Test-NpmInstalled)) {
    Write-ErrorMsg "npm is not installed or not in PATH"
    Write-Info "npm should be included with Node.js. Please verify your Node.js installation."
    exit 1
}

Write-Success "npm detected"

# Main installation logic
Write-Host ""
Write-Info "Installation method: $InstallMethod"
Write-Info "Release channel: $Channel"
Write-Host ""

switch ($InstallMethod) {
    'npm' {
        Write-Info "Installing Clawdbot globally via npm..."
        
        $npmTag = switch ($Channel) {
            'stable' { 'latest' }
            'beta' { 'beta' }
            'dev' { 'dev' }
        }
        
        try {
            & npm install -g "clawdbot@$npmTag"
            if ($LASTEXITCODE -ne 0) {
                throw "npm install failed with exit code $LASTEXITCODE"
            }
            Write-Success "Clawdbot installed via npm"
        } catch {
            Write-ErrorMsg "npm installation failed: $_"
            Write-Info "Common issues:"
            Write-Info "  - Check npm permissions"
            Write-Info "  - Ensure npm global bin is in PATH"
            Write-Info "  - Try running PowerShell as Administrator"
            exit 1
        }
    }
    
    'git' {
        Write-Info "Installing Clawdbot from Git repository..."
        
        if (Test-Path $GitDir) {
            Write-Info "Directory exists: $GitDir"
            if (-not $NoPrompt) {
                $response = Read-Host "Update existing checkout? (y/N)"
                if ($response -ne 'y' -and $response -ne 'Y') {
                    Write-Info "Installation cancelled"
                    exit 0
                }
            }
            
            Write-Info "Pulling latest changes..."
            Push-Location $GitDir
            try {
                & git pull --rebase origin main
                if ($LASTEXITCODE -ne 0) {
                    throw "git pull failed"
                }
            } finally {
                Pop-Location
            }
        } else {
            Write-Info "Cloning repository to: $GitDir"
            & git clone https://github.com/clawdbot/clawdbot.git $GitDir
            if ($LASTEXITCODE -ne 0) {
                Write-ErrorMsg "Git clone failed"
                exit 1
            }
        }
        
        Push-Location $GitDir
        try {
            Write-Info "Installing dependencies..."
            
            # Prefer pnpm if available
            $hasPnpm = try { & pnpm --version 2>$null; $true } catch { $false }
            
            if ($hasPnpm) {
                Write-Info "Using pnpm..."
                & pnpm install
                if ($LASTEXITCODE -ne 0) { throw "pnpm install failed" }
                
                Write-Info "Building UI..."
                & pnpm ui:build
                if ($LASTEXITCODE -ne 0) { throw "pnpm ui:build failed" }
                
                Write-Info "Building TypeScript..."
                & pnpm build
                if ($LASTEXITCODE -ne 0) { throw "pnpm build failed" }
            } else {
                Write-Info "Using npm (consider installing pnpm for faster builds)..."
                & npm install
                if ($LASTEXITCODE -ne 0) { throw "npm install failed" }
                
                Write-Info "Building UI..."
                & npm run ui:build
                if ($LASTEXITCODE -ne 0) { throw "npm run ui:build failed" }
                
                Write-Info "Building TypeScript..."
                & npm run build
                if ($LASTEXITCODE -ne 0) { throw "npm run build failed" }
            }
            
            Write-Success "Build completed"
            
            # Create wrapper script
            $binDir = "$env:USERPROFILE\.local\bin"
            if (-not (Test-Path $binDir)) {
                New-Item -ItemType Directory -Path $binDir -Force | Out-Null
            }
            
            $wrapperPath = "$binDir\clawdbot.ps1"
            $wrapperContent = @"
#!/usr/bin/env pwsh
# Clawdbot git install wrapper
`$ErrorActionPreference = 'Stop'
Set-Location "$GitDir"
& node dist/entry.js @args
exit `$LASTEXITCODE
"@
            Set-Content -Path $wrapperPath -Value $wrapperContent -Encoding UTF8
            Write-Success "Wrapper script created: $wrapperPath"
            
            # Add to PATH if not already there
            $userPath = [System.Environment]::GetEnvironmentVariable('Path', 'User')
            if ($userPath -notlike "*$binDir*") {
                Write-Info "Adding $binDir to user PATH..."
                [System.Environment]::SetEnvironmentVariable(
                    'Path',
                    "$userPath;$binDir",
                    'User'
                )
                $env:Path += ";$binDir"
                Write-Success "PATH updated"
            }
            
        } finally {
            Pop-Location
        }
    }
}

# Verify installation
Write-Host ""
Write-Info "Verifying installation..."

# Refresh PATH
$env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + 
            [System.Environment]::GetEnvironmentVariable("Path", "User")

try {
    $version = & clawdbot --version 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Success "Clawdbot installed successfully: $version"
    } else {
        throw "clawdbot command failed"
    }
} catch {
    Write-Warning "Could not verify clawdbot installation"
    Write-Info "You may need to restart PowerShell for PATH changes to take effect"
}

# Run doctor
Write-Host ""
Write-Info "Running health check..."
try {
    & clawdbot doctor --non-interactive
} catch {
    Write-Warning "Doctor check failed (this is not critical)"
}

# Install daemon if requested
if ($InstallDaemon) {
    Write-Host ""
    Write-Info "Installing Windows Task Scheduler daemon..."
    try {
        & clawdbot daemon install
        Write-Success "Daemon installed successfully"
    } catch {
        Write-Warning "Daemon installation failed. You can install it manually later with: clawdbot daemon install"
    }
}

# Final message
Write-Host ""
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
Write-Success "Installation complete! 🦞"
Write-Host ""
Write-Info "Next steps:"
Write-Host "  1. Restart PowerShell (if clawdbot command not found)"
Write-Host "  2. Run onboarding: clawdbot onboard"
Write-Host "  3. Install daemon: clawdbot daemon install"
Write-Host "  4. Start gateway: clawdbot gateway --port 18789"
Write-Host ""
Write-Info "Documentation: https://docs.clawd.bot"
Write-Info "GitHub: https://github.com/clawdbot/clawdbot"
Write-Host ""
