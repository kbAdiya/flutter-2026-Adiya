import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:practice11/features/users/user.dart';

const String userJson = '''
{
  "id": 1,
  "name": "Leanne Graham",
  "username": "Bret",
  "email": "Sincere@april.biz",
  "address": {
    "street": "Kulas Light",
    "suite": "Apt. 556",
    "city": "Gwenborough",
    "zipcode": "92998-3874",
    "geo": {
      "lat": "-37.3159",
      "lng": "81.1496"
    }
  },
  "phone": "1-770-736-8031 x56442",
  "website": "hildegard.org",
  "company": {
    "name": "Romaguera-Crona",
    "catchPhrase": "Multi-layered client-server neural-net",
    "bs": "harness real-time e-markets"
  }
}
''';

void main() {
  group('User.fromJson', () {
    test('parses valid user JSON', () {
      // Arrange
      final Map<String, dynamic> json = jsonDecode(userJson);

      // Act
      final User user = User.fromJson(json);

      // Assert
      expect(user.id, 1);
      expect(user.name, 'Leanne Graham');
      expect(user.address.city, 'Gwenborough');
      expect(user.address.geo.lat, -37.3159);
      expect(user.address.geo.lat, isA<double>());
    });

    test('throws TypeError when id is a String', () {
      // Arrange
      final Map<String, dynamic> json = jsonDecode(userJson);
      json['id'] = '1';

      // Act and Assert
      expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
    });
    test('throws TypeError when lat is a double', () {
      // Arrange
      final Map<String, dynamic> json = {'lat': -37.3159, 'lng': '81.1496'};

      // Act and Assert
      expect(() => Geo.fromJson(json), throwsA(isA<TypeError>()));
    });
  });
}
