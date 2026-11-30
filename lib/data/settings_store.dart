import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore {
  SettingsStore(this._prefs);

  final SharedPreferences _prefs;

  static const _kDarkMode = 'dark_mode';
  static const _kPageSize = 'page_size';
  static const _kNationalities = 'nationalities';
  static const _kSeed = 'seed';

  bool get darkMode => _prefs.getBool(_kDarkMode) ?? false;
  int get pageSize => _prefs.getInt(_kPageSize) ?? 20;
  List<String> get nationalities =>
      _prefs.getStringList(_kNationalities) ?? const [];

  Future<String> getOrCreateSeed() async {
    final existing = _prefs.getString(_kSeed);
    if (existing != null && existing.isNotEmpty) return existing;
    final seed = DateTime.now().millisecondsSinceEpoch.toString();
    await setSeed(seed);
    return seed;
  }

  Future<void> setDarkMode(bool value) => _prefs.setBool(_kDarkMode, value);
  Future<void> setPageSize(int value) => _prefs.setInt(_kPageSize, value);
  Future<void> setNationalities(List<String> value) =>
      _prefs.setStringList(_kNationalities, value);
  Future<void> setSeed(String value) => _prefs.setString(_kSeed, value);

  Future<void> reset() async {
    await Future.wait([
      _prefs.remove(_kDarkMode),
      _prefs.remove(_kPageSize),
      _prefs.remove(_kNationalities),
      _prefs.remove(_kSeed),
    ]);
  }
}
