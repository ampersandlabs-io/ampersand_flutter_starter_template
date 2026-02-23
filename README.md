# Ampersand Flutter Starter Template

A CLI tool that scaffolds new Flutter projects with clean architecture, Riverpod, GoRouter, Dio, localization, and comprehensive test examples.

## Installation

```bash
git clone <repo-url>
cd ampersand_flutter_starter_template
chmod +x scaffold.sh install.sh
./install.sh
```

This creates a global `ampersand_flutter` command.

## Usage

```bash
ampersand_flutter my_app
```

This will:
1. Run `flutter create my_app`
2. Set up clean architecture folder structure
3. Add all dependencies (Riverpod, GoRouter, Dio, etc.)
4. Generate 3 example features with domain/data/presentation layers
5. Set up localization (English + Spanish)
6. Create unit, widget, and integration tests
7. Run `flutter pub get` and `flutter gen-l10n`

## What's Included

### Architecture
- **Clean Architecture**: domain / data / presentation layers per feature
- **State Management**: Riverpod
- **Routing**: GoRouter with ShellRoute (bottom nav) + detail routes
- **Networking**: Dio with auth interceptor
- **Storage**: flutter_secure_storage
- **Localization**: ARB-based l10n (EN, ES)
- **Theming**: Material 3 with light/dark mode

### Example Features

| Feature | Pattern | Demonstrates |
|---------|---------|-------------|
| `home` | List + Detail | Entity, abstract repo, mock repo, FutureProvider, navigation with extras |
| `items` | Simple List | Minimal feature with async data loading |
| `profile` | Settings | StateProvider for theme/locale, static UI |

### Test Examples

| Type | Location | Demonstrates |
|------|----------|-------------|
| Entity tests | `test/features/*/domain/entities/` | Plain Dart class testing |
| Provider tests | `test/features/*/presentation/providers/` | ProviderContainer + mocktail |
| Screen tests | `test/features/*/presentation/screens/` | Widget tests with ProviderScope overrides |
| Core tests | `test/core/` | Theme and utility testing |
| Integration | `integration_test/` | Full app flow with fake repos |

### Project Structure

```
lib/
  core/
    theme/          - AppTheme (light/dark), AppColors
    network/        - DioClient, ApiRoutes
    storage/        - SecureStorageService
    utils/          - Context & String extensions
  features/
    home/           - List + detail pattern
    items/          - Simple list pattern
    profile/        - Settings pattern
  shared/
    widgets/        - MainShell (bottom navigation)
  router/           - GoRouter configuration
  l10n/             - Localization files
  main.dart         - App entry point
test/               - Unit & widget tests
integration_test/   - Integration tests
```

## Dependencies

| Package | Purpose |
|---------|---------|
| flutter_riverpod | State management & DI |
| go_router | Declarative routing |
| dio | HTTP client |
| flutter_secure_storage | Secure token storage |
| freezed_annotation | Immutable data classes (ready) |
| json_annotation | JSON serialization (ready) |
| intl | Internationalization |
| cached_network_image | Image caching |
| mocktail | Test mocking |
| build_runner + freezed + json_serializable | Code generation |

## After Scaffolding

```bash
cd my_app
flutter test          # Run all tests
flutter analyze       # Check for issues
flutter run           # Launch the app
```

To generate Freezed/JSON code:
```bash
dart run build_runner build --delete-conflicting-outputs
```
