import 'package:book_heaven/features/catalogue/catalogue_model.dart';
import 'package:book_heaven/features/catalogue/catalogue_screen.dart';
import 'package:book_heaven/features/catalogue/fake_book_repository.dart';
import 'package:book_heaven/features/library/fake_saved_book_repository.dart';
import 'package:book_heaven/features/library/library_model.dart';
import 'package:book_heaven/features/library/library_screen.dart';
import 'package:book_heaven/features/library/saved_book.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('a book can be saved from the catalogue and removed offline', (
    tester,
  ) async {
    final repository = FakeSavedBookRepository();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => CatalogueModel(FakeBookRepository()),
          ),
          ChangeNotifierProvider(
            create: (_) => LibraryModel(repository)..load(),
          ),
        ],
        child: const MaterialApp(home: CatalogueScreen()),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.textContaining('Harry Potter'));
    await tap(find.widgetWithText(FilledButton, 'Add to My Library'));
    await tap(find.widgetWithText(FilledButton, 'Save'));
    expect(await repository.getAll(), hasLength(1));

    await tap(find.byTooltip('Back'));
    await tap(find.byTooltip('My Library'));
    await tap(find.textContaining('Harry Potter'));
    await tap(find.widgetWithText(OutlinedButton, 'Delete'));
    expect(await repository.getAll(), hasLength(1));

    await tap(find.widgetWithText(TextButton, 'Remove'));
    expect(find.text('Your library is empty.'), findsOneWidget);
  });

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
