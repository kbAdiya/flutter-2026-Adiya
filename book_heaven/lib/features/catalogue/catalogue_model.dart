import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_details.dart';
import 'book_repository.dart';
import 'catalogue_category.dart';

enum CatalogueStatus { loading, data, empty, error }

class CatalogueModel extends ChangeNotifier {
  CatalogueModel(this._repository);

  final BookRepository _repository;

  CatalogueStatus status = CatalogueStatus.loading;
  List<Book> books = const [];
  ApiException? error;
  bool fromCache = false;
  String _query = '';
  CatalogueCategory _category = CatalogueCategory.all;
  int _page = 1;
  bool _hasNextPage = false;
  int _requestNumber = 0;

  CatalogueCategory get category => _category;
  int get page => _page;
  bool get canGoBack =>
      status != CatalogueStatus.loading && !fromCache && _page > 1;
  bool get canGoNext => status == CatalogueStatus.data && _hasNextPage;

  Future<BookDetails> loadDetails(Book book) => _repository.getDetails(book);

  Future<void> loadInitial() => _loadPage(retryConnection: true);

  Future<void> clearSearch({CatalogueCategory? category}) {
    _page = 1;
    return load(searchQuery: '', category: category);
  }

  Future<void> load({String? searchQuery, CatalogueCategory? category}) {
    final String nextQuery = searchQuery?.trim() ?? _query;
    final CatalogueCategory nextCategory = category ?? _category;
    if (nextQuery != _query || nextCategory != _category) {
      _page = 1;
    }
    _query = nextQuery;
    _category = nextCategory;
    return _loadPage();
  }

  Future<void> previousPage() async {
    if (!canGoBack) {
      return;
    }
    _page--;
    await _loadPage();
  }

  Future<void> nextPage() async {
    if (!canGoNext) {
      return;
    }
    _page++;
    await _loadPage();
  }

  Future<void> _loadPage({bool retryConnection = false}) async {
    final int currentRequest = ++_requestNumber;
    final String requestedQuery = _query;
    final CatalogueCategory requestedCategory = _category;
    final int requestedPage = _page;

    Future<BookPage> search() => _repository.search(
      requestedQuery,
      category: requestedCategory,
      page: requestedPage,
    );

    status = CatalogueStatus.loading;
    error = null;
    fromCache = false;
    notifyListeners();

    try {
      BookPage result;
      try {
        result = await search();
      } on NoConnectionException {
        if (!retryConnection) {
          rethrow;
        }
        await Future<void>.delayed(const Duration(milliseconds: 500));
        if (currentRequest != _requestNumber) {
          return;
        }
        result = await search();
      }
      if (currentRequest != _requestNumber) {
        return;
      }
      books = result.books;
      fromCache = result.fromCache;
      _hasNextPage = result.hasNextPage;
      status = books.isEmpty ? CatalogueStatus.empty : CatalogueStatus.data;
    } on ApiException catch (exception) {
      if (currentRequest != _requestNumber) {
        return;
      }
      error = exception;
      status = CatalogueStatus.error;
    }

    notifyListeners();
  }

  @override
  void dispose() {
    // Ignore pending results once the provider disposes this model.
    _requestNumber++;
    super.dispose();
  }
}
