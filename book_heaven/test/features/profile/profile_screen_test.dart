import 'package:book_heaven/core/storage/secure_store.dart';
import 'package:book_heaven/features/profile/auth_model.dart';
import 'package:book_heaven/features/profile/profile_repository.dart';
import 'package:book_heaven/features/profile/profile_screen.dart';
import 'package:book_heaven/features/profile/settings_model.dart';
import 'package:book_heaven/features/profile/widgets/profile_photo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('profile uses two columns from 600 px', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(599, 800);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthModel(SecureStore())),
          ChangeNotifierProvider(
            create: (_) => SettingsModel(ProfileRepository(preferences)),
          ),
        ],
        child: const MaterialApp(home: ProfileScreen()),
      ),
    );
    final photo = find.byType(ProfilePhoto);
    final darkMode = find.text('Dark mode');
    expect(
      tester.getTopLeft(darkMode).dy,
      greaterThan(tester.getBottomLeft(photo).dy),
    );

    tester.view.physicalSize = const Size(600, 800);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(darkMode).dx,
      greaterThan(tester.getTopRight(photo).dx),
    );
    expect(tester.takeException(), isNull);
  });
}
