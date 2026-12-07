import 'book.dart';
import 'book_details.dart';
import 'catalogue_category.dart';

typedef BookPage = ({List<Book> books, bool hasNextPage, bool fromCache});

abstract interface class BookRepository {
  static const int pageSize = 20;

  Future<BookDetails> getDetails(Book book);

  Future<BookPage> search(
    String query, {
    CatalogueCategory category = CatalogueCategory.all,
    int page = 1,
  });
}
