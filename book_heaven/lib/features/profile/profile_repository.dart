import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../library/reading_status.dart';

class ProfileRepository {
  ProfileRepository(this._preferences);

  static const _darkModeKey = 'darkMode';
  static const _filterKey = 'defaultLibraryFilter';

  final SharedPreferences _preferences;

  bool get darkMode => _preferences.getBool(_darkModeKey) ?? false;

  ReadingStatus? get defaultFilter {
    final saved = _preferences.getString(_filterKey);
    for (final status in ReadingStatus.values) {
      if (status.name == saved) {
        return status;
      }
    }
    return null;
  }

  Future<void> setDarkMode(bool enabled) async {
    await _write(_preferences.setBool(_darkModeKey, enabled));
  }

  Future<void> setDefaultFilter(ReadingStatus? filter) async {
    if (filter == null) {
      await _write(_preferences.remove(_filterKey));
    } else {
      await _write(_preferences.setString(_filterKey, filter.name));
    }
  }

  Future<void> _write(Future<bool> result) async {
    if (!await result) {
      throw PlatformException(code: 'profile-preferences-write');
    }
  }
}
