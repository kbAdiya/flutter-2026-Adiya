import 'package:flutter_test/flutter_test.dart';
import 'package:book_heaven/core/api/api_exception.dart';
import 'package:book_heaven/features/catalogue/book.dart';

void main() {
  test('reads and writes a book with an optional cover', () {
    final book = Book.fromJson({
      'key': '/works/OL1W',
      'title': 'Example',
      'author_name': <String>['Author'],
      'first_publish_year': 1997,
    });
    final saved = book.toJson();
    expect(saved['title'], 'Example');
    expect(saved['author_name'], ['Author']);
    expect(saved['cover_i'], isNull);
  });

  test('Bad Book field type maps to BadResponseException', () {
    expect(
      () => Book.fromJson(<String, dynamic>{'key': 123, 'title': 'Example'}),
      throwsA(isA<BadResponseException>()),
    );
  });
}
