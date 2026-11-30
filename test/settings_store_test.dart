import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('empty preferences return defaults and create a seed', () async {
    final store = SettingsStore(await SharedPreferences.getInstance());

    expect(store.darkMode, isFalse);
    expect(store.pageSize, 20);
    expect(store.nationalities, isEmpty);
    expect(await store.getOrCreateSeed(), isNotEmpty);
  });

  test('a second store reads saved settings', () async {
    final preferences = await SharedPreferences.getInstance();
    final store = SettingsStore(preferences);
    await store.setPageSize(50);
    await store.setNationalities(['US', 'GB']);
    await store.setDarkMode(true);
    await store.setSeed('remembered');

    final reopened = SettingsStore(await SharedPreferences.getInstance());

    expect(reopened.pageSize, 50);
    expect(reopened.nationalities, ['US', 'GB']);
    expect(reopened.darkMode, isTrue);
    expect(await reopened.getOrCreateSeed(), 'remembered');
  });
}
