import 'package:book_heaven/core/api/api_exception.dart';
import 'package:book_heaven/features/catalogue/book_details.dart';
import 'package:book_heaven/features/library/fake_saved_book_repository.dart';
import 'package:book_heaven/features/library/library_model.dart';
import 'package:book_heaven/features/library/saved_book.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('joins a saved book with its catalogue description', () async {
    final repository = FakeSavedBookRepository();
    final saved = await repository.create(
      const SavedBook(bookId: 'OL1W', title: 'Dune', notes: 'Read again'),
    );
    final model = LibraryModel(repository);
    addTearDown(model.dispose);

    final book = await model.loadDetails(saved.id, (catalogueBook) async {
      expect(catalogueBook.key, saved.bookId);
      return BookDetails.fromJson({
        'description': {'value': 'A story set on Arrakis.'},
      });
    });
    expect(book.saved.notes, 'Read again');
    expect(book.description, 'A story set on Arrakis.');

    final missing = await model.loadDetails(
      saved.id,
      (_) async => throw const NotFoundException(),
    );
    expect(missing.saved.title, 'Dune');
    expect(missing.catalogueDetails, isNull);
    expect(missing.catalogueError, isA<NotFoundException>());
  });
}
