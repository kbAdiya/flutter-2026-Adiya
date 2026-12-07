import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_details.dart';
import 'book_repository.dart';
import 'catalogue_cache.dart';
import 'catalogue_category.dart';

class HttpBookRepository implements BookRepository {
  HttpBookRepository(this._api, [this._cache]);

  final ApiClient _api;
  final CatalogueCache? _cache;

  @override
  Future<BookDetails> getDetails(Book book) async {
    final path = book.workPath;
    if (path == null) {
      throw const BadResponseException('work key');
    }
    final data = await _api.get('$path.json');
    if (data is! Map<String, dynamic>) {
      throw const BadResponseException('work');
    }
    return BookDetails.fromJson(data);
  }

  @override
  Future<BookPage> search(
    String query, {
    CatalogueCategory category = CatalogueCategory.all,
    int page = 1,
  }) async {
    try {
      final result = await _search(query, category, page);
      await _cache?.save(result.books);
      return result;
    } on NoConnectionException {
      final saved = await _cache?.load();
      if (saved == null) {
        rethrow;
      }
      return (books: saved, hasNextPage: false, fromCache: true);
    }
  }

  Future<BookPage> _search(
    String query,
    CatalogueCategory category,
    int page,
  ) async {
    final String trimmedQuery = query.trim();
    final bool filterBySubject =
        trimmedQuery.isEmpty || category != CatalogueCategory.all;
    const int limit = BookRepository.pageSize;
    final data = await _api.get(
      '/search.json',
      queryParameters: {
        if (trimmedQuery.isNotEmpty) 'q': trimmedQuery,
        if (filterBySubject) 'subject': category.subject,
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
      final total = (payload['numFound'] ?? payload['num_found']) as num?;
      if (total == null) {
        throw const BadResponseException('numFound');
      }
      final bool hasNextPage =
          books.length == limit &&
          (page * limit < total || payload['numFoundExact'] == false);
      return (books: books, hasNextPage: hasNextPage, fromCache: false);
    } on TypeError {
      throw const BadResponseException('docs/book fields');
    }
  }
}
