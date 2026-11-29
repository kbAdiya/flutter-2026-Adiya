import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/env.dart';

class SettingsModel extends ChangeNotifier {
  final SharedPreferencesAsync _prefs;

  bool _dark;
  String? _city;
  String _host;

  final void Function(String) onHostChanged;

  SettingsModel(
      this._prefs,
      this._dark,
      this._city, {
        this._host = Env.host,
        required this.onHostChanged,
      });

  bool get dark {
    return _dark;
  }

  String? get city {
    return _city;
  }

  String get host {
    return _host;
  }

  Future<void> setDark(bool value) async {
    _dark = value;
    notifyListeners();

    await _prefs.setBool('darkMode', value);
  }

  Future<void> setCity(String? value) async {
    _city = value;
    notifyListeners();

    if (value == null) {
      await _prefs.remove('cityFilter');
    } else {
      await _prefs.setString('cityFilter', value);
    }
  }

  Future<void> setHost(String value) async {
    if (!kDebugMode) {
      return;
    }

    _host = value;

    onHostChanged(value);
    notifyListeners();

    await _prefs.setString('apiHost', value);
  }
}
