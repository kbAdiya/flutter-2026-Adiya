class Env {
  const Env._();

  static const bool useFakes = bool.fromEnvironment(
    'USE_FAKES',
    defaultValue: false,
  );

  static const String name = String.fromEnvironment('ENV', defaultValue: 'dev');

  static const String catalogueHost = 'openlibrary.org';

  static const String mockApiBaseUrl = String.fromEnvironment(
    'MOCK_API_BASE_URL',
    defaultValue: '',
  );

  static Uri? get mockApiUri {
    final uri = Uri.tryParse(mockApiBaseUrl.trim());
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      return null;
    }
    return uri;
  }
}
