# ============================================================
#  Wortschatz Widget v1.5 - Silent Installer
#  Downloads and installs Wortschatz Widget
#  without triggering SmartScreen warnings.
# ============================================================

$ErrorActionPreference = "Stop"

$appName     = "Wortschatz Widget"
$appVersion  = "1.5"
# ====================================================================
# IMPORTANT: Update this URL after uploading setup.exe to GitHub Releases
# Example: https://github.com/YOUR_USERNAME/YOUR_REPO/releases/download/v1.5/setup.exe
# ====================================================================
$downloadUrl = "https://github.com/primoaa/wortschatz-widget/releases/download/v1.5/setup.exe"
$setupFile   = Join-Path $env:TEMP "Wortschatz_Widget_Setup.exe"

# --- Console UI ---
function Write-Banner {
    Write-Host ""
    Write-Host "  ╔══════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "  ║                                          ║" -ForegroundColor Cyan
    Write-Host "  ║    📚  Wortschatz Widget v$appVersion          ║" -ForegroundColor Cyan
    Write-Host "  ║    German Vocabulary Learning Tool       ║" -ForegroundColor Cyan
    Write-Host "  ║    By Abdellah Ahanfouf                  ║" -ForegroundColor Cyan  
    Write-Host "  ║                                          ║" -ForegroundColor Cyan
    Write-Host "  ╚══════════════════════════════════════════╝" -ForegroundColor Cyan
    Write-Host ""
}

function Write-Step {
    param([string]$StepNum, [string]$Total, [string]$Message)
    Write-Host "  [$StepNum/$Total] $Message" -ForegroundColor Yellow
}

function Write-Success {
    param([string]$Message)
    Write-Host "         ✔ $Message" -ForegroundColor Green
}

function Write-Fail {
    param([string]$Message)
    Write-Host "         ✘ $Message" -ForegroundColor Red
}

# --- Main Installation Flow ---
Write-Banner

# --- Step 1: Check if already installed ---
Write-Step "1" "4" "Checking for existing installation..."
$existingPath = Join-Path $env:ProgramFiles $appName
$existingPathX86 = Join-Path ${env:ProgramFiles(x86)} $appName
$localAppPath = Join-Path $env:LOCALAPPDATA "Programs\$appName"

if ((Test-Path $existingPath) -or (Test-Path $existingPathX86) -or (Test-Path $localAppPath)) {
    Write-Host "         ℹ Previous version detected. It will be updated." -ForegroundColor DarkYellow
}
Write-Success "Check complete!"

# --- Step 2: Download ---
Write-Step "2" "4" "Downloading installer ($appVersion)..."
try {
    # Using .NET WebClient -> does NOT add Mark of the Web (MOTW)
    # This is the key to avoiding SmartScreen warnings
    $wc = New-Object System.Net.WebClient
    $wc.Headers.Add("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64)")
    $wc.DownloadFile($downloadUrl, $setupFile)
    Write-Success "Downloaded successfully!"
} catch {
    Write-Fail "Download failed: $_"
    Write-Host ""
    Write-Host "  Please check your internet connection and try again." -ForegroundColor Red
    Write-Host "  URL: $downloadUrl" -ForegroundColor DarkGray
    Write-Host ""
    Read-Host "  Press Enter to exit"
    exit 1
}

# --- Step 3: Remove MOTW (safety net) ---
Write-Step "3" "4" "Preparing installation..."
if (Test-Path $setupFile -PathType Leaf) {
    # Remove Zone.Identifier stream (Mark of the Web) if it exists
    # This ensures SmartScreen won't flag the file even if MOTW was somehow added
    Remove-Item -Path $setupFile -Stream "Zone.Identifier" -ErrorAction SilentlyContinue
}

# Verify file was downloaded correctly (basic size check)
$fileSize = (Get-Item $setupFile).Length
if ($fileSize -lt 1000000) {
    Write-Fail "Downloaded file seems too small ($fileSize bytes). It may be corrupted."
    Remove-Item $setupFile -Force -ErrorAction SilentlyContinue
    Read-Host "  Press Enter to exit"
    exit 1
}
Write-Success "Ready! (File size: $([math]::Round($fileSize / 1MB, 1)) MB)"

# --- Step 4: Run installer ---
Write-Step "4" "4" "Installing Wortschatz Widget..."
Write-Host "         The installer will run now. Please follow the wizard." -ForegroundColor Yellow
Write-Host ""

try {
    # Run the Inno Setup installer
    # /SILENT = quiet install with progress bar, no wizard pages
    # Remove /SILENT if you want the full wizard experience
    Start-Process -FilePath $setupFile -ArgumentList "/SILENT" -Wait
    Write-Success "Installation complete!"
} catch {
    Write-Fail "Installation failed: $_"
    Read-Host "  Press Enter to exit"
    exit 1
}

# --- Cleanup ---
Remove-Item $setupFile -Force -ErrorAction SilentlyContinue

# --- Done ---
Write-Host ""
Write-Host "  ╔══════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "  ║                                          ║" -ForegroundColor Green
Write-Host "  ║    ✅  Installation Complete!             ║" -ForegroundColor Green
Write-Host "  ║                                          ║" -ForegroundColor Green
Write-Host "  ║    Launch from:                          ║" -ForegroundColor Green
Write-Host "  ║    • Desktop shortcut                    ║" -ForegroundColor Green
Write-Host "  ║    • Start Menu > Wortschatz Widget      ║" -ForegroundColor Green
Write-Host "  ║                                          ║" -ForegroundColor Green
Write-Host "  ╚══════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""
