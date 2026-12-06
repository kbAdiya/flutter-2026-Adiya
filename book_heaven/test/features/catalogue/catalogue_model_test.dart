import 'package:flutter_test/flutter_test.dart';
import 'package:book_heaven/features/catalogue/catalogue_model.dart';
import 'package:book_heaven/features/catalogue/catalogue_category.dart';
import 'package:book_heaven/features/catalogue/fake_book_repository.dart';

void main() {
  test('catalogue model supports empty results', () async {
    final model = CatalogueModel(FakeBookRepository());
    addTearDown(model.dispose);

    await model.load(searchQuery: 'unfindable-title');

    expect(model.status, CatalogueStatus.empty);
  });

  test('a failed request puts the catalogue in the error state', () async {
    final repository = FakeBookRepository(shouldFail: true);
    final model = CatalogueModel(repository);
    addTearDown(model.dispose);

    await model.load();
    expect(model.status, CatalogueStatus.error);
  });

  test(
    'next and previous replace the results and respect page limits',
    () async {
      final model = CatalogueModel(FakeBookRepository());
      addTearDown(model.dispose);

      await model.load();
      expect(model.status, CatalogueStatus.data);
      final firstPage = model.books;
      expect(firstPage, hasLength(20));
      expect(model.canGoBack, isFalse);
      expect(model.canGoNext, isTrue);

      await model.nextPage();
      expect(model.page, 2);
      expect(model.books, isNot(contains(firstPage.first)));
      expect(model.canGoNext, isFalse);

      await model.previousPage();
      expect(model.page, 1);
      expect(model.books, firstPage);
    },
  );

  test('changing search or category resets pagination', () async {
    final model = CatalogueModel(FakeBookRepository());
    addTearDown(model.dispose);
    await model.load();
    await model.nextPage();
    await model.load(searchQuery: 'Carl Sagan');
    expect(model.page, 1);
    expect(model.books.single.title, 'Cosmos');

    await model.load(searchQuery: '');
    await model.nextPage();
    await model.load(category: CatalogueCategory.sciFi);
    expect(model.page, 1);
    expect(model.books.map((book) => book.title), contains('Dune'));
  });
}
