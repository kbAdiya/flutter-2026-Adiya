# Practice 14 — Ship It

## Users App

A Flutter application for displaying users from the JSONPlaceholder API.

This practice focuses on preparing a Flutter application for production, including versioning, release signing, environment configuration, application branding and release distribution.

## Application Information

| Property | Value |
|---|---|
| Application name | Users |
| Application ID | kz.adiya.users |
| Version | 1.0.1 |
| Build number | 2 |
| Production API | https://jsonplaceholder.typicode.com |

## Features

- User authentication.
- User list and details.
- Search and pagination.
- Offline caching.
- User profile and profile photo.
- Light and dark themes.
- Local, staging and production environments.
- Fake repository for offline demonstration.
- Developer API host settings in debug mode.
- Custom application icon and splash screen.
- About screen with application information.

## Getting Started

Install dependencies:

```bash
flutter pub get
```

### Default mode

```bash
flutter run
```

### Fake repository

Run the application without an internet connection:

```bash
flutter run --dart-define=USE_FAKES=true
```

### Local environment

```bash
flutter run --dart-define-from-file=env/local.json
```

### Staging environment

Test the application with an invalid API host:

```bash
flutter run --dart-define=ENV=staging --dart-define=API_HOST=example.invalid
```

### Production release

```bash
flutter build apk --release --dart-define-from-file=env/prod.json
```

## Optimized Release Build

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

The command generates three APK files for different processor architectures.

| Architecture | APK size |
|---|---:|
| armeabi-v7a | 16.4 MB |
| arm64-v8a | 19.1 MB |
| x86_64 | 20.5 MB |

The ARM64 APK is used for installation on my Android device.

The release APK and its debugging symbols are stored locally in `releases/1.0.1+2/`.

## Android App Bundle

```bash
flutter build appbundle --release --dart-define-from-file=env/prod.json
```

Output:

`build/app/outputs/bundle/release/app-release.aab`

## Release Checklist

### Identity and Version

- [x] 1. The applicationId and bundle identifier use a final reverse-domain name.
    - Android applicationId: `kz.adiya.users`.
- [x] 2. The version name and build number are updated.
    - Final version: `1.0.1+2`.
- [x] 3. The application has a custom name and icon.
    - Application name: Users.
    - Custom icons generated using flutter_launcher_icons.
- [x] 4. The application has a custom splash screen, including Android 12+ support.
    - Generated using flutter_native_splash.

### Code and Configuration

- [x] 5. Static analysis, formatting and tests pass.
    - Commands: flutter analyze, dart format and flutter test.
- [x] 6. There are no unnecessary print statements, and debug logs are protected by kDebugMode.
- [x] 7. There are no secrets in the source code or Git history.
    - Keystore files and signing configuration are excluded using .gitignore.
- [x] 8. Only required permissions are declared, with appropriate iOS usage descriptions.
- [x] 9. API requests use HTTPS and have timeouts.

### Build and Test

- [x] 10. The release APK is built using the production environment.
    - Configuration: `env/prod.json`.
- [x] 11. Obfuscation is enabled and debugging symbols are archived.
    - Archive: `releases/1.0.1+2/`.
- [x] 12. The APK is installed directly on a real Android device and tested using mobile data.
    - Device: Samsung Galaxy S24 Ultra.
    - Direct APK installation completed.
- [x] 13. The first launch, offline mode, denied permissions and screen rotation are tested.
- [x] 14. The About screen displays the correct version, build number, environment and API host.
    - Expected version: 1.0.1.
    - Expected build number: 2.
    - Expected build mode: release.
    - Expected environment: prod.
    - Expected API host: jsonplaceholder.typicode.com.

## Quality Checks

### Static analysis

```bash
flutter analyze
```

### Code formatting

```bash
dart format --output=none --set-exit-if-changed lib test
```

### Tests

```bash
flutter test
```

### Architecture

The project follows a layered architecture:

UI → Model → Repository → API Client

HTTP operations are separated from the UI and model layers.

## Security

The following files are excluded from Git:

- Keystore files (*.jks and *.keystore).
- android/key.properties.
- Private environment configuration files (env/*.local.json).
- Local release archives (releases/).

The release APK is signed using my own upload key.

## GitHub Release

Release version: v1.0.1

Release asset: app-arm64-v8a-release.apk

Release title: Users v1.0.1 (Build 2)

https://github.com/kbAdiya/flutter-2026-Adiya/releases/tag/v1.0.1

## Additional Documentation

See [NOTES.md](NOTES.md) for implementation details, experiments, signing configuration, environment configuration and release build results.