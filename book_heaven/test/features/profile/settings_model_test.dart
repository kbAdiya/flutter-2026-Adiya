import 'dart:io';
import 'dart:typed_data';

import 'package:book_heaven/features/library/reading_status.dart';
import 'package:book_heaven/features/profile/profile_repository.dart';
import 'package:book_heaven/features/profile/settings_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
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

  test('the latest profile photo is restored after replacement', () async {
    final folder = await Directory.systemTemp.createTemp('profile-photo-test-');
    addTearDown(() => folder.delete(recursive: true));
    final preferences = await SharedPreferences.getInstance();
    final repository = ProfileRepository(
      preferences,
      directory: () async => folder,
    );
    final settings = SettingsModel(repository);
    addTearDown(settings.dispose);

    await settings.savePhoto(XFile.fromData(Uint8List.fromList([1, 2, 3])));
    final firstPath = settings.photoPath;

    final photoBytes = Uint8List.fromList([4, 5, 6]);
    await settings.savePhoto(XFile.fromData(photoBytes));
    await preferences.reload();
    final reopened = SettingsModel(repository);
    addTearDown(reopened.dispose);

    final savedPath = reopened.photoPath;
    expect(savedPath, startsWith(folder.path));
    expect(savedPath, endsWith('avatar.jpg'));
    expect(savedPath, firstPath);
    expect(await File(savedPath ?? '').readAsBytes(), photoBytes);
  });
}
