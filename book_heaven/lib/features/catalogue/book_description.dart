import '../../core/api/api_exception.dart';

class BookDescription {
  const BookDescription(this.value);

  final String value;

  factory BookDescription.fromJson(Map<String, dynamic> json) {
    final value = json['value'];
    if (value is! String) {
      throw const BadResponseException('description.value');
    }
    return BookDescription(value);
  }

  Map<String, dynamic> toJson() => {'value': value};

  BookDescription copyWith({String? value}) {
    return BookDescription(value ?? this.value);
  }
}
