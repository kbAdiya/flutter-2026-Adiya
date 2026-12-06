import 'package:book_heaven/core/api/api_exception.dart';
import 'package:book_heaven/features/catalogue/book.dart';
import 'package:book_heaven/features/catalogue/book_details.dart';
import 'package:book_heaven/features/catalogue/book_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('keeps the book summary visible and retries a failed request', (
    tester,
  ) async {
    var requests = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: BookDetailsScreen(
          book: const Book(key: 'OL1W', title: 'Sample book'),
          loadDetails: (_) async {
            requests++;
            if (requests == 1) {
              throw const NoConnectionException();
            }
            return const BookDetails(description: 'A short description.');
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sample book'), findsOneWidget);
    expect(find.text('Offline. Check your connection.'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(requests, 2);
    expect(find.text('A short description.'), findsOneWidget);
  });
}
