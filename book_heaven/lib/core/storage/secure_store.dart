import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<String?> readToken() {
    return _storage.read(key: 'token');
  }
}
