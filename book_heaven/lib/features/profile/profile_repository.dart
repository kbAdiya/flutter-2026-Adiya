import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../library/reading_status.dart';

class ProfileRepository {
  ProfileRepository(
    this._preferences, {
    this.directory = getApplicationDocumentsDirectory,
  });

  static const _darkModeKey = 'darkMode';
  static const _filterKey = 'defaultLibraryFilter';
  static const _photoKey = 'profilePhotoPath';

  final SharedPreferences _preferences;
  final Future<Directory> Function() directory;

  bool get darkMode => _preferences.getBool(_darkModeKey) ?? false;
  String? get photoPath => _preferences.getString(_photoKey);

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

  Future<void> recoverPhoto() async {
    if (kIsWeb || !Platform.isAndroid) {
      return;
    }
    try {
      final result = await ImagePicker().retrieveLostData();
      final files = result.files;
      if (files != null && files.isNotEmpty) {
        await savePhoto(files.first);
      } else if (result.exception != null) {
        _logRecoveryError();
      }
    } on PlatformException {
      _logRecoveryError();
    } on FileSystemException {
      _logRecoveryError();
    } on MissingPlatformDirectoryException {
      _logRecoveryError();
    }
  }

  void _logRecoveryError() {
    if (kDebugMode) {
      log('Could not recover the photo picker result.', name: 'profile');
    }
  }

  Future<String> savePhoto(XFile image) async {
    final folder = await directory();
    final prefix = '${folder.path}${Platform.pathSeparator}profile-photo-';
    final oldPath = photoPath;
    final newPath = '$prefix${DateTime.now().microsecondsSinceEpoch}';
    await image.saveTo(newPath);
    try {
      await _write(_preferences.setString(_photoKey, newPath));
    } on PlatformException {
      await _deletePhoto(newPath);
      rethrow;
    }
    if (oldPath != null && oldPath.startsWith(prefix) && oldPath != newPath) {
      await _deletePhoto(oldPath);
    }
    return newPath;
  }

  Future<void> _write(Future<bool> result) async {
    if (!await result) {
      throw PlatformException(code: 'profile-preferences-write');
    }
  }

  Future<void> _deletePhoto(String path) async {
    try {
      await File(path).delete();
    } on FileSystemException {
      return;
    }
  }
}
