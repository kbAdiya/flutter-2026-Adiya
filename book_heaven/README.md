# BookHeaven

BookHeaven is a Flutter app for finding books and keeping a reading list with ratings and notes.

## Screenshots

| Catalogue | My Library | Saved book | About in release mode |
| --- | --- | --- | --- |
| <img src="docs/5240443839175142142.jpg" alt="Book catalogue" width="180"> | <img src="docs/5240443839175142140.jpg" alt="My Library" width="180"> | <img src="docs/5240443839175142141.jpg" alt="Saved book details" width="180"> | <img src="docs/screenshot_about_release.png" alt="About shows BookHeaven 1.1.0, build 2002, release, prod and Real mode" width="180"> |

## Demo video

[Watch the BookHeaven demo](docs/video5240443838715177046.mp4).

## Start
1. Open the `book_heaven/` directory and run `flutter pub get`.
2. Run with local sample books using `flutter run --dart-define=USE_FAKES=true`.
3. For Open Library and MockAPI, put your MockAPI base URL in a local `env/dev.local.json` file:

   ```json
   {"USE_FAKES": "false", "MOCK_API_BASE_URL": "https://YOUR-ID.mockapi.io/api/v1"}
   ```

   Run `flutter run --dart-define-from-file=env/dev.local.json --dart-define-from-file=env/dev.json`. Enter the base URL ending in `/api/v1`; the app appends `/savedBooks`.

Sign in with a demo email such as `demo@example.com` and a sample password of at least six characters, such as `demo123`. BookHeaven saves a local demo session in secure storage. MockAPI stores a shared project collection, so use sample notes and ratings.

## Android release

The info button in the catalogue opens About. It shows the installed version and build number, build mode, environment, API hosts and licences.

- `env/dev.json` and `env/prod.json` set the environment name and real API mode. Supply the MockAPI address separately from `env/dev.local.json`.
- Android uses the application ID `kz.adiya.bookheaven`. Release builds read `android/key.properties` to locate the keystore stored outside the project. Use the same keystore as `v1.0.0` for the update.

