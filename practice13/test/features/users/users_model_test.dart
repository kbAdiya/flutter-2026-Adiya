import 'package:flutter_test/flutter_test.dart';

import 'package:practice11/features/users/users_model.dart';
import 'package:practice11/core/api/api_exception.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  group('UsersModel', () {
    test('load returns items from the repository', () async {
      // Arrange
      final repository = FakeUserRepository();
      final model = UsersModel(repository);
      addTearDown(model.dispose);

      // Act
      await model.load();

      // Assert
      expect(model.items.length, 2);
      expect(model.loading, false);
      expect(model.error, null);
    });

    test('NoConnection sets error', () async {
      // Arrange
      final repository = FakeUserRepository(fail: true);
      final model = UsersModel(repository);
      addTearDown(model.dispose);

      // Act
      await model.load();

      // Assert
      expect(model.error, isA<NoConnectionException>());
      expect(model.loading, false);
      expect(model.items, isEmpty);
    });
  });
}
