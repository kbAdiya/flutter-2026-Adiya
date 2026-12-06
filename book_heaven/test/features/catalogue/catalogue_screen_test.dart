import 'dart:io';

import 'package:book_heaven/core/api/api_client.dart';
import 'package:book_heaven/features/catalogue/catalogue_model.dart';
import 'package:book_heaven/features/catalogue/catalogue_screen.dart';
import 'package:book_heaven/features/catalogue/http_book_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('catalogue retries one connection failure before showing Retry', (
    tester,
  ) async {
    var requests = 0;
    final client = MockClient((_) async {
      requests++;
      if (requests <= 2) {
        throw const SocketException('Offline');
      }
      return http.Response(
        '{"numFound":1,"docs":[{"key":"/works/OL1W","title":"Dune"}]}',
        200,
      );
    });
    addTearDown(client.close);
    final repository = HttpBookRepository(
      ApiClient(client, host: 'example.com'),
    );
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CatalogueModel(repository),
        child: const MaterialApp(home: CatalogueScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(requests, 2);
    expect(find.text('Offline. Check your connection.'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(requests, 3);
    expect(find.text('Dune'), findsOneWidget);
  });
}
