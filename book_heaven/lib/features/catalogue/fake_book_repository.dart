import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_description.dart';
import 'book_details.dart';
import 'book_repository.dart';
import 'catalogue_category.dart';

class FakeBookRepository implements BookRepository {
  FakeBookRepository({this.shouldFail = false});

  bool shouldFail;

  static const _descriptions = {
    '/works/OL82563W': 'Harry discovers that he is a wizard and begins his first year at Hogwarts.',
    '/works/OL45883W': 'Elizabeth Bennet and Mr. Darcy reconsider their first impressions of each other.',
    '/works/OL27448W': 'Nick Carraway meets a wealthy neighbor whose parties hide a longing for the past.',
  };

  @override
  Future<BookDetails> getDetails(Book book) async {
    if (shouldFail) {
      throw const BadResponseException('fake response');
    }
    final description = _descriptions[book.key];
    return BookDetails(
      bookDescription: description == null
          ? null
          : BookDescription(description),
    );
  }

  static final _books = <({Book book, CatalogueCategory? genre})>[
    (
      genre: CatalogueCategory.fantasy,
      book: const Book(
        key: '/works/OL82563W',
        title: "Harry Potter and the Philosopher's Stone",
        authors: <String>['J. K. Rowling'],
        firstPublishYear: 1997,
        editionCount: 401,
      ),
    ),
    (
      genre: CatalogueCategory.romance,
      book: const Book(
        key: '/works/OL45883W',
        title: 'Pride and Prejudice',
        authors: <String>['Jane Austen'],
        firstPublishYear: 1813,
      ),
    ),
    (
      genre: CatalogueCategory.all,
      book: const Book(
        key: '/works/OL27448W',
        title: 'The Great Gatsby',
        authors: <String>['F. Scott Fitzgerald'],
        firstPublishYear: 1925,
      ),
    ),
    for (final (index, sample) in _samples.indexed)
      (
        genre: sample.$1,
        book: Book(
          key: '/fake/vol-${index + 1}',
          title: sample.$2,
          authors: [sample.$3],
        ),
      ),
  ];

  static const _samples = [
    (CatalogueCategory.fantasy, 'The Hobbit', 'J. R. R. Tolkien'),
    (CatalogueCategory.fantasy, 'A Wizard of Earthsea', 'Ursula K. Le Guin'),
    (CatalogueCategory.fantasy, 'Howl’s Moving Castle', 'Diana Wynne Jones'),
    (CatalogueCategory.fantasy, 'The Last Unicorn', 'Peter S. Beagle'),
    (CatalogueCategory.fantasy, 'The Night Circus', 'Erin Morgenstern'),
    (CatalogueCategory.romance, 'Jane Eyre', 'Charlotte Brontë'),
    (CatalogueCategory.romance, 'North and South', 'Elizabeth Gaskell'),
    (CatalogueCategory.romance, 'The Notebook', 'Nicholas Sparks'),
    (CatalogueCategory.romance, 'Red, White & Royal Blue', 'Casey McQuiston'),
    (CatalogueCategory.romance, 'Book Lovers', 'Emily Henry'),
    (
      CatalogueCategory.mystery,
      'The Hound of the Baskervilles',
      'Arthur Conan Doyle',
    ),
    (CatalogueCategory.mystery, 'The Moonstone', 'Wilkie Collins'),
    (CatalogueCategory.mystery, 'The Big Sleep', 'Raymond Chandler'),
    (
      CatalogueCategory.mystery,
      'Murder on the Orient Express',
      'Agatha Christie',
    ),
    (CatalogueCategory.mystery, 'The Thursday Murder Club', 'Richard Osman'),
    (CatalogueCategory.sciFi, 'Dune', 'Frank Herbert'),
    (CatalogueCategory.sciFi, 'Foundation', 'Isaac Asimov'),
    (CatalogueCategory.sciFi, 'The Time Machine', 'H. G. Wells'),
    (CatalogueCategory.sciFi, 'The Martian', 'Andy Weir'),
    (CatalogueCategory.sciFi, 'The Left Hand of Darkness', 'Ursula K. Le Guin'),
    (null, 'Cosmos', 'Carl Sagan'),
  ];

  @override
  Future<BookPage> search(
    String query, {
    CatalogueCategory category = CatalogueCategory.all,
    int page = 1,
  }) async {
    if (shouldFail) {
      throw const BadResponseException('fake response');
    }
    final String normalizedQuery = query.trim().toLowerCase();
    final List<Book> matches = [];
    for (final entry in _books) {
      if (category != CatalogueCategory.all && entry.genre != category) {
        continue;
      }
      if (normalizedQuery.isEmpty && entry.genre == null) {
        continue;
      }
      final book = entry.book;
      if (normalizedQuery.isEmpty ||
          book.title.toLowerCase().contains(normalizedQuery) ||
          book.authorLabel.toLowerCase().contains(normalizedQuery)) {
        matches.add(book);
      }
    }
    const int limit = BookRepository.pageSize;
    final int start = (page - 1) * limit;
    return (
      books: matches.skip(start).take(limit).toList(),
      hasNextPage: start + limit < matches.length,
      fromCache: false,
    );
  }
}
