enum CatalogueCategory {
  all('All', 'fiction'),
  fantasy('Fantasy', 'fantasy'),
  romance('Romance', 'romance'),
  mystery('Mystery', 'mystery'),
  sciFi('Sci-Fi', 'science fiction');

  const CatalogueCategory(this.label, this.subject);

  final String label;
  final String subject;
}
