import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_cache.dart';

typedef UsersResult = ({List<User> items, bool fromCache});

abstract interface class UserRepository {
  Future<UsersResult> getAll();

  Future<User> getById(int id);

  Future<User> create(User draft);
}

class HttpUserRepository implements UserRepository {
  final ApiClient _api;
  final UsersCache _cache;

  HttpUserRepository(this._api, this._cache);

  @override
  Future<UsersResult> getAll() async {
    try {
      final List<User> freshUsers = await _fetch();

      await _cache.save(freshUsers);

      return (items: freshUsers, fromCache: false);
    } on NoConnectionException {
      final List<User>? savedUsers = await _cache.load();

      if (savedUsers == null) {
        rethrow;
      }

      return (items: savedUsers, fromCache: true);
    }
  }

  Future<List<User>> _fetch() async {
    try {
      final dynamic data = await _api.get('/users');

      final List<dynamic> usersJson = data as List<dynamic>;

      final List<User> users = [];

      for (final item in usersJson) {
        final Map<String, dynamic> userJson = item as Map<String, dynamic>;

        final User user = User.fromJson(userJson);

        users.add(user);
      }

      return users;
    } on ApiException {
      rethrow;
    } on TypeError catch (e) {
      throw BadResponseException('users: $e');
    } on FormatException catch (e) {
      throw BadResponseException('users: $e');
    }
  }

  @override
  Future<User> getById(int id) async {
    try {
      final dynamic data = await _api.get('/users/$id');

      final Map<String, dynamic> userJson = data as Map<String, dynamic>;

      final User user = User.fromJson(userJson);

      return user;
    } on ApiException {
      rethrow;
    } on TypeError catch (e) {
      throw BadResponseException('users/$id: $e');
    } on FormatException catch (e) {
      throw BadResponseException('users/$id: $e');
    }
  }

  @override
  Future<User> create(User draft) async {
    try {
      final dynamic data = await _api.post('/users', draft.toJson());

      final Map<String, dynamic> userJson = data as Map<String, dynamic>;

      final User createdUser = User.fromJson(userJson);

      return createdUser;
    } on ApiException {
      rethrow;
    } on TypeError catch (e) {
      throw BadResponseException('create user: $e');
    } on FormatException catch (e) {
      throw BadResponseException('create user: $e');
    }
  }
}
