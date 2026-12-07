import 'package:book_heaven/core/api/api_exception.dart';
import 'package:book_heaven/features/catalogue/book.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Book reads valid JSON and rejects an invalid ID', () {
    final json = {'key': '/works/OL1W', 'title': 'Dune'};

    final book = Book.fromJson(json);
    expect(book.toJson()['title'], 'Dune');
    expect(book.coverId, isNull);

    expect(
      () => Book.fromJson({...json, 'key': 123}),
      throwsA(
        isA<BadResponseException>().having(
          (error) => error.field,
          'field',
          'key',
        ),
      ),
    );
  });
}
