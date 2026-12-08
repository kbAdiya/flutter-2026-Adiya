import 'package:book_heaven/core/api/api_exception.dart';
import 'package:book_heaven/features/catalogue/book_details.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads a nested or plain description and rejects a wrong type', () {
    final nested = BookDetails.fromJson({
      'description': {'value': 'A story set on Arrakis.'},
    });
    final plain = BookDetails.fromJson({
      'description': 'A story set on Arrakis.',
    });

    expect(nested.description, 'A story set on Arrakis.');
    expect(plain.description, nested.description);
    expect(
      BookDetails.fromJson(nested.toJson()).description,
      nested.description,
    );
    expect(
      () => BookDetails.fromJson({
        'description': {'value': 123},
      }),
      throwsA(
        isA<BadResponseException>().having(
          (error) => error.field,
          'field',
          'description.value',
        ),
      ),
    );
  });
}
