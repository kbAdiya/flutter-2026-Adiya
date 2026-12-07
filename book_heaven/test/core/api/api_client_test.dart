import 'dart:io';

import 'package:book_heaven/core/api/api_client.dart';
import 'package:book_heaven/core/api/api_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  ApiClient createClient(Future<http.Response> Function(http.Request) handler) {
    final client = MockClient(handler);
    addTearDown(client.close);
    return ApiClient(client, host: 'example.com');
  }

  test('404 means the book was not found', () async {
    final api = createClient((_) async => http.Response('', 404));
    await expectLater(api.get('/books'), throwsA(isA<NotFoundException>()));
  });

  test('401 calls the session handler', () async {
    final client = MockClient((_) async => http.Response('', 401));
    addTearDown(client.close);
    var signedOut = false;
    final api = ApiClient(
      client,
      host: 'example.com',
      onUnauthorized: () async {
        signedOut = true;
      },
    );

    await expectLater(api.get('/books'), throwsA(isA<UnauthorizedException>()));
    expect(signedOut, isTrue);
  });

  test('500 means the server failed', () async {
    final api = createClient((_) async => http.Response('', 500));
    await expectLater(api.get('/books'), throwsA(isA<ServerApiException>()));
  });

  test('a socket error means there is no connection', () async {
    final api = createClient(
      (_) async => throw const SocketException('Offline'),
    );
    await expectLater(api.get('/books'), throwsA(isA<NoConnectionException>()));
  });
}
