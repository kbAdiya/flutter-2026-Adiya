import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'saved_book.dart';
import 'saved_book_repository.dart';

class HttpSavedBookRepository implements SavedBookRepository {
  HttpSavedBookRepository(this._configuredApi, {String basePath = ''})
    : _path = '$basePath/savedBooks';

  final ApiClient? _configuredApi;
  final String _path;

  ApiClient get _api {
    final api = _configuredApi;
    if (api == null) {
      throw const ConfigurationException(
        'Set MOCK_API_BASE_URL to load My Library.',
      );
    }
    return api;
  }

  String _itemPath(String id) {
    if (!RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(id)) {
      throw BadResponseException.invalidField('savedBooks.id');
    }
    return '$_path/$id';
  }

  SavedBook _parseBook(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw BadResponseException.invalidField('savedBooks.entry');
    }
    try {
      return SavedBook.fromJson(json);
    } on BadResponseException catch (error) {
      throw BadResponseException.invalidField('savedBooks.${error.field}');
    }
  }

  @override
  Future<List<SavedBook>> getAll() async {
    final data = await _api.get(_path);
    if (data is! List<dynamic>) {
      throw BadResponseException.invalidField('savedBooks.list');
    }
    return data.map(_parseBook).toList();
  }

  @override
  Future<SavedBook> getById(String id) async {
    return _parseBook(await _api.get(_itemPath(id)));
  }

  @override
  Future<SavedBook> create(SavedBook book) async {
    return _parseBook(await _api.post(_path, book.toJson()));
  }

  @override
  Future<SavedBook> update(SavedBook book) async {
    return _parseBook(await _api.put(_itemPath(book.id), book.toJson()));
  }

  @override
  Future<void> delete(String id) async {
    await _api.delete(_itemPath(id));
  }
}
