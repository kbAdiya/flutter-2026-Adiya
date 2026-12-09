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
      throw BadResponseException.invalidField('works.key');
    }
    final data = await _api.get('$path.json');
    if (data is! Map<String, dynamic>) {
      throw BadResponseException.invalidField('works.response');
    }
    try {
      return BookDetails.fromJson(data);
    } on BadResponseException catch (error) {
      throw BadResponseException.invalidField('works.${error.field}');
    }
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
      throw BadResponseException.invalidField('search.response');
    }
    final rawBooks = data['docs'];
    if (rawBooks is! List<dynamic>) {
      throw BadResponseException.invalidField('search.docs');
    }
    final List<Book> books = [];
    for (final rawBook in rawBooks) {
      if (rawBook is! Map<String, dynamic>) {
        throw BadResponseException.invalidField('search.docs');
      }
      try {
        books.add(Book.fromJson(rawBook));
      } on BadResponseException catch (error) {
        throw BadResponseException.invalidField('search.docs.${error.field}');
      }
    }
    final totalField = data['numFound'] == null && data.containsKey('num_found')
        ? 'num_found'
        : 'numFound';
    final total = data[totalField];
    if (total is! num || !total.isFinite) {
      throw BadResponseException.invalidField('search.$totalField');
    }
    final totalIsExact = data['numFoundExact'];
    if (totalIsExact is! bool?) {
      throw BadResponseException.invalidField('search.numFoundExact');
    }
    final bool hasNextPage =
        books.length == limit &&
        (page * limit < total || totalIsExact == false);
    return (books: books, hasNextPage: hasNextPage, fromCache: false);
  }
}

//https://openlibrary.org/search.json?q=harry&page=1&limit=20&fields=key%2Ctitle%2Cauthor_name%2Cfirst_publish_year%2Ccover_i%2Cedition_count
// {
// "numFound": 145,
// "numFoundExact": true,
// "docs": [
// {
// "key": "/works/OL123W",
// "title": "Example Book",
// "author_name": ["Example Author"]
// },
// {
// "key": "/works/OL456W",
// "title": "Another Book"
// }
// ]
// }
