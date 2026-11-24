import 'dart:io';
import 'dart:convert';

import 'user_test.dart' show userJson;

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:practice11/core/api/api_client.dart';
import 'package:practice11/core/api/api_exception.dart';
import 'package:practice11/core/storage/secure_store.dart';

import 'package:practice11/features/users/user_repository.dart';
import 'package:practice11/features/users/users_cache.dart';

class FakeSecureStore implements SecureStore {
  String? _token;

  @override
  Future<String?> readToken() async {
    return _token;
  }

  @override
  Future<void> saveToken(String token) async {
    _token = token;
  }

  @override
  Future<void> clear() async {
    _token = null;
  }
}

void main() {
  group('HttpUserRepository', () {
    test('404 throws NotFoundException', () async {
      // Arrange
      final client = MockClient((request) async {
        return http.Response('{"error":"gone"}', 404);
      });

      final api = ApiClient(client, FakeSecureStore());
      final repository = HttpUserRepository(api, UsersCache());

      // Act and Assert
      await expectLater(
        repository.getById(99),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('500 throws ServerException', () async {
      // Arrange
      final client = MockClient((request) async {
        return http.Response('{"error":"server error"}', 500);
      });

      final api = ApiClient(client, FakeSecureStore());
      final repository = HttpUserRepository(api, UsersCache());

      // Act and Assert
      await expectLater(
        repository.getById(99),
        throwsA(isA<ServerException>()),
      );
    });

    test('SocketException throws NoConnectionException', () async {
      // Arrange
      final client = MockClient((request) async {
        throw const SocketException('down');
      });

      final api = ApiClient(client, FakeSecureStore());
      final repository = HttpUserRepository(api, UsersCache());

      // Act and Assert
      await expectLater(
        repository.getById(99),
        throwsA(isA<NoConnectionException>()),
      );
    });

    test('invalid lat throws BadResponseException', () async {
      // Arrange
      final Map<String, dynamic> json = jsonDecode(userJson);

      json['address']['geo']['lat'] = -37.3159;

      final client = MockClient((request) async {
        return http.Response(jsonEncode([json]), 200);
      });

      final api = ApiClient(client, FakeSecureStore());

      final repository = HttpUserRepository(api, UsersCache());

      // Act and Assert
      await expectLater(
        repository.getAll(),
        throwsA(isA<BadResponseException>()),
      );
    });
  });
}
