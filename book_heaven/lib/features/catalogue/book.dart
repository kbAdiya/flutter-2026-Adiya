import '../../core/api/api_exception.dart';

class Book {
  const Book({
    required this.key,
    required this.title,
    this.authors = const <String>[],
    this.firstPublishYear,
    this.coverId,
    this.editionCount,
  });

  final String key;
  final String title;
  final List<String> authors;
  final int? firstPublishYear;
  final int? coverId;
  final int? editionCount;

  String? get workPath => workPathFor(key);

  static String? workPathFor(String key) {
    final id = RegExp(r'^(?:/works/)?(OL[0-9]+W)$').firstMatch(key)?.group(1);
    if (id == null) {
      return null;
    }
    return '/works/$id';
  }

  String get authorLabel {
    if (authors.isEmpty) {
      return 'Unknown author';
    }
    return authors.join(', ');
  }

  factory Book.fromJson(Map<String, dynamic> json) {
    final key = json['key'];
    if (key is! String) {
      throw BadResponseException.invalidField('key');
    }
    final title = json['title'];
    if (title is! String) {
      throw BadResponseException.invalidField('title');
    }
    final names = json['author_name'];
    if (names is! List<dynamic>?) {
      throw BadResponseException.invalidField('author_name');
    }
    if (names != null && names.any((name) => name is! String)) {
      throw BadResponseException.invalidField('author_name');
    }
    final year = json['first_publish_year'];
    if (year is! num? || (year != null && !year.isFinite)) {
      throw BadResponseException.invalidField('first_publish_year');
    }
    final cover = json['cover_i'];
    if (cover is! num? || (cover != null && !cover.isFinite)) {
      throw BadResponseException.invalidField('cover_i');
    }
    final editions = json['edition_count'];
    if (editions is! num? || (editions != null && !editions.isFinite)) {
      throw BadResponseException.invalidField('edition_count');
    }
    return Book(
      key: key,
      title: title,
      authors: List<String>.unmodifiable(names ?? const <String>[]),
      firstPublishYear: year?.toInt(),
      coverId: cover?.toInt(),
      editionCount: editions?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'key': key,
      'title': title,
      'author_name': authors,
      'first_publish_year': firstPublishYear,
      'cover_i': coverId,
      'edition_count': editionCount,
    };
  }

  Book copyWith({
    String? key,
    String? title,
    List<String>? authors,
    int? firstPublishYear,
    int? coverId,
    int? editionCount,
  }) {
    return Book(
      key: key ?? this.key,
      title: title ?? this.title,
      authors: authors ?? this.authors,
      firstPublishYear: firstPublishYear ?? this.firstPublishYear,
      coverId: coverId ?? this.coverId,
      editionCount: editionCount ?? this.editionCount,
    );
  }
}
