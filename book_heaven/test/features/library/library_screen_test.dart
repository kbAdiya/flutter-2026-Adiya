import 'package:book_heaven/features/catalogue/book.dart';
import 'package:book_heaven/features/catalogue/book_details.dart';
import 'package:book_heaven/features/catalogue/book_details_screen.dart';
import 'package:book_heaven/features/library/duplicate_saved_book_exception.dart';
import 'package:book_heaven/features/library/fake_saved_book_repository.dart';
import 'package:book_heaven/features/library/library_model.dart';
import 'package:book_heaven/features/library/library_screen.dart';
import 'package:book_heaven/features/library/saved_book.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets(
    'Retry restores the library and an existing book cannot be added',
    (tester) async {
      final repository = FakeSavedBookRepository();
      await repository.create(const SavedBook(bookId: 'OL1W', title: 'Dune'));
      repository.shouldFail = true;
      final library = LibraryModel(repository);
      addTearDown(library.dispose);

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: library,
          child: const MaterialApp(home: LibraryScreen()),
        ),
      );
      await library.load();
      await tester.pumpAndSettle();
      expect(find.text('No internet connection'), findsOneWidget);

      repository.shouldFail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('Dune'), findsOneWidget);

      await expectLater(
        library.save(const SavedBook(bookId: '/works/OL1W', title: 'Dune')),
        throwsA(isA<DuplicateSavedBookException>()),
      );
      expect(await repository.getAll(), hasLength(1));

      final context = tester.element(find.byType(LibraryScreen));
      final route = MaterialPageRoute<void>(
        builder: (_) => BookDetailsScreen(
          book: const Book(key: '/works/OL1W', title: 'Dune'),
          loadDetails: (_) async => const BookDetails(),
        ),
      );
      final pageClosed = Navigator.of(context).push(route);
      await tester.pumpAndSettle();
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Already in My Library'),
      );
      expect(button.onPressed, isNull);
      Navigator.of(context).pop();
      await tester.pumpAndSettle();
      await pageClosed;
    },
  );
}
