# DataCatcher Build Script for Windows
# This script helps build and test the DataCatcher iOS app

param(
    [Parameter(Position=0)]
    [ValidateSet("build", "test", "open", "all", "help")]
    [string]$Action = "help"
)

Write-Host "🚀 DataCatcher Build Script" -ForegroundColor Green
Write-Host "==========================" -ForegroundColor Green

# Check if Xcode is installed (on Windows, this would typically be for iOS development)
function Test-XcodeInstalled {
    try {
        $xcodebuild = Get-Command xcodebuild -ErrorAction Stop
        return $true
    }
    catch {
        return $false
    }
}

# Check if we're in the right directory
function Test-ProjectExists {
    return Test-Path "DataCatcher.xcodeproj\project.pbxproj"
}

# Function to build the project
function Build-Project {
    Write-Host "📱 Building DataCatcher..." -ForegroundColor Yellow
    
    try {
        # Clean build
        xcodebuild clean -project DataCatcher.xcodeproj -scheme DataCatcher -configuration Debug
        
        # Build for iOS Simulator
        xcodebuild build -project DataCatcher.xcodeproj -scheme DataCatcher -configuration Debug -destination 'platform=iOS Simulator,name=iPhone 14'
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Build successful!" -ForegroundColor Green
        } else {
            Write-Host "❌ Build failed!" -ForegroundColor Red
            exit 1
        }
    }
    catch {
        Write-Host "❌ Build error: $($_.Exception.Message)" -ForegroundColor Red
        exit 1
    }
}

# Function to run tests
function Test-Project {
    Write-Host "🧪 Running tests..." -ForegroundColor Yellow
    
    try {
        xcodebuild test -project DataCatcher.xcodeproj -scheme DataCatcher -destination 'platform=iOS Simulator,name=iPhone 14'
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Tests passed!" -ForegroundColor Green
        } else {
            Write-Host "❌ Tests failed!" -ForegroundColor Red
            exit 1
        }
    }
    catch {
        Write-Host "❌ Test error: $($_.Exception.Message)" -ForegroundColor Red
        exit 1
    }
}

# Function to open in Xcode
function Open-Xcode {
    Write-Host "🔧 Opening project in Xcode..." -ForegroundColor Yellow
    
    try {
        Start-Process "DataCatcher.xcodeproj"
        Write-Host "✅ Project opened in Xcode!" -ForegroundColor Green
    }
    catch {
        Write-Host "❌ Failed to open project: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Function to show help
function Show-Help {
    Write-Host "Usage: .\build.ps1 [OPTION]" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Options:" -ForegroundColor Cyan
    Write-Host "  build     Build the project" -ForegroundColor White
    Write-Host "  test      Run tests" -ForegroundColor White
    Write-Host "  open      Open project in Xcode" -ForegroundColor White
    Write-Host "  all       Build, test, and open in Xcode" -ForegroundColor White
    Write-Host "  help      Show this help message" -ForegroundColor White
    Write-Host ""
    Write-Host "Examples:" -ForegroundColor Cyan
    Write-Host "  .\build.ps1 build" -ForegroundColor White
    Write-Host "  .\build.ps1 test" -ForegroundColor White
    Write-Host "  .\build.ps1 all" -ForegroundColor White
}

# Main script logic
if (-not (Test-XcodeInstalled)) {
    Write-Host "❌ Xcode is not installed or not in PATH" -ForegroundColor Red
    Write-Host "Please install Xcode and ensure xcodebuild is available in your PATH" -ForegroundColor Yellow
    exit 1
}

if (-not (Test-ProjectExists)) {
    Write-Host "❌ Please run this script from the DataCatcher directory" -ForegroundColor Red
    exit 1
}

switch ($Action) {
    "build" {
        Build-Project
    }
    "test" {
        Test-Project
    }
    "open" {
        Open-Xcode
    }
    "all" {
        Build-Project
        Test-Project
        Open-Xcode
    }
    "help" {
        Show-Help
    }
}

Write-Host "🎉 Done!" -ForegroundColor Green 