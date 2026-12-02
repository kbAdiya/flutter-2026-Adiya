# Practice 14 — Ship It

## Level 1: Identity and Version

### Application identity

I changed the applicationId and namespace to `kz.adiya.users`. The applicationId uniquely identifies my application on Android.

### Versioning

The version `1.0.0+1` consists of two parts:

- `1.0.0` is the version name displayed to users.
- `+1` is the build number used by the app store.

The build number must increase with every new upload. The version name changes when the application receives updates.

### Version test

I changed the version in `pubspec.yaml` to `1.0.1+2`. The About screen displayed the updated version and build number.

Then I intentionally set `versionCode = 1` in Gradle and changed the version in `pubspec.yaml` to `1.0.1+3`. The About screen still displayed build number 1 because Gradle used the hard-coded value.

After the test, I restored `versionCode = flutter.versionCode` and set the final version to `1.0.1+2`.

### About screen

The About screen displays the application version, build number, build mode, environment, API host and open-source licences.

## Level 2: A key you never commit

### Release signing

I generated my own 2048-bit RSA upload key with a validity of 10000 days.

The keystore is stored outside the project directory. The passwords and keystore path are stored in `android/key.properties`.

The `.gitignore` file protects the keystore and signing configuration from being committed to Git.

### Security

If someone obtains my signing key, its password and applicationId, they could sign a malicious update to my application.

With Play App Signing, Google manages the app signing key separately. If my upload key is compromised, I can request an upload key reset.

To remove a sensitive file from Git history:

```
git filter-repo --path practice14/android/key.properties --invert-paths
git push --force
```

A compromised key must also be replaced or reset, because removing it from Git history does not make it private again.

### Release build

Command: `flutter build apk --release`

Build result: Successful.

APK size: 50.9 MB.

APK location: `build/app/outputs/flutter-apk/app-release.apk`.

### Signature verification

The `keytool -printcert -jarfile` command returned `Not a signed jar file` because the APK uses APK Signature Scheme v2 instead of JAR signing (v1).

I used Android apksigner to verify the APK.

Verification results:

- Verifies
- APK Signature Scheme v1: false
- APK Signature Scheme v2: true
- Number of signers: 1
- Certificate DN: CN=adiya, OU=IT, O=KBTU, L=Almaty, ST=Almaty, C=KZ
- Key algorithm: RSA
- Key size: 2048 bits

The release APK is successfully signed with my own key, not the Android Debug key.

## Practice 14 — Environments

### Default mode

```bash
flutter run
```

### Fake repository (offline demo)

```bash
flutter run --dart-define=USE_FAKES=true
```

### Local environment

```bash
flutter run --dart-define-from-file=env/local.json
```

### Production release

```bash
flutter build apk --release --dart-define-from-file=env/prod.json
```

### Staging environment test

```bash
flutter run --dart-define=ENV=staging --dart-define=API_HOST=example.invalid
```

All compile-time environment variables are defined in `lib/core/env.dart`. The repository is selected in `main.dart` without importing `package:http` outside the API layer.
## Level 3: One codebase, three environments

### Environment configuration

The `Env` class stores compile-time configuration values: API_HOST, ENV and USE_FAKES.

The application supports local, staging and production environments without changing the source code.

The FakeUserRepository allows the application to run offline and display two test users.

### Runtime API host

The developer can change the API host directly from the Settings screen.

The selected host is saved using shared_preferences and restored after restarting the application.

String.fromEnvironment cannot be used for runtime changes because its values are determined at compile time.

The developer setting is protected by kDebugMode. It must not be available in release builds because users should not be able to change the production API host.

### Architecture

All HTTP operations remain inside the API layer. The main.dart file selects the repository without importing package:http.

The existing authentication, caching and repository architecture are preserved.

## Level 4: An icon, a splash and a name

### Application branding

I created custom images for the Users application:

- icon.png — the main application icon.
- foreground.png — the Android adaptive icon foreground.
- splash.png — the standard splash screen.
- splash12.png — the Android 12+ splash screen.

I used flutter_launcher_icons and flutter_native_splash to generate native platform resources.

The application display name is Users on Android and iOS.

### Internet permission

The INTERNET permission is declared in the main AndroidManifest.xml.

I intentionally removed this permission and built a release APK. The application could not connect to the API.

Debug builds can work without this declaration in the main manifest because the debug manifest already includes the INTERNET permission.

After restoring the permission and rebuilding the APK, the network connection worked again.

## Level 5: The release — and the fourteen boxes

### Optimized release build

I built the final release APK using the following command:

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

The build generated three APK files for different processor architectures:

- app-armeabi-v7a-release.apk — 16.4 MB.
- app-arm64-v8a-release.apk — 19.1 MB.
- app-x86_64-release.apk — 20.5 MB.

I selected the arm64-v8a APK because my Android phone uses the ARM64 architecture.

### APK size comparison

| Build type | Size |
|---|---:|
| Debug APK | 176.97 MiB |
| Standard release APK | 50.9 MB |
| Optimized ARM64 release APK | 19.1 MB |

The optimized release APK is approximately 89% smaller than the debug APK.

The split-per-abi option reduces the APK size by including only the libraries required for a specific processor architecture.

### Build issue

During the first optimized release build, the Gradle daemon crashed.

I reduced the maximum number of Gradle workers from 2 to 1 and disabled parallel execution and the persistent Gradle daemon.

After these changes, the release build completed successfully.

### Release archive

I created the `releases/1.0.1+2/` directory and saved the release APK and debugging symbols inside it.

The archive contains:

```text
releases/
  1.0.1+2/
    app-arm64-v8a-release.apk
    symbols/
      app.android-arm.symbols
      app.android-arm64.symbols
      app.android-x64.symbols
```

The releases directory is excluded from Git using `.gitignore`.

The archive allows me to keep the release files even after running `flutter clean`.

### Obfuscation and debugging symbols

Obfuscation changes the names of Dart classes, methods and other identifiers to make the compiled code more difficult to understand.

The debugging symbols are necessary to decode obfuscated stack traces.

If the application crashes and I lose the corresponding symbols, it will be difficult to identify the original location of the error.

I can decode a crash stack trace using the following command:

```bash
flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols
```

The symbols must correspond to the same build and processor architecture as the APK.

### Real device installation

I transferred the ARM64 release APK to my Samsung Galaxy S24 Ultra and installed it directly from the Downloads folder without using flutter run or flutter install.

The application successfully opened on the real device.

### Android App Bundle

The command for building the production Android App Bundle is:

```bash
flutter build appbundle --release --dart-define-from-file=env/prod.json
```

The generated file is located at:

`build/app/outputs/bundle/release/app-release.aab`

Unlike an APK, an AAB cannot be installed directly on an Android device. It is used for publishing applications through Google Play. Build result: Successful.