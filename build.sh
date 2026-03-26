#!/bin/bash
# Build script for trojan-go-gui

set -e

echo "=== Trojan-go GUI Build Script ==="

# Check platform
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    echo "Building for Linux..."
    
    # Install dependencies if needed
    if ! pkg-config --exists ayatana-appindicator3-0.1 2>/dev/null && \
       ! pkg-config --exists appindicator3-0.1 2>/dev/null; then
        echo "Installing tray manager dependencies..."
        sudo apt-get update
        sudo apt-get install -y libayatana-appindicator3-dev || \
        sudo apt-get install -y libappindicator3-dev
    fi
    
    flutter build linux
    echo ""
    echo "Build complete: build/linux/x64/release/bundle/"
    
elif [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]]; then
    echo "Building for Windows..."
    flutter build windows
    echo ""
    echo "Build complete: build/windows/x64/runner/Release/"
    
elif [[ "$OSTYPE" == "darwin"* ]]; then
    echo "Building for macOS..."
    flutter build macos
    echo ""
    echo "Build complete: build/macos/Build/Products/Release/"
    
else
    echo "Unsupported platform: $OSTYPE"
    exit 1
fi
