import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../core/storage/secure_store.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(this._store);

  final SecureStore _store;

  bool signedIn = false;
  bool busy = false;
  String? error;

  Future<void> restore() async {
    try {
      signedIn = (await _store.readToken())?.isNotEmpty ?? false;
    } on PlatformException {
      error = 'Could not restore the session.';
    }
  }

  Future<void> signIn() async {
    if (busy || signedIn) {
      return;
    }
    busy = true;
    error = null;
    notifyListeners();

    try {
      await _store.saveToken('bookheaven-demo-session');
      signedIn = true;
    } on PlatformException {
      error = 'Could not save the session. Try again.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    if (busy || !signedIn) {
      return;
    }
    busy = true;
    error = null;
    notifyListeners();

    try {
      await _store.clearToken();
    } on PlatformException {
      error = 'Could not clear the saved session.';
    } finally {
      signedIn = false;
      busy = false;
      notifyListeners();
    }
  }
}
