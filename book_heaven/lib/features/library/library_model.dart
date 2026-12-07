import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../catalogue/book.dart';
import '../catalogue/book_details.dart';
import 'duplicate_saved_book_exception.dart';
import 'library_book.dart';
import 'saved_book.dart';
import 'saved_book_repository.dart';

class LibraryModel extends ChangeNotifier {
  LibraryModel(this._repository);

  final SavedBookRepository _repository;
  final Set<String> _creating = {};

  List<SavedBook> books = const [];
  bool loading = false;
  ApiException? error;
  bool _disposed = false;
  Future<void>? _loadRequest;

  String _bookKey(String id) => Book.workPathFor(id) ?? id;

  bool containsBook(String bookId) {
    final key = _bookKey(bookId);
    return books.any((book) => _bookKey(book.bookId) == key);
  }

  Future<void> load() {
    return _loadRequest ??= _load().whenComplete(() {
      _loadRequest = null;
    });
  }

  Future<SavedBook> save(SavedBook draft) async {
    await _loadRequest;
    final SavedBook saved;
    if (draft.id.isEmpty) {
      saved = await _createUnique(draft);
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

  Future<SavedBook> _createUnique(SavedBook draft) async {
    final key = _bookKey(draft.bookId);
    if (!_creating.add(key)) {
      throw const DuplicateSavedBookException();
    }
    try {
      // The server may have a newer copy than the list shown on this device.
      final currentBooks = await _repository.getAll();
      for (final book in currentBooks) {
        if (_bookKey(book.bookId) == key) {
          if (!containsBook(book.bookId)) {
            books = [book, ...books];
            if (!_disposed) {
              notifyListeners();
            }
          }
          throw const DuplicateSavedBookException();
        }
      }
      return await _repository.create(draft);
    } finally {
      _creating.remove(key);
    }
  }

  Future<LibraryBook> loadDetails(
    String id,
    Future<BookDetails> Function(Book) loadCatalogueDetails,
  ) async {
    final saved = await _repository.getById(id);
    try {
      final details = await loadCatalogueDetails(
        Book(key: saved.bookId, title: saved.title),
      );
      return LibraryBook(saved: saved, catalogueDetails: details);
    } on ApiException catch (error) {
      return LibraryBook(saved: saved, catalogueError: error);
    }
  }

  Future<void> delete(String id) async {
    await _loadRequest;
    await _repository.delete(id);
    books = [
      for (final book in books)
        if (book.id != id) book,
    ];
    if (!_disposed) {
      notifyListeners();
    }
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
