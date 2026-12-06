# BookHeaven — Final Project Proposal

**Student:** Adiya 
**Product sentence:** BookHeaven helps readers discover books through Open Library, save books to a personal shelf, and track reading progress with ratings and notes.

## Features / ownership
All features and shared code are owned by Adiya.
1. `catalogue`: searchable book catalogue, API pagination, book details, offline file cache.
2. `library`: personal shelf, full CRUD, edit form, reading status and ratings, merged catalogue + saved entries.
3. `profile`: sign-in/out, secure token, settings, dark mode, profile picture and device permissions.

## Screens (8)
1. Login — validation, loading and error, token restored after restart.
2. Catalogue — loading/data/empty/error, search with debounce, refresh, cached offline banner.
3. Book details — title, authors, cover, metadata, website link, add to shelf.
4. My library — loading/data/empty/error, saved books, delete confirmation, combined catalogue and collection data.
5. Add/edit saved book — status, rating, notes, start/end date, validation and unsaved-changes confirmation.
6. Saved book details — joined book information and personal reading progress.
7. Profile/settings — photo picker with permission flow, theme, default filter, sign out.
8. About — version, environment, host, release/fake mode and licences.

## Data & models
- **Public catalogue:** `https://openlibrary.org` (`GET /search.json?q=...&page=...&limit=...`; selected work details where needed). `Book`: `key`, `title`, `authorNames[]?`, `authorKeys[]?`, `firstPublishYear?`, `coverId?`, `editionCount?`; detail responses may contain nested description data.
- **CRUD backend:** MockAPI (`/api/v1/savedBooks`; actual host supplied through environment, never committed). `SavedBook`: `id`, `bookId`, `title`, `status`, `rating?`, `notes?`, `startedAt?`, `finishedAt?`, `createdAt?`. Fields with `?` are nullable. Operations: GET all/by ID, POST, PUT, DELETE.
- **Join:** `LibraryBook` combines catalogue book information with saved-book status/notes/ratings; unit tested.

## Storage and device
Auth token in `flutter_secure_storage`; theme/default filter and photo path in `shared_preferences`; last successful catalogue JSON + timestamp in app documents directory (`path_provider`). Device feature: camera/gallery photo via `image_picker` with permission requests through `permission_handler`.

## Risks and fallback
1. Open Library may return HTTP 503 or missing fields: sealed exceptions, retry, deterministic fake repository and file cache.
2. MockAPI might be unreachable: honest offline collection state, retry, fake repositories for the exam demo.

**Workflow:** Solo; direct commits to `main` (no PR). First release `v1.0.0` (milestone); final release `v1.1.0` or newer. 
