import 'dart:convert';

import 'package:book_heaven/core/api/api_client.dart';
import 'package:book_heaven/features/catalogue/book.dart';
import 'package:book_heaven/features/catalogue/catalogue_category.dart';
import 'package:book_heaven/features/catalogue/http_book_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('loads nested description and cover from a work endpoint', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/works/OL1W.json');
      return http.Response(
        '{"description":{"type":"/type/text","value":"A short description."},"covers":[-1,123]}',
        200,
      );
    });
    addTearDown(client.close);
    final repository = HttpBookRepository(
      ApiClient(client, host: 'example.com'),
    );

    final details = await repository.getDetails(
      const Book(key: 'OL1W', title: 'Sample book'),
    );
    expect(details.description, 'A short description.');
    expect(details.coverId, 123);
  });

  test('sends the search filters and detects the last page', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/search.json');
      expect(request.url.queryParameters, containsPair('page', '2'));
      expect(request.url.queryParameters, containsPair('limit', '20'));
      expect(
        request.url.queryParameters,
        containsPair('subject', 'science fiction'),
      );
      expect(request.url.queryParameters, containsPair('q', 'Le Guin'));
      return http.Response(
        jsonEncode({
          'numFound': 40,
          'docs': [
            for (var i = 0; i < 20; i++)
              {'key': '/works/OL${i}W', 'title': 'Book $i'},
          ],
        }),
        200,
      );
    });
    addTearDown(client.close);
    final repository = HttpBookRepository(
      ApiClient(client, host: 'example.com'),
    );

    final lastPage = await repository.search(
      'Le Guin',
      category: CatalogueCategory.sciFi,
      page: 2,
    );
    expect(lastPage.books, hasLength(20));
    expect(lastPage.hasNextPage, isFalse);
  });

  test(
    'All browses fiction and searches the general catalogue when typed',
    () async {
      final requests = <Uri>[];
      final client = MockClient((request) async {
        requests.add(request.url);
        return http.Response('{"num_found":0,"docs":[]}', 200);
      });
      addTearDown(client.close);
      final repository = HttpBookRepository(
        ApiClient(client, host: 'example.com'),
      );

      await repository.search(' ');
      await repository.search('Cosmos');

      expect(
        requests.first.queryParameters,
        containsPair('subject', 'fiction'),
      );
      expect(requests.last.queryParameters, containsPair('q', 'Cosmos'));
      expect(requests.last.queryParameters.containsKey('subject'), isFalse);
    },
  );
}
