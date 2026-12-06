# BookHeaven

Flutter reading library: discover books with Open Library and manage saved books through MockAPI.

## Start
1. Open the `book_heaven/` directory and run `flutter pub get`.
2. Run with local sample books using `flutter run --dart-define=USE_FAKES=true`.
3. Run with Open Library using `flutter run --dart-define=USE_FAKES=false`.

The savedBooks REST endpoint will be connected in the next implementation phase; use `--dart-define=MOCK_API_BASE_URL=https://YOUR-ID.mockapi.io/api/v1` when it is added.

## Status
The starter includes catalogue search, book details from search results, a deterministic fake repository, typed errors and initial tests. The shared API client, auth gate, collection CRUD, persistent cache, device feature and release work remain open.

## Architecture
- `main.dart` chooses the HTTP or fake repository and provides `CatalogueModel` with Provider.
- `lib/core/` contains shared types such as API exceptions and environment configuration.
- `lib/features/catalogue/` keeps `book.dart`, the repositories, `catalogue_model.dart` and `catalogue_screen.dart` together, following the `users` feature in practice14.
- The screen reads `CatalogueModel`, and the model loads data through the `BookRepository` interface.
- Follow the same layout for future features under `lib/features/` and mirror each feature in `test/features/`. Keep reusable feature widgets under that feature's `widgets/` folder as they grow.

