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
      throw BadResponseException.invalidField('Open Library work response');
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

    if (data is! Map<String, dynamic>) {
      throw BadResponseException.invalidField('Open Library search response');
    }
    final rawBooks = data['docs'];
    if (rawBooks is! List<dynamic>) {
      throw BadResponseException.invalidField('docs');
    }
    final List<Book> books = [];
    for (final rawBook in rawBooks) {
      if (rawBook is! Map<String, dynamic>) {
        throw BadResponseException.invalidField('docs');
      }
      books.add(Book.fromJson(rawBook));
    }
    final totalField =
        data['numFound'] == null && data.containsKey('num_found')
        ? 'num_found'
        : 'numFound';
    final total = data[totalField];
    if (total is! num || !total.isFinite) {
      throw BadResponseException.invalidField(totalField);
    }
    final totalIsExact = data['numFoundExact'];
    if (totalIsExact is! bool?) {
      throw BadResponseException.invalidField('numFoundExact');
    }
    final bool hasNextPage =
        books.length == limit && (page * limit < total || totalIsExact == false);
    return (books: books, hasNextPage: hasNextPage, fromCache: false);
  }
}
