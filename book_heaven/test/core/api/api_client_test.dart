import 'dart:io';

import 'package:book_heaven/core/api/api_client.dart';
import 'package:book_heaven/core/api/api_exception.dart';
import 'package:book_heaven/core/storage/secure_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class FakeSecureStore extends SecureStore {
  @override
  Future<String?> readToken() async => 'test-token';
}

void main() {
  ApiClient createClient(
    Future<http.Response> Function(http.Request) handler, {
    SecureStore? secureStore,
    Future<void> Function()? onUnauthorized,
  }) {
    final client = MockClient(handler);
    addTearDown(client.close);
    return ApiClient(
      client,
      host: 'example.com',
      secureStore: secureStore,
      onUnauthorized: onUnauthorized,
    );
  }

  test('maps 404 to NotFoundException', () async {
    final api = createClient((_) async => http.Response('', 404));
    await expectLater(api.get('/books'), throwsA(isA<NotFoundException>()));
  });

  test('maps 500 to ServerApiException', () async {
    final api = createClient((_) async => http.Response('', 500));
    await expectLater(api.get('/books'), throwsA(isA<ServerApiException>()));
  });

  test('maps a socket failure to NoConnectionException', () async {
    final api = createClient(
      (_) async => throw const SocketException('Offline'),
    );
    await expectLater(api.get('/books'), throwsA(isA<NoConnectionException>()));
  });

  test('maps malformed JSON to BadResponseException', () async {
    final api = createClient((_) async => http.Response('{', 200));
    await expectLater(api.get('/books'), throwsA(isA<BadResponseException>()));
  });

  test(
    'sends a stored Bearer token and maps 401 to UnauthorizedException',
    () async {
      var sessionExpired = false;
      final api = createClient(
        (request) async {
          expect(request.headers['authorization'], 'Bearer test-token');
          expect(request.followRedirects, isFalse);
          return http.Response('', 401);
        },
        secureStore: FakeSecureStore(),
        onUnauthorized: () async {
          sessionExpired = true;
        },
      );

      await expectLater(
        api.get('/books'),
        throwsA(isA<UnauthorizedException>()),
      );
      expect(sessionExpired, isTrue);
    },
  );
}
