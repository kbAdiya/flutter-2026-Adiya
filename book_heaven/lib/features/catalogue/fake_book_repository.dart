import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_description.dart';
import 'book_details.dart';
import 'book_repository.dart';
import 'catalogue_category.dart';

class FakeBookRepository implements BookRepository {
  FakeBookRepository({this.shouldFail = false});

  bool shouldFail;

  final List<Book> _books = [
    const Book(
      key: '/works/OL82563W',
      title: "Harry Potter and the Philosopher's Stone",
      authors: ['J. K. Rowling'],
      firstPublishYear: 1997,
      editionCount: 401,
    ),
    const Book(
      key: '/works/OL45883W',
      title: 'Pride and Prejudice',
      authors: ['Jane Austen'],
      firstPublishYear: 1813,
    ),
    const Book(
      key: '/works/OL27448W',
      title: 'The Great Gatsby',
      authors: ['F. Scott Fitzgerald'],
      firstPublishYear: 1925,
    ),
    const Book(
      key: '/fake/vol-1',
      title: 'The Hobbit',
      authors: ['J. R. R. Tolkien'],
    ),
    const Book(
      key: '/fake/vol-2',
      title: 'A Wizard of Earthsea',
      authors: ['Ursula K. Le Guin'],
    ),
    const Book(
      key: '/fake/vol-3',
      title: 'Howl’s Moving Castle',
      authors: ['Diana Wynne Jones'],
    ),
    const Book(
      key: '/fake/vol-4',
      title: 'The Last Unicorn',
      authors: ['Peter S. Beagle'],
    ),
    const Book(
      key: '/fake/vol-5',
      title: 'The Night Circus',
      authors: ['Erin Morgenstern'],
    ),
    const Book(
      key: '/fake/vol-6',
      title: 'Jane Eyre',
      authors: ['Charlotte Brontë'],
    ),
    const Book(
      key: '/fake/vol-7',
      title: 'North and South',
      authors: ['Elizabeth Gaskell'],
    ),
    const Book(
      key: '/fake/vol-8',
      title: 'The Notebook',
      authors: ['Nicholas Sparks'],
    ),
    const Book(
      key: '/fake/vol-9',
      title: 'Red, White & Royal Blue',
      authors: ['Casey McQuiston'],
    ),
    const Book(
      key: '/fake/vol-10',
      title: 'Book Lovers',
      authors: ['Emily Henry'],
    ),
    const Book(
      key: '/fake/vol-11',
      title: 'The Hound of the Baskervilles',
      authors: ['Arthur Conan Doyle'],
    ),
    const Book(
      key: '/fake/vol-12',
      title: 'The Moonstone',
      authors: ['Wilkie Collins'],
    ),
    const Book(
      key: '/fake/vol-13',
      title: 'The Big Sleep',
      authors: ['Raymond Chandler'],
    ),
    const Book(
      key: '/fake/vol-14',
      title: 'Murder on the Orient Express',
      authors: ['Agatha Christie'],
    ),
    const Book(
      key: '/fake/vol-15',
      title: 'The Thursday Murder Club',
      authors: ['Richard Osman'],
    ),
    const Book(key: '/fake/vol-16', title: 'Dune', authors: ['Frank Herbert']),
    const Book(
      key: '/fake/vol-17',
      title: 'Foundation',
      authors: ['Isaac Asimov'],
    ),
    const Book(
      key: '/fake/vol-18',
      title: 'The Time Machine',
      authors: ['H. G. Wells'],
    ),
    const Book(
      key: '/fake/vol-19',
      title: 'The Martian',
      authors: ['Andy Weir'],
    ),
    const Book(
      key: '/fake/vol-20',
      title: 'The Left Hand of Darkness',
      authors: ['Ursula K. Le Guin'],
    ),
    const Book(key: '/fake/vol-21', title: 'Cosmos', authors: ['Carl Sagan']),
  ];

  final Map<String, CatalogueCategory> _genres = {
    '/works/OL82563W': CatalogueCategory.fantasy,
    '/works/OL45883W': CatalogueCategory.romance,
    '/works/OL27448W': CatalogueCategory.all,

    '/fake/vol-1': CatalogueCategory.fantasy,
    '/fake/vol-2': CatalogueCategory.fantasy,
    '/fake/vol-3': CatalogueCategory.fantasy,
    '/fake/vol-4': CatalogueCategory.fantasy,
    '/fake/vol-5': CatalogueCategory.fantasy,

    '/fake/vol-6': CatalogueCategory.romance,
    '/fake/vol-7': CatalogueCategory.romance,
    '/fake/vol-8': CatalogueCategory.romance,
    '/fake/vol-9': CatalogueCategory.romance,
    '/fake/vol-10': CatalogueCategory.romance,

    '/fake/vol-11': CatalogueCategory.mystery,
    '/fake/vol-12': CatalogueCategory.mystery,
    '/fake/vol-13': CatalogueCategory.mystery,
    '/fake/vol-14': CatalogueCategory.mystery,
    '/fake/vol-15': CatalogueCategory.mystery,

    '/fake/vol-16': CatalogueCategory.sciFi,
    '/fake/vol-17': CatalogueCategory.sciFi,
    '/fake/vol-18': CatalogueCategory.sciFi,
    '/fake/vol-19': CatalogueCategory.sciFi,
    '/fake/vol-20': CatalogueCategory.sciFi,
  };

  final Map<String, String> _descriptions = {
    '/works/OL82563W': 'Harry discovers that he is a wizard and begins his first year at Hogwarts.',

    '/works/OL45883W': 'Elizabeth Bennet and Mr. Darcy reconsider their first impressions of each other.',

    '/works/OL27448W': 'Nick Carraway meets a wealthy neighbor whose parties hide a longing for the past.',
  };

  void _simulateRequest() {
    if (shouldFail) {
      throw const BadResponseException('fake response');
    }
  }

  @override
  Future<BookDetails> getDetails(Book book) async {
    _simulateRequest();

    final description = _descriptions[book.key];

    BookDescription? bookDescription;

    if (description != null) {
      bookDescription = BookDescription(description);
    }

    return BookDetails(bookDescription: bookDescription);
  }

  @override
  Future<BookPage> search(
    String query, {
    CatalogueCategory category = CatalogueCategory.all,
    int page = 1,
  }) async {
    _simulateRequest();

    final String normalizedQuery = query.trim().toLowerCase();

    final List<Book> matches = [];

    for (final book in _books) {
      final genre = _genres[book.key];

      if (category != CatalogueCategory.all && genre != category) {
        continue;
      }

      if (normalizedQuery.isEmpty && genre == null) {
        continue;
      }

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
