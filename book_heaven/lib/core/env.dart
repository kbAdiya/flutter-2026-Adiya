class Env {
  const Env._();

  static const bool useFakes = bool.fromEnvironment(
    'USE_FAKES',
    defaultValue: true,
  );

  static const String name = String.fromEnvironment('ENV', defaultValue: 'dev');

  static const String catalogueHost = 'openlibrary.org';

  static const String mockApiBaseUrl = String.fromEnvironment(
    'MOCK_API_BASE_URL',
    defaultValue: '',
  );
}
