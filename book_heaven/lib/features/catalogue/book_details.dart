import '../../core/api/api_exception.dart';
import 'book_description.dart';

class BookDetails {
  const BookDetails({this.bookDescription, this.coverId});

  final BookDescription? bookDescription;
  final int? coverId;

  String? get description {
    final text = bookDescription?.value.trim();
    return text == '' ? null : text;
  }

  factory BookDetails.fromJson(Map<String, dynamic> json) {
    final rawDescription = json['description'];
    BookDescription? description;
    if (rawDescription is String) {
      description = BookDescription(rawDescription);
    } else if (rawDescription is Map<String, dynamic>) {
      description = BookDescription.fromJson(rawDescription);
    } else if (rawDescription != null) {
      throw const BadResponseException('description');
    }

    int? coverId;
    final covers = json['covers'];
    if (covers is! List<dynamic>?) {
      throw const BadResponseException('covers');
    }
    if (covers != null) {
      for (final cover in covers) {
        if (cover is num && cover > 0) {
          if (!cover.isFinite) {
            throw const BadResponseException('covers');
          }
          coverId = cover.toInt();
          break;
        }
      }
    }

    return BookDetails(bookDescription: description, coverId: coverId);
  }

  Map<String, dynamic> toJson() => {
    'description': bookDescription?.toJson(),
    'covers': [if (coverId != null) coverId],
  };

  BookDetails copyWith({String? description, int? coverId}) {
    return BookDetails(
      bookDescription: description == null
          ? bookDescription
          : BookDescription(description),
      coverId: coverId ?? this.coverId,
    );
  }
}
