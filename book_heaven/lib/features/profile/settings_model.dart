import 'package:flutter/foundation.dart';

import '../library/reading_status.dart';
import 'profile_repository.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(this._repository)
    : _darkMode = _repository.darkMode,
      _defaultFilter = _repository.defaultFilter;

  final ProfileRepository _repository;

  bool _darkMode;
  ReadingStatus? _defaultFilter;

  bool get darkMode => _darkMode;
  ReadingStatus? get defaultFilter => _defaultFilter;

  Future<void> setDarkMode(bool enabled) async {
    await _repository.setDarkMode(enabled);
    _darkMode = enabled;
    notifyListeners();
  }

  Future<void> setDefaultFilter(ReadingStatus? filter) async {
    await _repository.setDefaultFilter(filter);
    _defaultFilter = filter;
    notifyListeners();
  }
}
