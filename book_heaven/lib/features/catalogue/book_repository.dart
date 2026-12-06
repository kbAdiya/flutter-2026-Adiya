import 'book.dart';
import 'catalogue_category.dart';

typedef BookPage = ({List<Book> books, bool hasNextPage});

abstract interface class BookRepository {
  static const int pageSize = 20;

  Future<BookPage> search(
    String query, {
    CatalogueCategory category = CatalogueCategory.all,
    int page = 1,
  });
}
