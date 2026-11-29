import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class FakeUserRepository implements UserRepository {
  final bool fail;
  final Duration delay;

  FakeUserRepository({this.fail = false, this.delay = Duration.zero});

  final List<User> _users = [
    const User(
      id: 1,
      name: 'Leanne Graham',
      username: 'Bret',
      email: 'leanne@example.com',
      phone: '123456789',
      website: 'example.com',
      address: Address(
        street: 'Kulas Light',
        suite: 'Apt. 556',
        city: 'Gwenborough',
        zipcode: '92998',
        geo: Geo(lat: -37.3159, lng: 81.1496),
      ),
      company: (name: 'Romaguera-Crona', catchPhrase: 'Innovative solutions'),
      companyBs: 'Technology',
    ),
    const User(
      id: 2,
      name: 'Ervin Howell',
      username: 'Antonette',
      email: 'ervin@example.com',
      phone: '987654321',
      website: 'example.org',
      address: Address(
        street: 'Victor Plains',
        suite: 'Suite 879',
        city: 'Wisokyburgh',
        zipcode: '90566',
        geo: Geo(lat: -43.9509, lng: -34.4618),
      ),
      company: (name: 'Deckow-Crist', catchPhrase: 'Better services'),
      companyBs: 'Business',
    ),
  ];

  Future<void> _simulateRequest() async {
    if (delay != Duration.zero) {
      await Future.delayed(delay);
    }

    if (fail) {
      throw const NoConnectionException();
    }
  }

  @override
  Future<UsersResult> getAll() async {
    await _simulateRequest();

    return (items: List<User>.of(_users), fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    await _simulateRequest();

    for (final user in _users) {
      if (user.id == id) {
        return user;
      }
    }

    throw const NotFoundException();
  }

  @override
  Future<User> create(User draft) async {
    await _simulateRequest();

    int maxId = 0;

    for (final user in _users) {
      if (user.id > maxId) {
        maxId = user.id;
      }
    }

    final User createdUser = User(
      id: maxId + 1,
      name: draft.name,
      username: draft.username,
      email: draft.email,
      phone: draft.phone,
      website: draft.website,
      address: draft.address,
      company: draft.company,
      companyBs: draft.companyBs,
    );

    _users.add(createdUser);

    return createdUser;
  }
}
