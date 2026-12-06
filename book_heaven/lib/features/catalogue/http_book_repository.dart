import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_repository.dart';

class HttpBookRepository implements BookRepository {
  HttpBookRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Book>> search(
    String query, {
    int page = 1,
    int limit = 10,
  }) async {
    final String trimmedQuery = query.trim();
    final data = await _api.get(
      '/search.json',
      queryParameters: {
        'q': trimmedQuery.isEmpty ? 'books' : trimmedQuery,
        'page': '$page',
        'limit': '$limit',
        'fields':
            'key,title,author_name,first_publish_year,cover_i,edition_count',
      },
    );

    try {
      final payload = data as Map<String, dynamic>;
      final rawBooks = payload['docs'] as List<dynamic>;
      final List<Book> books = [];
      for (final rawBook in rawBooks) {
        books.add(Book.fromJson(rawBook as Map<String, dynamic>));
      }
      return books;
    } on TypeError {
      throw const BadResponseException('docs/book fields');
    }
  }
}
