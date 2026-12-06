import 'package:book_heaven/features/library/fake_saved_book_repository.dart';
import 'package:book_heaven/features/library/reading_status.dart';
import 'package:book_heaven/features/library/saved_book.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('saved book JSON keeps its status and dates', () {
    final book = SavedBook.fromJson({
      'id': '1',
      'bookId': '/works/OL1W',
      'title': 'Dune',
      'status': 'Reading',
      'rating': 4,
      'startedAt': '2026-12-01T00:00:00.000Z',
    });

    final copy = SavedBook.fromJson(book.toJson());
    expect(copy.status, ReadingStatus.reading);
    expect(copy.rating, 4);
    expect(copy.startedAt, DateTime.utc(2026, 12, 1));
    expect(copy.finishedAt, isNull);
  });

  test('fake library creates, updates and deletes a book', () async {
    final repository = FakeSavedBookRepository();
    final book = await repository.create(
      const SavedBook(bookId: '/works/OL1W', title: 'Dune'),
    );
    final updated = SavedBook(
      id: book.id,
      bookId: book.bookId,
      title: book.title,
      status: ReadingStatus.finished,
    );
    await repository.update(updated);
    expect((await repository.getById(book.id)).status, ReadingStatus.finished);

    await repository.delete(book.id);
    expect(await repository.getAll(), isEmpty);
  });
}
