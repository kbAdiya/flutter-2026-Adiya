import 'package:book_heaven/features/library/fake_saved_book_repository.dart';
import 'package:book_heaven/features/library/library_model.dart';
import 'package:book_heaven/features/library/saved_book.dart';
import 'package:book_heaven/features/library/saved_book_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('rejects an out-of-range rating before saving', (tester) async {
    final repository = FakeSavedBookRepository();
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LibraryModel(repository),
        child: const MaterialApp(
          home: SavedBookFormScreen(
            book: SavedBook(bookId: 'OL1W', title: 'Dune'),
          ),
        ),
      ),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Rating (1–5)'),
      '6',
    );
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a rating from 1 to 5.'), findsOneWidget);
    expect(await repository.getAll(), isEmpty);
  });
}
