import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/people_page.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class PeopleApi {
  PeopleApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _host = 'randomuser.me';
  static const _fields = 'name,location,email,login,dob,phone,id,picture,nat';

  Future<PeoplePage> getPeople({
    required String seed,
    int page = 1,
    int results = 20,
    List<String> nats = const [],
  }) async {
    final uri = Uri.https(_host, '/api/1.4/', {
      'seed': seed,
      'page': '$page',
      'results': '$results',
      'inc': _fields,
      if (nats.isNotEmpty) 'nat': nats.join(','),
    });
    try {
      return PeoplePage.fromJson(await _get(uri));
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException('The server returned data that could not be read.');
    } on TypeError {
      throw const ApiException('The server returned data in an unexpected format.');
    }
  }

  Future<Map<String, dynamic>> _get(Uri uri) async {
    try {
      final response = await _client.get(uri).timeout(
        const Duration(seconds: 10),
      );
      if (response.statusCode != 200) {
        throw ApiException('The server responded with ${response.statusCode}.');
      }
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      if (json['error'] case final String message) {
        throw ApiException(message);
      }
      return json;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('The request timed out. Check your connection and try again.');
    } on http.ClientException {
      throw const ApiException('Could not connect. Check your internet connection.');
    } on FormatException {
      throw const ApiException('The server returned data that could not be read.');
    }
  }
}
