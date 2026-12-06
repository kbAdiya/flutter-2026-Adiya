import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_repository.dart';

enum CatalogueStatus { loading, data, empty, error }

class CatalogueModel extends ChangeNotifier {
  CatalogueModel(this._repository);

  static const String initialQuery = 'harry';

  final BookRepository _repository;

  CatalogueStatus status = CatalogueStatus.loading;
  List<Book> books = const [];
  ApiException? error;
  String query = initialQuery;
  int _requestNumber = 0;

  Future<void> load({String? searchQuery}) async {
    if (searchQuery != null) {
      query = searchQuery;
    }

    final int currentRequest = ++_requestNumber;
    final String requestedQuery = query;
    status = CatalogueStatus.loading;
    error = null;
    notifyListeners();

    try {
      final List<Book> result = await _repository.search(requestedQuery);
      if (currentRequest != _requestNumber) {
        return;
      }
      books = result;
      status = result.isEmpty ? CatalogueStatus.empty : CatalogueStatus.data;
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
