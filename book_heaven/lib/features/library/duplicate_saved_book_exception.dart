class DuplicateSavedBookException implements Exception {
  const DuplicateSavedBookException();

  static const message = 'This book is already in My Library.';
}
