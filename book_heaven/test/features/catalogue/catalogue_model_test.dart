import 'package:flutter_test/flutter_test.dart';
import 'package:book_heaven/features/catalogue/catalogue_model.dart';
import 'package:book_heaven/features/catalogue/fake_book_repository.dart';

void main() {
  test('catalogue model loads fake books', () async {
    final model = CatalogueModel(FakeBookRepository());
    addTearDown(model.dispose);

    await model.load(searchQuery: 'Harry');

    expect(model.status, CatalogueStatus.data);
    expect(model.books, isNotEmpty);
  });

  test('catalogue model supports empty results', () async {
    final model = CatalogueModel(FakeBookRepository());
    addTearDown(model.dispose);

    await model.load(searchQuery: 'unfindable-title');

    expect(model.status, CatalogueStatus.empty);
  });

  test('retry uses the last search after a repository failure', () async {
    final repository = FakeBookRepository(shouldFail: true);
    final model = CatalogueModel(repository);
    addTearDown(model.dispose);

    await model.load(searchQuery: 'Austen');
    expect(model.status, CatalogueStatus.error);

    repository.shouldFail = false;
    await model.load();

    expect(model.status, CatalogueStatus.data);
    expect(model.books.single.title, 'Pride and Prejudice');
  });
}
