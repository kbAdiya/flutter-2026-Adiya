import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../library/reading_status.dart';
import 'profile_repository.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(this._repository)
    : _darkMode = _repository.darkMode,
      _defaultFilter = _repository.defaultFilter,
      _photoPath = _repository.photoPath;

  final ProfileRepository _repository;

  bool _darkMode;
  ReadingStatus? _defaultFilter;
  String? _photoPath;

  bool get darkMode => _darkMode;
  ReadingStatus? get defaultFilter => _defaultFilter;
  String? get photoPath => _photoPath;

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

  Future<void> savePhoto(XFile image) async {
    _photoPath = await _repository.savePhoto(image);
    notifyListeners();
  }
}
