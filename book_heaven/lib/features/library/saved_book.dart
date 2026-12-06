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
    final status = json['status'] as String;
    final rating = (json['rating'] as num?)?.toInt();
    return SavedBook(
      id: json['id'] as String,
      bookId: json['bookId'] as String,
      title: json['title'] as String,
      status: ReadingStatus.values.firstWhere(
        (value) => value.label == status || value.name == status,
        orElse: () => throw FormatException('Unknown status: $status'),
      ),
      rating: rating == 0 ? null : rating,
      notes: json['notes'] as String? ?? '',
      startedAt: _readDate(json['startedAt']),
      finishedAt: _readDate(json['finishedAt']),
      createdAt: _readDate(json['createdAt']),
    );
  }

  static DateTime? _readDate(Object? value) {
    if (value == null || value == '') {
      return null;
    }
    if (value is num) {
      final milliseconds = value.abs() < 100000000000 ? value * 1000 : value;
      return DateTime.fromMillisecondsSinceEpoch(
        milliseconds.toInt(),
        isUtc: true,
      );
    }
    return DateTime.parse(value as String);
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
