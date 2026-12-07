import 'dart:io';

import 'package:book_heaven/core/api/api_client.dart';
import 'package:book_heaven/features/catalogue/catalogue_cache.dart';
import 'package:book_heaven/features/catalogue/catalogue_model.dart';
import 'package:book_heaven/features/catalogue/http_book_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test(
    'catalogue restores the last saved page offline and refreshes it',
    () async {
      final folder = await Directory.systemTemp.createTemp(
        'catalogue-cache-test-',
      );
      addTearDown(() => folder.delete(recursive: true));
      var offline = false;
      var title = 'Dune';
      final client = MockClient((_) async {
        if (offline) {
          throw const SocketException('Offline');
        }
        return http.Response(
          '{"numFound":1,"docs":[{"key":"/works/OL1W","title":"$title"}]}',
          200,
        );
      });
      addTearDown(client.close);

      CatalogueModel openCatalogue() {
        final model = CatalogueModel(
          HttpBookRepository(
            ApiClient(client, host: 'example.com'),
            CatalogueCache(directory: () async => folder),
          ),
        );
        addTearDown(model.dispose);
        return model;
      }

      final catalogue = openCatalogue();
      await catalogue.load(searchQuery: 'Dune');
      expect(catalogue.fromCache, isFalse);

      offline = true;
      final reopened = openCatalogue();
      await reopened.load();
      expect(reopened.books.single.title, 'Dune');
      expect(reopened.fromCache, isTrue);
      expect(reopened.canGoNext, isFalse);

      offline = false;
      title = 'Foundation';
      await reopened.load();
      expect(reopened.books.single.title, 'Foundation');
      expect(reopened.fromCache, isFalse);
    },
  );
}
