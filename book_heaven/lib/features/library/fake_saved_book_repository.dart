import '../../core/api/api_exception.dart';
import 'saved_book.dart';
import 'saved_book_repository.dart';

class FakeSavedBookRepository implements SavedBookRepository {
  FakeSavedBookRepository({this.shouldFail = false});

  bool shouldFail;
  final List<SavedBook> _books = [];
  int _nextId = 1;

  void _checkConnection() {
    if (shouldFail) {
      throw const NoConnectionException();
    }
  }

  int _findIndex(String id) {
    final index = _books.indexWhere((book) => book.id == id);
    if (index == -1) {
      throw const NotFoundException();
    }
    return index;
  }

  @override
  Future<List<SavedBook>> getAll() async {
    _checkConnection();
    return List.unmodifiable(_books);
  }

  @override
  Future<SavedBook> getById(String id) async {
    _checkConnection();
    return _books[_findIndex(id)];
  }

  @override
  Future<SavedBook> create(SavedBook book) async {
    _checkConnection();
    final saved = book.copyWith(
      id: '${_nextId++}',
      createdAt: DateTime.utc(2026, 1, 1),
    );
    _books.add(saved);
    return saved;
  }

  @override
  Future<SavedBook> update(SavedBook book) async {
    _checkConnection();
    _books[_findIndex(book.id)] = book;
    return book;
  }

  @override
  Future<void> delete(String id) async {
    _checkConnection();
    _books.removeAt(_findIndex(id));
  }
}
