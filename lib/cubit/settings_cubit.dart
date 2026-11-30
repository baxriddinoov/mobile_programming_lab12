import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/settings_store.dart';

class Settings {
  const Settings({
    required this.darkMode,
    required this.pageSize,
    required this.nationalities,
  });

  final bool darkMode;
  final int pageSize;
  final List<String> nationalities;

  Settings copyWith({
    bool? darkMode,
    int? pageSize,
    List<String>? nationalities,
  }) => Settings(
    darkMode: darkMode ?? this.darkMode,
    pageSize: pageSize ?? this.pageSize,
    nationalities: nationalities ?? this.nationalities,
  );
}

class SettingsCubit extends Cubit<Settings> {
  SettingsCubit(this._store)
    : super(Settings(
        darkMode: _store.darkMode,
        pageSize: _store.pageSize,
        nationalities: List.unmodifiable(_store.nationalities),
      ));

  final SettingsStore _store;

  Future<void> setDarkMode(bool value) async {
    await _store.setDarkMode(value);
    emit(state.copyWith(darkMode: value));
  }

  Future<void> setPageSize(int value) async {
    if (![10, 20, 50].contains(value)) return;
    await _store.setPageSize(value);
    emit(state.copyWith(pageSize: value));
  }

  Future<void> toggleNationality(String value) async {
    final selected = List<String>.of(state.nationalities);
    if (!selected.remove(value)) selected.add(value);
    await _store.setNationalities(selected);
    emit(state.copyWith(nationalities: List.unmodifiable(selected)));
  }

  Future<void> reset() async {
    await _store.reset();
    emit(const Settings(darkMode: false, pageSize: 20, nationalities: []));
  }
}
