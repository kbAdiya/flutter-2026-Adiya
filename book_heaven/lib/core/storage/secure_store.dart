import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<String?> readToken() {
    return _storage.read(key: 'token');
  }

  Future<void> saveToken(String token) {
    return _storage.write(key: 'token', value: token);
  }

  Future<void> clearToken() {
    return _storage.delete(key: 'token');
  }
}
