import 'book.dart';

abstract interface class BookRepository {
  Future<List<Book>> search(String query, {int page = 1, int limit = 10});
}
