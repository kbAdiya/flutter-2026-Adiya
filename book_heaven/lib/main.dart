import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/catalogue/book_repository.dart';
import 'features/catalogue/catalogue_cache.dart';
import 'features/catalogue/catalogue_model.dart';
import 'features/catalogue/catalogue_screen.dart';
import 'features/catalogue/fake_book_repository.dart';
import 'features/catalogue/http_book_repository.dart';
import 'features/library/fake_saved_book_repository.dart';
import 'features/library/http_saved_book_repository.dart';
import 'features/library/library_model.dart';
import 'features/library/saved_book_repository.dart';
import 'features/profile/auth_model.dart';
import 'features/profile/login_screen.dart';
import 'features/profile/profile_repository.dart';
import 'features/profile/settings_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final secureStore = SecureStore();
  final auth = AuthModel(secureStore);
  final preferences = await SharedPreferences.getInstance();
  final profile = ProfileRepository(preferences);
  await Future.wait([auth.restore(), profile.recoverPhoto()]);
  final settings = SettingsModel(profile);
  final BookRepository repository;
  final SavedBookRepository savedBooks;
  if (Env.useFakes) {
    repository = FakeBookRepository();
    savedBooks = FakeSavedBookRepository();
  } else {
    final api = ApiClient.standard(
      host: Env.catalogueHost,
      onUnauthorized: auth.signOut,
    );
    repository = HttpBookRepository(api, kIsWeb ? null : CatalogueCache());
    final mockApi = Env.mockApiUri;
    savedBooks = HttpSavedBookRepository(
      mockApi == null
          ? null
          : ApiClient.standard(
              host: mockApi.authority,
              secureStore: secureStore,
              onUnauthorized: auth.signOut,
            ),
      basePath: mockApi?.path.replaceFirst(RegExp(r'/+$'), '') ?? '',
    );
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(create: (_) => CatalogueModel(repository)),
        ChangeNotifierProvider(create: (_) => LibraryModel(savedBooks)..load()),
      ],
      child: const BookHeavenApp(),
    ),
  );
}

class BookHeavenApp extends StatelessWidget {
  const BookHeavenApp({super.key});

  static const _seedColor = Colors.deepPurple;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthModel>();
    final darkMode = context.watch<SettingsModel>().darkMode;
    return MaterialApp(
      key: ValueKey(auth.signedIn),
      title: 'BookHeaven',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _seedColor),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      home: auth.signedIn ? const CatalogueScreen() : const LoginScreen(),
    );
  }
}
