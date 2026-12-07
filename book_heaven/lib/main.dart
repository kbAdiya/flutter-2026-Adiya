import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final auth = AuthModel(SecureStore());
  await auth.restore();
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
              onUnauthorized: auth.signOut,
            ),
      basePath: mockApi?.path.replaceFirst(RegExp(r'/+$'), '') ?? '',
    );
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(create: (_) => CatalogueModel(repository)),
        ChangeNotifierProvider(create: (_) => LibraryModel(savedBooks)..load()),
      ],
      child: const BookHeavenApp(),
    ),
  );
}

class BookHeavenApp extends StatelessWidget {
  const BookHeavenApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthModel>();
    return MaterialApp(
      key: ValueKey(auth.signedIn),
      title: 'BookHeaven',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: auth.signedIn
          ? CatalogueScreen(onSignOut: auth.busy ? null : auth.signOut)
          : const LoginScreen(),
    );
  }
}
