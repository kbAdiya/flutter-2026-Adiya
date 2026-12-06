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
  Future<void>? _loadRequest;

  Future<void> load() {
    return _loadRequest ??= _load().whenComplete(() {
      _loadRequest = null;
    });
  }

  Future<SavedBook> save(SavedBook draft) async {
    await _loadRequest;
    final SavedBook saved;
    if (draft.id.isEmpty) {
      saved = await _repository.create(draft);
      books = [saved, ...books];
    } else {
      saved = await _repository.update(draft);
      books = [
        for (final book in books)
          if (book.id == saved.id) saved else book,
      ];
    }
    if (!_disposed) {
      notifyListeners();
    }
    return saved;
  }

  Future<void> _load() async {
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
