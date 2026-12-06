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
    try {
      final dynamic namesValue = json['author_name'];
      List<String> names = <String>[];
      if (namesValue != null) {
        names = List<String>.unmodifiable(namesValue as List<dynamic>);
      }
      return Book(
        key: json['key'] as String,
        title: json['title'] as String,
        authors: names,
        firstPublishYear: (json['first_publish_year'] as num?)?.toInt(),
        coverId: (json['cover_i'] as num?)?.toInt(),
        editionCount: (json['edition_count'] as num?)?.toInt(),
      );
    } on TypeError {
      throw const BadResponseException('Book fields');
    }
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
