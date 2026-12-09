# Changelog

## 1.1.0

- Use a purple theme and give saved-book details clearer sections for reading status, dates, rating, and notes.
- Show the last saved catalogue results when Open Library is unreachable.
- Add Profile & Settings with a saved theme and profile photo.
- Remember the reading-status filter selected in My Library.
- Add a clear button to catalogue search and share loading, empty and error views across the two lists.
- Improve messages for API errors and prevent repeated saves or deletes while a request is in progress.
- Use the stored demo token for My Library requests and include the resource and field in logs for invalid API data.

## 1.0.0 — 2026-12-06

First BookHeaven milestone for Android.

- Browse Open Library by category, search by title or author, and switch between pages of 20 books.
- See covers, descriptions, and links to Open Library.
- Save, edit, and delete books in My Library. Track reading status, ratings, notes, and dates. The app checks for an existing copy before saving a book.
- Sign in with a demo account and restore the session after restarting. Use fake repositories to demonstrate the catalogue and library offline.
- Retry the initial catalogue request once after a connection error. Show a Retry button if it still fails.
- Show version, build mode, environment, and API hosts in About. Add BookHeaven's Android icon and splash screen.
- Package a signed, obfuscated ARM64 APK with matching debug symbols in the local release archive.
