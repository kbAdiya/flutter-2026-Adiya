import '../../core/api/api_exception.dart';

class BookDetails {
  const BookDetails({this.description, this.coverId});

  final String? description;
  final int? coverId;

  factory BookDetails.fromJson(Map<String, dynamic> json) {
    final description = json['description'];
    String? text;
    if (description is String) {
      text = description;
    } else if (description is Map<String, dynamic>) {
      final value = description['value'];
      if (value is! String) {
        throw BadResponseException.invalidField('description.value');
      }
      text = value;
    } else if (description != null) {
      throw BadResponseException.invalidField('description');
    }

    int? coverId;
    final covers = json['covers'];
    if (covers is! List<dynamic>?) {
      throw BadResponseException.invalidField('covers');
    }
    if (covers != null) {
      for (final cover in covers) {
        if (cover is num && cover > 0) {
          if (!cover.isFinite) {
            throw BadResponseException.invalidField('covers');
          }
          coverId = cover.toInt();
          break;
        }
      }
    }

    final trimmed = text?.trim();
    return BookDetails(
      description: trimmed == '' ? null : trimmed,
      coverId: coverId,
    );
  }

  Map<String, dynamic> toJson() => {
    'description': description,
    'covers': [if (coverId != null) coverId],
  };

  BookDetails copyWith({String? description, int? coverId}) {
    return BookDetails(
      description: description ?? this.description,
      coverId: coverId ?? this.coverId,
    );
  }
}
