import '../../core/api/api_exception.dart';
import '../catalogue/book_details.dart';
import 'saved_book.dart';

class LibraryBook {
  const LibraryBook({
    required this.saved,
    this.catalogueDetails,
    this.catalogueError,
  });

  final SavedBook saved;
  final BookDetails? catalogueDetails;
  final ApiException? catalogueError;

  String get description {
    if (catalogueDetails == null) {
      return 'Catalogue details are unavailable.';
    }
    return catalogueDetails?.description ?? 'No catalogue description.';
  }
}
