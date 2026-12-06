# BookHeaven

Flutter reading library: discover books with Open Library and manage saved books through MockAPI.

## Start
1. Open the `book_heaven/` directory and run `flutter pub get`.
2. Run with local sample books using `flutter run --dart-define=USE_FAKES=true`.
3. For Open Library and MockAPI, put your MockAPI base URL in a local `env/dev.local.json` file:

   ```json
   {"USE_FAKES": "false", "MOCK_API_BASE_URL": "https://YOUR-ID.mockapi.io/api/v1"}
   ```

   Run `flutter run --dart-define-from-file=env/dev.local.json`. The URL is the base path, without `/savedBooks`.

Sign in with a demo email such as `demo@example.com` and a sample password of at least six characters, such as `demo123`. BookHeaven saves a local demo session in secure storage. MockAPI stores a shared project collection, so use sample notes and ratings.

## Status
BookHeaven has a searchable Open Library catalogue, book details, and saved-book CRUD through MockAPI. Local fake repositories let you try both features offline.

## Architecture
- `main.dart` chooses the HTTP or fake repository and provides `CatalogueModel` with Provider.
- `lib/core/` contains shared types such as API exceptions and environment configuration.
- `lib/features/catalogue/` keeps `book.dart`, the repositories, `catalogue_model.dart` and `catalogue_screen.dart` together, following the `users` feature in practice14.
- The screen reads `CatalogueModel`, and the model loads data through the `BookRepository` interface.
- Follow the same layout for future features under `lib/features/` and mirror each feature in `test/features/`. Keep reusable feature widgets under that feature's `widgets/` folder as they grow.

