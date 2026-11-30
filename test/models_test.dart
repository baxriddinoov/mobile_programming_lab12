import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

void main() {
  test('fixture parses its people, postcode, and coordinates', () {
    final json = jsonDecode(
      File('test/fixtures/people.json').readAsStringSync(),
    ) as Map<String, dynamic>;

    final page = PeoplePage.fromJson(json);

    expect(page.people, hasLength(3));
    expect(page.people.first.postcode, isA<String>());
    expect(page.people.first.latitude, isA<double>());
    expect(page.people.first.longitude, isA<double>());
    expect(page.seed, 'lab12');
  });

  test('person accepts numeric postcode and null id value', () {
    final person = Person.fromJson({
      'name': {'first': 'A', 'last': 'B'},
      'location': {
        'city': 'Town',
        'country': 'Country',
        'postcode': 12345,
        'coordinates': {'latitude': '-69.8246', 'longitude': '12.5'},
      },
      'picture': {'thumbnail': 'thumb', 'large': 'large'},
      'login': {'uuid': 'uuid'},
      'dob': {'age': 20, 'date': '2006-01-02T03:04:05.000Z'},
      'id': {'value': null},
      'email': 'a@example.test',
      'phone': '123',
      'nat': 'US',
    });

    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
    expect(person.latitude, -69.8246);
  });
}
