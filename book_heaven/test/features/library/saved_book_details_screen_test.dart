import 'package:book_heaven/core/storage/secure_store.dart';
import 'package:book_heaven/features/catalogue/catalogue_model.dart';
import 'package:book_heaven/features/catalogue/fake_book_repository.dart';
import 'package:book_heaven/features/library/fake_saved_book_repository.dart';
import 'package:book_heaven/features/library/library_model.dart';
import 'package:book_heaven/features/library/reading_status.dart';
import 'package:book_heaven/features/library/saved_book.dart';
import 'package:book_heaven/features/profile/auth_model.dart';
import 'package:book_heaven/features/profile/profile_repository.dart';
import 'package:book_heaven/features/profile/settings_model.dart';
import 'package:book_heaven/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('saved book details remain readable with large text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    FlutterSecureStorage.setMockInitialValues({'token': 'demo'});
    SharedPreferences.setMockInitialValues({});
    final auth = AuthModel(SecureStore());
    final preferences = await SharedPreferences.getInstance();
    final repository = FakeSavedBookRepository();
    addTearDown(auth.dispose);
    await auth.restore();
    await repository.create(
      SavedBook(
        bookId: '/works/OL1W',
        title: 'Dune',
        status: ReadingStatus.reading,
        rating: 4,
        startedAt: DateTime(2026, 12, 1),
        notes: 'Read again before the sequel.',
      ),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider(
            create: (_) => SettingsModel(ProfileRepository(preferences)),
          ),
          ChangeNotifierProvider(
            create: (_) => CatalogueModel(FakeBookRepository()),
          ),
          ChangeNotifierProvider(
            create: (_) => LibraryModel(repository)..load(),
          ),
        ],
        child: const BookHeavenApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('My Library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dune'));
    await tester.pumpAndSettle();

    expect(find.text('Reading'), findsOneWidget);
    expect(find.text('4 / 5'), findsOneWidget);
    expect(find.byIcon(Icons.calendar_today_outlined), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Read again before the sequel.'),
      160,
    );
    expect(find.text('Notes'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Delete'), 160);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Remove book?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
