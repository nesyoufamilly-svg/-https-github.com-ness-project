<#
PowerShell helper to build Cordova Android APK
Run from PowerShell (as a normal user):
  Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
  .\build.ps1
#>

function Check-Command($name) {
    $cmd = Get-Command $name -ErrorAction SilentlyContinue
    return $null -ne $cmd
}

Write-Host "Starting Cordova build helper" -ForegroundColor Cyan

# Check Node/npm
if (-not (Check-Command node)) {
    Write-Host "Error: 'node' not found. Install Node.js and npm: https://nodejs.org/" -ForegroundColor Red
    exit 1
}
if (-not (Check-Command npm)) {
    Write-Host "Error: 'npm' not found. Install Node.js and npm: https://nodejs.org/" -ForegroundColor Red
    exit 1
}

# Check cordova
if (-not (Check-Command cordova)) {
    Write-Host "Cordova not found. Installing globally via npm (requires admin or configured npm prefix)..." -ForegroundColor Yellow
    npm install -g cordova
    if (-not (Check-Command cordova)) {
        Write-Host "Failed to install cordova. Please install it manually: npm install -g cordova" -ForegroundColor Red
        exit 1
    }
}

# Check Java
if (-not $env:JAVA_HOME) {
    Write-Host "Warning: JAVA_HOME not set. Java is required to build Android apps. Ensure JDK 11+ is installed." -ForegroundColor Yellow
} else {
    Write-Host "JAVA_HOME = $env:JAVA_HOME" -ForegroundColor Green
}
if (-not (Check-Command java)) {
    Write-Host "Error: 'java' not found in PATH. Ensure Java JDK is installed and 'java' is available." -ForegroundColor Red
    exit 1
}

# Check Android SDK
if (-not $env:ANDROID_SDK_ROOT -and -not $env:ANDROID_HOME) {
    Write-Host "Warning: ANDROID_SDK_ROOT / ANDROID_HOME not set. You may still have platform-tools on PATH." -ForegroundColor Yellow
} else {
    Write-Host "ANDROID_SDK_ROOT = $env:ANDROID_SDK_ROOT" -ForegroundColor Green
}

if (-not (Check-Command adb)) {
    Write-Host "Warning: 'adb' not found in PATH. Ensure Android platform-tools are installed and on PATH." -ForegroundColor Yellow
}

# Move to this script's directory (cordova/)
$scriptDir = Split-Path -Path $MyInvocation.MyCommand.Definition -Parent
Set-Location -Path $scriptDir

Write-Host "Working directory: $(Get-Location)" -ForegroundColor Cyan

# Add Android platform if missing
if (-not (Test-Path "platforms/android")) {
    Write-Host "Adding Android platform..." -ForegroundColor Cyan
    cordova platform add android
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Failed to add Android platform." -ForegroundColor Red
        exit $LASTEXITCODE
    }
} else {
    Write-Host "Android platform already present." -ForegroundColor Green
}

# Build debug APK
Write-Host "Building debug APK..." -ForegroundColor Cyan
cordova build android
if ($LASTEXITCODE -ne 0) {
    Write-Host "cordova build failed. See output above for errors." -ForegroundColor Red
    exit $LASTEXITCODE
}

# Attempt to locate APKs
$apkDebugPath = Join-Path -Path "platforms/android/app/build/outputs/apk/debug" -ChildPath ""
if (Test-Path $apkDebugPath) {
    $apks = Get-ChildItem -Path $apkDebugPath -Filter *.apk -Recurse -ErrorAction SilentlyContinue
    if ($apks.Count -gt 0) {
        Write-Host "Built APK(s):" -ForegroundColor Green
        $apks | ForEach-Object { Write-Host $_.FullName }
        Write-Host "You can install the debug APK on a device with: adb install -r <path-to-apk>" -ForegroundColor Cyan
        exit 0
    }
}

Write-Host "Build finished but APK not found in expected location. Check the Cordova build output above for details." -ForegroundColor Yellow
exit 0

