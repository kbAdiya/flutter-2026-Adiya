import 'package:book_heaven/features/library/reading_status.dart';
import 'package:book_heaven/features/profile/profile_repository.dart';
import 'package:book_heaven/features/profile/settings_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('theme and default reading status persist', () async {
    final preferences = await SharedPreferences.getInstance();
    final settings = SettingsModel(ProfileRepository(preferences));
    addTearDown(settings.dispose);

    await settings.setDarkMode(true);
    await settings.setDefaultFilter(ReadingStatus.reading);
    await preferences.reload();
    final reopened = SettingsModel(ProfileRepository(preferences));
    addTearDown(reopened.dispose);

    expect(reopened.darkMode, isTrue);
    expect(reopened.defaultFilter, ReadingStatus.reading);
  });
}
