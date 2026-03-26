# AGENTS.md - trojan-go-gui

## Project Overview

This is a **Flutter desktop application** for managing trojan-go proxy services. It provides a GUI to configure, start, stop, and monitor trojan-go instances.

## Build / Lint / Test Commands

```bash
# Install dependencies
flutter pub get

# Run the app (debug mode)
flutter run -d linux     # Linux desktop
flutter run -d windows   # Windows desktop
flutter run -d macos     # macOS desktop

# Build release
flutter build linux
flutter build windows
flutter build macos

# Run all tests
flutter test

# Run a single test file
flutter test test/path/to/specific_test.dart

# Run a single test by name
flutter test --name "test description"

# Static analysis / lint
flutter analyze

# Format code
dart format lib/ test/

# Check for outdated dependencies
flutter pub outdated

# Generate code (if using code generation)
flutter pub run build_runner build --delete-conflicting-outputs
```

## Architecture

```
lib/
├── main.dart                  # Entry point
├── app.dart                   # MaterialApp root
├── core/                      # Core utilities
│   ├── constants/             # App constants
│   ├── theme/                 # Theme configuration
│   ├── utils/                 # Helper functions
│   └── errors/                # Error handling
├── data/                      # Data layer
│   ├── models/                # Data models (freezed/json_serializable)
│   ├── repositories/          # Data access layer
│   ├── services/              # External services (trojan-go process, HTTP)
│   └── datasources/           # Local/remote data sources
├── domain/                    # Business logic
│   ├── entities/              # Domain entities
│   ├── repositories/          # Repository interfaces
│   └── usecases/              # Use cases
├── presentation/              # UI layer
│   ├── screens/               # Full-page screens
│   ├── widgets/               # Reusable widgets
│   ├── providers/             # State management (Riverpod providers)
│   └── routes/                # Route configuration
└── l10n/                      # Localization files
```

## Code Style Guidelines

### Imports
- Use `package:` imports, never relative `../` imports
- Order: dart → flutter → third-party → local, separated by blank line
- Use `dart:` imports first, then `package:flutter/`, then third-party packages, then project imports
- Avoid `show` unless importing many symbols from a large library

```dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../data/models/server_config.dart';
import '../widgets/server_card.dart';
```

### Naming Conventions
- **Files**: `snake_case.dart` (e.g., `server_config.dart`)
- **Classes**: `UpperCamelCase` (e.g., `ServerConfig`)
- **Variables/functions**: `lowerCamelCase` (e.g., `serverList`)
- **Constants**: `lowerCamelCase` (e.g., `const defaultPort = 443`)
- **Private members**: prefix with `_` (e.g., `_buildServerList`)
- **Test files**: end with `_test.dart`, mirror lib structure

### Types
- Always use explicit types for public APIs and function signatures
- Use `final` for local variables that are not reassigned
- Use `const` for compile-time constants
- Prefer `late` over nullable when a value is guaranteed before use
- Use `typedef` for complex callback signatures

### State Management
- Use **Riverpod** (`flutter_riverpod`) for state management
- Prefer `StateNotifierProvider` for complex state
- Use `FutureProvider` / `StreamProvider` for async data
- Keep providers in `presentation/providers/` directory

### Models & Serialization
- Use `freezed` + `json_serializable` for data models
- Always include `==`, `hashCode`, and `toString()` via freezed
- Run code generation after model changes:
  ```bash
  flutter pub run build_runner build --delete-conflicting-outputs
  ```

### Error Handling
- Use custom `AppException` class hierarchy in `core/errors/`
- Wrap external calls (file I/O, process, network) in try-catch
- Display errors via SnackBar or dialog, never silently swallow
- Use `Result<T, E>` pattern or `Either` for expected failures
- Log errors to console in debug mode only

### Widgets
- Prefer `const` constructors wherever possible
- Extract reusable UI into `widgets/` directory
- Use `ConsumerWidget` or `HookConsumerWidget` for Riverpod access
- Keep widget build methods under 50 lines; extract sub-methods with `_` prefix
- Use `Key` parameters for widgets that may be reordered in lists

### File Organization
- One class per file for models, providers, and screens
- Group related widgets in the same file if small (< 100 lines)
- Keep `main.dart` minimal; move app setup to `app.dart`

### Comments & Documentation
- Do NOT add comments unless explicitly requested
- Use dartdoc (`///`) for public API documentation when needed
- Self-documenting code is preferred over comments

## trojan-go Integration

- trojan-go binary is managed via `Process` in `data/services/`
- Configuration files stored in `~/.config/trojan-go-gui/` (Linux) or platform-appropriate path
- Use JSON format for trojan-go configuration
- Monitor process stdout/stderr for connection status and errors
- Support multiple server configurations with switching capability

## Dependencies (Key)

| Package | Purpose |
|---------|---------|
| `flutter_riverpod` | State management |
| `freezed` / `json_serializable` | Immutable models + JSON |
| `go_router` | Declarative routing |
| `hive` or `shared_preferences` | Local storage |
| `process_runner` | Process management |
| `path_provider` | Platform-aware file paths |

## Testing

- Unit tests for services, repositories, and providers
- Widget tests for critical UI components
- Mock external dependencies using `mocktail`
- Test files mirror `lib/` structure under `test/`
- Run `flutter test --coverage` to check coverage
