import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'features/catalogue/book_repository.dart';
import 'features/catalogue/catalogue_model.dart';
import 'features/catalogue/catalogue_screen.dart';
import 'features/catalogue/fake_book_repository.dart';
import 'features/catalogue/http_book_repository.dart';
import 'features/library/fake_saved_book_repository.dart';
import 'features/library/library_model.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final BookRepository repository;
  if (Env.useFakes) {
    repository = FakeBookRepository();
  } else {
    final api = ApiClient.standard(host: Env.catalogueHost);
    repository = HttpBookRepository(api);
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CatalogueModel(repository)),
        ChangeNotifierProvider(
          create: (_) => LibraryModel(FakeSavedBookRepository())..load(),
        ),
      ],
      child: const BookHeavenApp(),
    ),
  );
}

class BookHeavenApp extends StatelessWidget {
  const BookHeavenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BookHeaven',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const CatalogueScreen(),
    );
  }
}
