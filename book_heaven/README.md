# BookHeaven

Flutter reading library: discover books with Open Library and manage saved books through MockAPI.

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
- Android uses the application ID `kz.adiya.bookheaven`. Release builds read `android/key.properties` to locate the keystore stored outside the project.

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

Build the production APK from the BookHeaven directory:

```cmd
flutter build apk --release --target-platform=android-arm64 --split-per-abi --obfuscate --split-debug-info=releases/1.0.0+1/symbols --dart-define-from-file=env/dev.local.json --dart-define-from-file=env/prod.json
```

Copy `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` to `releases/1.0.0+1/` alongside the `symbols/` folder from the same build. This ARM64-only build produces one file, `app.android-arm64.symbols`. For each update, use a new archive folder matching the full version in `pubspec.yaml` and keep previous APKs and symbols together. Keep a backup of the keystore and the release archive.

On an Android phone, check that About shows `1.0.0`, `release`, `prod` and `Real`. The ARM64 APK reports build `2001` because Flutter includes the architecture offset in the Android version code. Test the catalogue and saved-book changes over mobile data. Attach the APK from the local archive to GitHub Release `v1.0.0`. See [CHANGELOG.md](CHANGELOG.md) for the milestone notes.

## Verification

Run `flutter analyze`, `flutter test` and `bash tool/check_layers.sh` from `book_heaven/`. The current test suite has 16 tests covering API errors, both list screens, cached results, saved-book CRUD, session restoration, profile preferences, and layouts at 600 px.

## Status
BookHeaven has a searchable Open Library catalogue, book details, and saved-book CRUD through MockAPI. Local fake repositories let you try both features offline.

The catalogue keeps its last successful page in a local file. When Open Library is unreachable, the catalogue shows the saved results with an offline banner and a Retry button. My Library shows a connection error when MockAPI is unavailable.

Open Profile & Settings from the catalogue toolbar to change the theme or set a profile photo. Choose a reading status in My Library. The theme, photo, and most recent library filter survive restarts.

## Architecture
- `main.dart` chooses the HTTP or fake repository and provides `CatalogueModel` with Provider.
- `lib/core/` contains shared types such as API exceptions and environment configuration.
- `lib/features/catalogue/` keeps `book.dart`, the repositories, `catalogue_model.dart` and `catalogue_screen.dart` together, following the `users` feature in practice14.
- The screen reads `CatalogueModel`, and the model loads data through the `BookRepository` interface.
- Follow the same layout for future features under `lib/features/` and mirror each feature in `test/features/`. Keep reusable feature widgets under that feature's `widgets/` folder as they grow.
