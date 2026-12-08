# Package review

Versions are from [pubspec.lock](../pubspec.lock). Publication dates are for those versions. Pub points are the scores shown on the linked pub.dev pages when this table was written. A score page may show a newer version of the package.

All six platforms means Android, iOS, Linux, macOS, web and Windows. The dependency column lists direct dependencies.

| Package and version | Publisher | Published (UTC) | Platforms | Pub points | Dependencies | Why BookHeaven uses it |
| --- | --- | --- | --- | --- | --- | --- |
| [cupertino_icons 1.0.9](https://pub.dev/packages/cupertino_icons/score) | flutter.dev | 2026-03-25 | All six | 160/160 | None | Kept from the Flutter starter template for Apple-style icons. BookHeaven currently uses Material icons. |
| [flutter_lints 6.0.0](https://pub.dev/packages/flutter_lints/score) | flutter.dev | 2025-05-27 | All six | 160/160 | `lints` | Provides the basic lint rules used by `flutter analyze`. |
| [flutter_secure_storage 11.2.0](https://pub.dev/packages/flutter_secure_storage/score) | steenbakker.dev | 2026-09-16 | All six | 160/160 | `flutter`, `flutter_secure_storage_darwin`, `flutter_secure_storage_linux`, `flutter_secure_storage_platform_interface`, `flutter_secure_storage_web`, `flutter_secure_storage_windows`, `meta` | Keeps the demo sign-in token in the device's secure storage. |
| [http 1.6.0](https://pub.dev/packages/http/score) | dart.dev | 2025-11-10 | All six | 160/160 | `async`, `http_parser`, `meta`, `web` | Sends requests to Open Library and MockAPI and provides `MockClient` for tests. |
| [image_picker 1.2.4](https://pub.dev/packages/image_picker/score) | flutter.dev | 2026-10-06 | All six | 160/160 | `flutter`, `image_picker_android`, `image_picker_for_web`, `image_picker_ios`, `image_picker_linux`, `image_picker_macos`, `image_picker_platform_interface`, `image_picker_windows` | Lets the user pick a profile photo from the gallery or take one with the camera on a phone. |
| [package_info_plus 10.2.2](https://pub.dev/packages/package_info_plus/score) | fluttercommunity.dev | 2026-10-01 | All six | 150/160 | `clock`, `ffi`, `flutter`, `flutter_web_plugins`, `http`, `meta`, `package_info_plus_platform_interface`, `path`, `web`, `win32` | Reads the installed app version and build number for About. |
| [path_provider 2.1.6](https://pub.dev/packages/path_provider/score) | flutter.dev | 2026-06-15 | Android, iOS, Linux, macOS, Windows | 160/160 | `flutter`, `path_provider_android`, `path_provider_foundation`, `path_provider_linux`, `path_provider_platform_interface`, `path_provider_windows` | Finds the app's documents directory for the catalogue cache and profile photo. |
| [permission_handler 12.0.3](https://pub.dev/packages/permission_handler/score) | baseflow.com | 2026-06-01 | Android, iOS, web, Windows | 160/160 | `flutter`, `meta`, `permission_handler_android`, `permission_handler_apple`, `permission_handler_html`, `permission_handler_platform_interface`, `permission_handler_windows` | Checks and requests permissions when the user chooses a profile photo. |
| [provider 6.1.5+1](https://pub.dev/packages/provider/score) | dash-overflow.net | 2025-08-19 | All six | 150/160 | `collection`, `flutter`, `nested` | Gives screens access to their models and updates the UI when the data changes. |
| [shared_preferences 2.5.6](https://pub.dev/packages/shared_preferences/score) | flutter.dev | 2026-10-05 | All six | 160/160 | `flutter`, `shared_preferences_android`, `shared_preferences_foundation`, `shared_preferences_linux`, `shared_preferences_platform_interface`, `shared_preferences_web`, `shared_preferences_windows` | Saves the theme, reading-status filter and profile photo path. |
| [url_launcher 6.3.3](https://pub.dev/packages/url_launcher/score) | flutter.dev | 2026-10-02 | All six | 160/160 | `flutter`, `url_launcher_android`, `url_launcher_ios`, `url_launcher_linux`, `url_launcher_macos`, `url_launcher_platform_interface`, `url_launcher_web`, `url_launcher_windows` | Opens a book's Open Library page in the browser. |

## Flutter SDK packages

The Flutter team ships `flutter` and `flutter_test` with the SDK. Their release dates follow the SDK release and they have no separate pub.dev scores. `flutter` provides the widgets and Material theme on all six platforms. `flutter_test` depends on `flutter` and the Dart test libraries and runs the unit and widget tests on the development machine.
