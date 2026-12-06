import 'package:book_heaven/features/library/fake_saved_book_repository.dart';
import 'package:book_heaven/features/library/library_model.dart';
import 'package:book_heaven/features/library/library_screen.dart';
import 'package:book_heaven/features/library/saved_book.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Retry loads the library after an offline error', (tester) async {
    final repository = FakeSavedBookRepository();
    await repository.create(const SavedBook(bookId: 'OL1W', title: 'Dune'));
    repository.shouldFail = true;

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LibraryModel(repository)..load(),
        child: const MaterialApp(home: LibraryScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No internet connection'), findsOneWidget);

    repository.shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Dune'), findsOneWidget);
  });
}
