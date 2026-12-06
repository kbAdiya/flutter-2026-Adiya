import 'package:flutter_test/flutter_test.dart';
import 'package:book_heaven/core/api/api_exception.dart';
import 'package:book_heaven/features/catalogue/book.dart';

void main() {
  test('Book.fromJson reads nullable and array fields', () {
    final Book book = Book.fromJson(<String, dynamic>{
      'key': '/works/OL1W',
      'title': 'Example',
      'author_name': <String>['Author'],
      'first_publish_year': 1997,
    });
    expect(book.title, 'Example');
    expect(book.authors, <String>['Author']);
    expect(book.coverId, isNull);
  });

  test('Book JSON round-trip', () {
    const Book original = Book(key: '/works/OL1W', title: 'Example');
    final Book recovered = Book.fromJson(original.toJson());
    expect(recovered.title, original.title);
    expect(recovered.key, original.key);
  });

  test('Bad Book field type maps to BadResponseException', () {
    expect(
      () => Book.fromJson(<String, dynamic>{'key': 123, 'title': 'Example'}),
      throwsA(isA<BadResponseException>()),
    );
  });

  test('Wrong author element type is rejected during parsing', () {
    expect(
      () => Book.fromJson({
        'key': '/works/OL1W',
        'title': 'Example',
        'author_name': ['Author', 42],
      }),
      throwsA(isA<BadResponseException>()),
    );
  });
}
