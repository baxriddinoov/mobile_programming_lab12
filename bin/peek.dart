// ignore_for_file: avoid_print
import 'dart:convert';

import 'package:http/http.dart' as http;

Future<void> main() async {
  final uri = Uri.https('randomuser.me', '/api/1.4/', {
    'results': '3',
    'seed': 'lab12',
  });
  final response = await http.get(uri).timeout(const Duration(seconds: 10));
  print(response.statusCode);
  final json = jsonDecode(response.body) as Map<String, dynamic>;
  final people = json['results'] as List<dynamic>;
  print(people.length);
  for (final person in people) {
    final map = person as Map<String, dynamic>;
    final location = map['location'] as Map<String, dynamic>;
    print('${(map['name'] as Map<String, dynamic>)['first']}: '
        '${location['postcode'].runtimeType}');
  }
  print(json['info']);
}
