import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_repository.dart';

class FakeBookRepository implements BookRepository {
  FakeBookRepository({this.shouldFail = false});

  bool shouldFail;

  static const List<Book> _books = <Book>[
    Book(
      key: '/works/OL82563W',
      title: "Harry Potter and the Philosopher's Stone",
      authors: <String>['J. K. Rowling'],
      firstPublishYear: 1997,
      editionCount: 401,
    ),
    Book(
      key: '/works/OL45883W',
      title: 'Pride and Prejudice',
      authors: <String>['Jane Austen'],
      firstPublishYear: 1813,
    ),
    Book(
      key: '/works/OL27448W',
      title: 'The Great Gatsby',
      authors: <String>['F. Scott Fitzgerald'],
      firstPublishYear: 1925,
    ),
  ];

  @override
  Future<List<Book>> search(
    String query, {
    int page = 1,
    int limit = 10,
  }) async {
    if (shouldFail) {
      throw const BadResponseException('fake response');
    }
    final String normalizedQuery = query.trim().toLowerCase();
    final List<Book> matches = [];
    for (final book in _books) {
      if (normalizedQuery.isEmpty ||
          book.title.toLowerCase().contains(normalizedQuery) ||
          book.authorLabel.toLowerCase().contains(normalizedQuery)) {
        matches.add(book);
      }
    }
    final int start = (page - 1) * limit;
    if (start >= matches.length) {
      return <Book>[];
    }
    final int end = start + limit;
    return matches.sublist(start, end > matches.length ? matches.length : end);
  }
}
