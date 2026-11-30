import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/cubit/people_cubit.dart';
import 'package:people_book/data/people_api.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SettingsStore settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = SettingsStore(await SharedPreferences.getInstance());
  });

  blocTest<PeopleCubit, PeopleState>(
    'load emits loading and loaded without network',
    build: () => PeopleCubit(
      PeopleApi(
        client: MockClient((_) async => http.Response.bytes(
          utf8.encode(File('test/fixtures/people.json').readAsStringSync()),
          200,
        )),
      ),
      settings,
    ),
    act: (cubit) => cubit.load(),
    expect: () => [isA<PeopleLoading>(), isA<PeopleLoaded>()],
  );
}
