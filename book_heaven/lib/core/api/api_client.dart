import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
    this._client, {
    required this.host,
    this._secureStore,
    this._onUnauthorized,
  });

  ApiClient.standard({
    required String host,
    SecureStore? secureStore,
    Future<void> Function()? onUnauthorized,
  }) : this(
         http.Client(),
         host: host,
         secureStore: secureStore,
         onUnauthorized: onUnauthorized,
       );

  final http.Client _client;
  final String host;
  final SecureStore? _secureStore;
  final Future<void> Function()? _onUnauthorized;

  Future<Object?> get(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    final response = await _request(
      'GET',
      path,
      queryParameters: queryParameters,
    );
    return _decode(response, path);
  }

  Future<Object?> post(String path, Map<String, dynamic> body) async {
    final response = await _request('POST', path, body: body);
    if (response.statusCode != 201) {
      throw ClientApiException(response.statusCode);
    }
    return _decode(response, path);
  }

  Future<Object?> put(String path, Map<String, dynamic> body) async {
    final response = await _request('PUT', path, body: body);
    return _decode(response, path);
  }

  Future<void> delete(String path) async {
    final response = await _request('DELETE', path);
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw ClientApiException(response.statusCode);
    }
  }

  Future<http.Response> _request(
    String method,
    String path, {
    Map<String, String>? queryParameters,
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.https(host, path, queryParameters);
    final request = http.Request(method, uri);
    request.headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final token = await _secureStore?.readToken();
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
      request.followRedirects = false;
    }

    final response = await _send(request);
    if (response.statusCode == 401) {
      await _onUnauthorized?.call();
    }
    _check(response.statusCode);
    return response;
  }

  Future<http.Response> _send(http.Request request) async {
    final stopwatch = Stopwatch();
    stopwatch.start();
    int? statusCode;
    try {
      final response = await _client
          .send(request)
          .then((stream) {
            statusCode = stream.statusCode;
            return http.Response.fromStream(stream);
          })
          .timeout(const Duration(seconds: 10));
      return response;
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    } finally {
      stopwatch.stop();
      if (kDebugMode) {
        log(
          '${request.method} ${request.url.path} '
          '${statusCode ?? 'no response'} ${stopwatch.elapsedMilliseconds}ms',
          name: 'api',
        );
      }
    }
  }

  void _check(int statusCode) {
    if (statusCode == 401) {
      throw const UnauthorizedException();
    }
    if (statusCode == 404) {
      throw const NotFoundException();
    }
    if (statusCode >= 500) {
      throw ServerApiException(statusCode);
    }
    if (statusCode < 200 || statusCode >= 300) {
      throw ClientApiException(statusCode);
    }
  }

  Object? _decode(http.Response response, String path) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      if (kDebugMode) {
        log('Invalid JSON from $path', name: 'api');
      }
      throw BadResponseException('$path JSON');
    }
  }
}
