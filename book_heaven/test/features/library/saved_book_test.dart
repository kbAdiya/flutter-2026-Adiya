import 'package:book_heaven/features/library/reading_status.dart';
import 'package:book_heaven/features/library/saved_book.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('SavedBook reads valid JSON and rejects an invalid status', () {
    final json = {
      'id': '1',
      'bookId': '/works/OL1W',
      'title': 'Dune',
      'status': 'Reading',
      'rating': 4,
    };

    final book = SavedBook.fromJson(json);
    expect(book.status, ReadingStatus.reading);
    expect(book.toJson()['rating'], 4);
    expect(book.finishedAt, isNull);

    expect(
      () => SavedBook.fromJson({...json, 'status': 'Unknown'}),
      throwsFormatException,
    );
  });
}
