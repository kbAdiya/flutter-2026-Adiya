import 'saved_book.dart';

abstract interface class SavedBookRepository {
  Future<List<SavedBook>> getAll();
  Future<SavedBook> getById(String id);
  Future<SavedBook> create(SavedBook book);
  Future<SavedBook> update(SavedBook book);
  Future<void> delete(String id);
}
