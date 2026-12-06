import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'saved_book.dart';
import 'saved_book_repository.dart';

class LibraryModel extends ChangeNotifier {
  LibraryModel(this._repository);

  final SavedBookRepository _repository;

  List<SavedBook> books = const [];
  bool loading = false;
  ApiException? error;
  bool _disposed = false;

  Future<void> load() async {
    if (loading) {
      return;
    }
    loading = true;
    error = null;
    notifyListeners();

    try {
      books = await _repository.getAll();
    } on ApiException catch (exception) {
      error = exception;
    } finally {
      loading = false;
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
