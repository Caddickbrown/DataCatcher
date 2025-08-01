#!/bin/bash

# DataCatcher Build Script
# This script helps build and test the DataCatcher iOS app

set -e

echo "🚀 DataCatcher Build Script"
echo "=========================="

# Check if Xcode is installed
if ! command -v xcodebuild &> /dev/null; then
    echo "❌ Xcode is not installed or not in PATH"
    exit 1
fi

# Check if we're in the right directory
if [ ! -f "DataCatcher.xcodeproj/project.pbxproj" ]; then
    echo "❌ Please run this script from the DataCatcher directory"
    exit 1
fi

# Function to build the project
build_project() {
    echo "📱 Building DataCatcher..."
    
    # Clean build
    xcodebuild clean -project DataCatcher.xcodeproj -scheme DataCatcher -configuration Debug
    
    # Build for iOS Simulator
    xcodebuild build -project DataCatcher.xcodeproj -scheme DataCatcher -configuration Debug -destination 'platform=iOS Simulator,name=iPhone 14'
    
    if [ $? -eq 0 ]; then
        echo "✅ Build successful!"
    else
        echo "❌ Build failed!"
        exit 1
    fi
}

# Function to run tests
run_tests() {
    echo "🧪 Running tests..."
    
    xcodebuild test -project DataCatcher.xcodeproj -scheme DataCatcher -destination 'platform=iOS Simulator,name=iPhone 14'
    
    if [ $? -eq 0 ]; then
        echo "✅ Tests passed!"
    else
        echo "❌ Tests failed!"
        exit 1
    fi
}

# Function to open in Xcode
open_xcode() {
    echo "🔧 Opening project in Xcode..."
    open DataCatcher.xcodeproj
}

# Function to show help
show_help() {
    echo "Usage: $0 [OPTION]"
    echo ""
    echo "Options:"
    echo "  build     Build the project"
    echo "  test      Run tests"
    echo "  open      Open project in Xcode"
    echo "  all       Build, test, and open in Xcode"
    echo "  help      Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 build"
    echo "  $0 test"
    echo "  $0 all"
}

# Main script logic
case "${1:-help}" in
    "build")
        build_project
        ;;
    "test")
        run_tests
        ;;
    "open")
        open_xcode
        ;;
    "all")
        build_project
        run_tests
        open_xcode
        ;;
    "help"|*)
        show_help
        ;;
esac

echo "🎉 Done!" 