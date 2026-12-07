import '../../core/api/api_exception.dart';
import 'reading_status.dart';

class SavedBook {
  const SavedBook({
    this.id = '',
    required this.bookId,
    required this.title,
    this.status = ReadingStatus.wantToRead,
    this.rating,
    this.notes = '',
    this.startedAt,
    this.finishedAt,
    this.createdAt,
  });

  final String id;
  final String bookId;
  final String title;
  final ReadingStatus status;
  final int? rating;
  final String notes;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final DateTime? createdAt;

  factory SavedBook.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String) {
      throw BadResponseException.invalidField('id');
    }
    final bookId = json['bookId'];
    if (bookId is! String) {
      throw BadResponseException.invalidField('bookId');
    }
    final title = json['title'];
    if (title is! String) {
      throw BadResponseException.invalidField('title');
    }
    final status = json['status'];
    if (status is! String) {
      throw BadResponseException.invalidField('status');
    }
    final rawRating = json['rating'];
    if (rawRating is! num? || (rawRating != null && !rawRating.isFinite)) {
      throw BadResponseException.invalidField('rating');
    }
    final notes = json['notes'];
    if (notes is! String?) {
      throw BadResponseException.invalidField('notes');
    }
    final rating = rawRating?.toInt();
    return SavedBook(
      id: id,
      bookId: bookId,
      title: title,
      status: ReadingStatus.values.firstWhere(
        (value) => value.label == status || value.name == status,
        orElse: () => throw BadResponseException.invalidField('status'),
      ),
      rating: rating == 0 ? null : rating,
      notes: notes ?? '',
      startedAt: _readDate(json['startedAt'], 'startedAt'),
      finishedAt: _readDate(json['finishedAt'], 'finishedAt'),
      createdAt: _readDate(json['createdAt'], 'createdAt'),
    );
  }

  static DateTime? _readDate(Object? value, String field) {
    if (value == null || value == '') {
      return null;
    }
    if (value is num) {
      final milliseconds = value.abs() < 100000000000 ? value * 1000 : value;
      if (milliseconds.abs() <= 8640000000000000) {
        return DateTime.fromMillisecondsSinceEpoch(
          milliseconds.toInt(),
          isUtc: true,
        );
      }
    } else if (value is String) {
      final date = DateTime.tryParse(value);
      if (date != null) {
        return date;
      }
    }
    throw BadResponseException.invalidField(field);
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    'bookId': bookId,
    'title': title,
    'status': status.label,
    'rating': rating,
    'notes': notes,
    'startedAt': startedAt?.toIso8601String(),
    'finishedAt': finishedAt?.toIso8601String(),
    if (createdAt != null) 'createdAt': createdAt?.toIso8601String(),
  };

  SavedBook copyWith({String? id, DateTime? createdAt}) {
    return SavedBook(
      id: id ?? this.id,
      bookId: bookId,
      title: title,
      status: status,
      rating: rating,
      notes: notes,
      startedAt: startedAt,
      finishedAt: finishedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
