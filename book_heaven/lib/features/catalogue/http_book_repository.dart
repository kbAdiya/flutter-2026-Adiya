import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/api/api_exception.dart';
import '../../core/env.dart';
import 'book.dart';
import 'book_repository.dart';

class HttpBookRepository implements BookRepository {
  HttpBookRepository(this._client);

  HttpBookRepository.standard() : this(http.Client());

  final http.Client _client;

  @override
  Future<List<Book>> search(
    String query, {
    int page = 1,
    int limit = 10,
  }) async {
    final String trimmedQuery = query.trim();
    final Uri uri = Uri.https(Env.catalogueHost, '/search.json', {
      'q': trimmedQuery.isEmpty ? 'books' : trimmedQuery,
      'page': '$page',
      'limit': '$limit',
      'fields':
          'key,title,author_name,first_publish_year,cover_i,edition_count',
    });

    final http.Response response = await _get(uri);
    _checkStatus(response.statusCode);

    try {
      final payload =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final rawBooks = payload['docs'] as List<dynamic>;
      final List<Book> books = [];
      for (final rawBook in rawBooks) {
        books.add(Book.fromJson(rawBook as Map<String, dynamic>));
      }
      return books;
    } on FormatException {
      throw const BadResponseException('docs');
    } on TypeError {
      throw const BadResponseException('docs/book fields');
    }
  }

  Future<http.Response> _get(Uri uri) async {
    final Stopwatch stopwatch = Stopwatch()..start();
    int? statusCode;
    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 10));
      statusCode = response.statusCode;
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
          'GET ${uri.path} ${statusCode ?? 'no response'} '
          '${stopwatch.elapsedMilliseconds}ms',
          name: 'api',
        );
      }
    }
  }

  void _checkStatus(int statusCode) {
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
}
