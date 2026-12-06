import 'dart:convert';

import 'package:book_heaven/core/api/api_client.dart';
import 'package:book_heaven/features/library/http_saved_book_repository.dart';
import 'package:book_heaven/features/library/saved_book.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('sends the five savedBooks requests to MockAPI', () async {
    final requests = <String>[];
    const bookJson =
        '{"id":"1","bookId":"OL1W","title":"Dune","status":"Want to Read"}';
    final client = MockClient((request) async {
      requests.add('${request.method} ${request.url.path}');
      if (request.method == 'POST') {
        expect(request.headers['content-type'], contains('application/json'));
        final data = jsonDecode(request.body) as Map<String, dynamic>;
        expect(data['bookId'], 'OL1W');
        expect(data.containsKey('id'), isFalse);
        return http.Response(bookJson, 201);
      }
      if (request.method == 'DELETE') {
        return http.Response('', 204);
      }
      final response = request.url.path.endsWith('/1')
          ? bookJson
          : '[$bookJson]';
      return http.Response(response, 200);
    });
    addTearDown(client.close);
    final repository = HttpSavedBookRepository(
      ApiClient(client, host: 'example.com'),
      basePath: '/api/v1',
    );

    final saved = await repository.create(
      const SavedBook(bookId: 'OL1W', title: 'Dune'),
    );
    expect((await repository.getAll()).single.id, saved.id);
    expect((await repository.getById(saved.id)).title, 'Dune');
    await repository.update(saved);
    await repository.delete(saved.id);

    expect(requests, [
      'POST /api/v1/savedBooks',
      'GET /api/v1/savedBooks',
      'GET /api/v1/savedBooks/1',
      'PUT /api/v1/savedBooks/1',
      'DELETE /api/v1/savedBooks/1',
    ]);
  });
}
