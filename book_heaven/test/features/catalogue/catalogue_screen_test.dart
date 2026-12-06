import 'package:book_heaven/features/catalogue/catalogue_model.dart';
import 'package:book_heaven/features/catalogue/catalogue_screen.dart';
import 'package:book_heaven/features/catalogue/fake_book_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets(
    'pages in place and resets to page one after a debounced search',
    (tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => CatalogueModel(FakeBookRepository()),
          child: const MaterialApp(home: CatalogueScreen()),
        ),
      );
      await tester.pumpAndSettle();
      final previous = find.widgetWithText(OutlinedButton, 'Previous');
      final next = find.widgetWithText(OutlinedButton, 'Next');
      expect(tester.widget<OutlinedButton>(previous).onPressed, isNull);
      expect(find.textContaining('Harry Potter'), findsOneWidget);

      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('Page 2'), findsOneWidget);
      expect(find.byType(CatalogueScreen), findsOneWidget);
      expect(find.textContaining('Harry Potter'), findsNothing);
      expect(tester.widget<OutlinedButton>(next).onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'Cosmos');
      await tester.pump(const Duration(milliseconds: 499));
      expect(find.text('Page 2'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Page 1'), findsOneWidget);
      expect(find.text('Carl Sagan'), findsOneWidget);
    },
  );
}
