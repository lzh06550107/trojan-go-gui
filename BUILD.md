# Build Instructions

## Linux

```bash
# Install dependencies
sudo apt-get update
sudo apt-get install -y libayatana-appindicator3-dev

# Build
flutter build linux

# Output
build/linux/x64/release/bundle/trojan_go_gui
```

## Windows

```powershell
# Install Flutter (if not installed)
# https://flutter.dev/docs/get-started/install/windows

# Clone and build
git clone <repo-url>
cd trojan-go-gui
flutter pub get
flutter build windows

# Output
build\windows\x64\runner\Release\trojan_go_gui.exe
```

## macOS

```bash
# Build
flutter build macos

# Output
build/macos/Build/Products/Release/trojan_go_gui.app
```

## CI/CD (GitHub Actions)

Create `.github/workflows/build.yml`:

```yaml
name: Build

on:
  push:
    tags: ['v*']

jobs:
  build-windows:
    runs-on: windows-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: flutter build windows
      - uses: actions/upload-artifact@v4
        with:
          name: windows
          path: build/windows/x64/runner/Release/

  build-linux:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: sudo apt-get install -y libayatana-appindicator3-dev
      - run: flutter pub get
      - run: flutter build linux
      - uses: actions/upload-artifact@v4
        with:
          name: linux
          path: build/linux/x64/release/bundle/
```