If you are setting up signing for the first time, create the key in PowerShell:

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkeypair -v -keystore "C:\Users\Lenovo\bookheaven-upload.jks" -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias bookheaven
```

Create `android/key.properties` with the four fields below. Enter the passwords chosen in the keytool prompts. Use an absolute path with forward slashes for `storeFile`.

```properties
storeFile=C:/Users/Lenovo/bookheaven-upload.jks
storePassword=YOUR_STORE_PASSWORD
keyAlias=bookheaven
keyPassword=YOUR_KEY_PASSWORD
```

The app version is `1.1.0+2`. Build the production APK from the BookHeaven directory.

```cmd
flutter build apk --release --target-platform=android-arm64 --split-per-abi --obfuscate --split-debug-info=releases/1.1.0+2/symbols --dart-define-from-file=env/dev.local.json --dart-define-from-file=env/prod.json
```

Copy `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` to `releases/1.1.0+2/` alongside the `symbols/` folder from the same build. This ARM64-only build produces `app.android-arm64.symbols`. Keep earlier APKs and matching symbols in their own version folders.

The signed ARM64 APK was installed on an Android phone. About shows `1.1.0 (build 2002)`, `release`, `prod`, `Real` and both API hosts. The APK signature was verified using `apksigner`, and `keytool` printed its public certificate. [About screenshot](docs/screenshot_about_release.png) · [Certificate verification](docs/release-certificate.txt)

Attach the APK to GitHub Release `v1.1.0` and use the [1.1.0 changelog entry](CHANGELOG.md#110) for the release notes.

## Final release checklist

- [x] 1. The Android application ID is `kz.adiya.bookheaven`. [Gradle config](android/app/build.gradle.kts)
- [x] 2. The app version and build number are `1.1.0+2`. [Version file](pubspec.yaml)
- [x] 3. The Android app has the BookHeaven name and a custom icon. [Manifest](android/app/src/main/AndroidManifest.xml) · [Adaptive icon](android/app/src/main/res/mipmap-anydpi-v26/bookheaven_launcher.xml)
- [x] 4. The app has a custom splash screen, including Android 12 and later. [Splash setup](android/app/src/main/res/values-v31/styles.xml)
- [x] 5. Analysis, formatting, tests and the layer check passed. [Results](#verification)
- [x] 6. Dart code uses debug-only logs through `kDebugMode`. [API request logging](lib/core/api/api_client.dart)
- [x] 7. Signing files and local settings are ignored. No signing file paths were found in Git history. [Ignore rules](.gitignore)
- [x] 8. Android declares internet and camera permissions, and iOS explains camera and photo access. [Android manifest](android/app/src/main/AndroidManifest.xml) · [iOS settings](ios/Runner/Info.plist)
- [x] 9. API requests use HTTPS and a 10-second timeout. [API client](lib/core/api/api_client.dart)
- [x] 10. The signed ARM64 APK was built with `env/prod.json`. [Certificate verification](docs/release-certificate.txt)
- [x] 11. The obfuscated APK and `app.android-arm64.symbols` are archived in `releases/1.1.0+2/`.
- [ ] 12. The APK was installed directly on an Android phone. Record the mobile data test here.
- [ ] 13. Check first launch, offline mode, denied photo permissions and screen rotation.
- [x] 14. About shows version `1.1.0`, build `2002`, release mode, `prod` and the API hosts. [About screenshot](docs/screenshot_about_release.png)

## Verification

Run these commands from `book_heaven/`. The suite contains 19 tests for API errors, the two lists, cache, saved-book actions, sign-in, settings and layouts at 600 px.

```powershell
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --no-pub
& "C:\Program Files\Git\bin\bash.exe" tool/check_layers.sh
```

Results recorded on 2026-12-09.

```text
flutter test
00:20 +19: All tests passed!

flutter analyze
No issues found! (ran in 96.6s)

dart format --output=none --set-exit-if-changed .
Formatted 51 files (0 changed) in 3.24 seconds.

bash tool/check_layers.sh
No output. Exit code 0.
```

## Status
BookHeaven has a searchable Open Library catalogue, book details, and saved-book CRUD through MockAPI. Local fake repositories let you try both features offline.

The catalogue keeps its last successful page in a local file. When Open Library is unreachable, the catalogue shows the saved results with an offline banner and a Retry button. My Library shows a connection error when MockAPI is unavailable.

Open Profile & Settings from the catalogue toolbar to change the theme or set a profile photo. Choose a reading status in My Library. The theme, photo, and most recent library filter survive restarts.

## Architecture

- `main.dart` chooses the real or fake repositories and provides the models to the screens.
- `lib/core/` holds the API client, storage, environment settings and shared widgets.
- `lib/features/` groups the catalogue, library and profile code by feature.
- Screens read their models, and the models use repositories to load or save data.
- `test/` contains model, repository and widget tests.

## Team

| Owner | Areas |
| --- | --- |
| Adiya | Catalogue, My Library, sign-in, profile, shared code, tests and Android release |

See [TEAM.md](TEAM.md) for the full list of responsibilities and the contribution record.

## Decisions

- Open Library supplies the book catalogue. **Adiya**
- MockAPI stores saved books and handles edits and deletions. **Adiya**
- Separate repositories handle requests for the catalogue and library. **Adiya**
- Fake repositories provide sample data for the offline defence. **Adiya**
- Secure storage remembers the demo sign-in token. **Adiya**
- A local file keeps the most recent catalogue results for offline use. **Adiya**
- Search waits 500 ms before sending a new request. **Adiya**
- Next and Previous show one page of 20 books at a time. **Adiya**

See [project decisions](docs/decisions.md) for the alternatives and [package review](docs/packages.md) for the dependencies.
