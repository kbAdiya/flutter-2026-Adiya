import 'package:book_heaven/features/catalogue/catalogue_model.dart';
import 'package:book_heaven/features/catalogue/catalogue_screen.dart';
import 'package:book_heaven/features/catalogue/fake_book_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Retry reloads the catalogue after an error', (tester) async {
    final repository = FakeBookRepository(shouldFail: true);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CatalogueModel(repository),
        child: const MaterialApp(home: CatalogueScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Invalid server response.'), findsOneWidget);

    repository.shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Harry Potter'), findsOneWidget);
  });
}
