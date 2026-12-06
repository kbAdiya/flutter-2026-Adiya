import 'package:book_heaven/core/storage/secure_store.dart';
import 'package:book_heaven/features/catalogue/catalogue_model.dart';
import 'package:book_heaven/features/catalogue/fake_book_repository.dart';
import 'package:book_heaven/features/profile/auth_model.dart';
import 'package:book_heaven/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('login opens the catalogue and saves a session', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    final store = SecureStore();
    final auth = AuthModel(store);
    addTearDown(auth.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider(
            create: (_) => CatalogueModel(FakeBookRepository()),
          ),
        ],
        child: const BookHeavenApp(),
      ),
    );
    expect(find.byType(TextFormField), findsNWidgets(2));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'demo@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'demo123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Search books'), findsOneWidget);
    final restored = AuthModel(store);
    addTearDown(restored.dispose);
    await restored.restore();
    expect(restored.signedIn, isTrue);

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(await store.readToken(), isNull);
  });
}
