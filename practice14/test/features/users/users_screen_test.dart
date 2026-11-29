import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:users/features/users/users_model.dart';
import 'package:users/features/users/users_screen.dart';
import 'package:users/features/settings/settings_model.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  testWidgets('shows the offline view and Retry', (WidgetTester tester) async {
    // Arrange
    final repository = FakeUserRepository(
      fail: true,
      delay: const Duration(seconds: 1),
    );

    final model = UsersModel(repository);

    final settings = SettingsModel(
      SharedPreferencesAsync(),
      false,
      null,
      onHostChanged: (host) {},
    );

    addTearDown(model.dispose);
    addTearDown(settings.dispose);

    final initialLoad = model.load();

    await tester.pump(const Duration(seconds: 1));

    await initialLoad;

    // Act
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<UsersModel>.value(value: model),
          ChangeNotifierProvider<SettingsModel>.value(value: settings),
        ],
        child: const MaterialApp(home: UsersScreen()),
      ),
    );

    // Assert
    expect(find.text('No internet connection'), findsOneWidget);

    expect(find.text('Retry'), findsOneWidget);

    // Act
    await tester.tap(find.text('Retry'));
    await tester.pump();

    // Assert
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Finish the delayed request
    await tester.pump(const Duration(seconds: 1));

    await tester.pump();

    expect(find.text('No internet connection'), findsOneWidget);
  });
}
