import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/data/people_api.dart';

void main() {
  test('API JSON error is exposed as ApiException', () async {
    final api = PeopleApi(
      client: MockClient((_) async => http.Response(
        jsonEncode({'error': 'down'}),
        200,
      )),
    );

    expect(
      () => api.getPeople(seed: 'test'),
      throwsA(isA<ApiException>()),
    );
  });

  test('fixture response can be parsed by a mocked HTTP client', () async {
    final body = File('test/fixtures/people.json').readAsStringSync();
    final api = PeopleApi(
      client: MockClient((_) async => http.Response.bytes(
        utf8.encode(body),
        200,
      )),
    );

    expect((await api.getPeople(seed: 'lab12')).people, hasLength(3));
  });

  test('malformed person data is exposed as ApiException', () async {
    final json = jsonDecode(
      File('test/fixtures/people.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    (json['results'] as List<dynamic>).first['dob']['date'] = 'not-a-date';
    final api = PeopleApi(
      client: MockClient((_) async => http.Response.bytes(
        utf8.encode(jsonEncode(json)),
        200,
      )),
    );

    expect(
      () => api.getPeople(seed: 'lab12'),
      throwsA(isA<ApiException>()),
    );
  });
}
