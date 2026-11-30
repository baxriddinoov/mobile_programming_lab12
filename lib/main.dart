import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'cubit/favourites_cubit.dart';
import 'cubit/people_cubit.dart';
import 'cubit/settings_cubit.dart';
import 'data/favourites_db.dart';
import 'data/people_api.dart';
import 'data/settings_store.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize FFI SQLite factory on Windows/Linux desktop
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final preferences = await SharedPreferences.getInstance();
  final settings = SettingsStore(preferences);
  final favourites = await FavouritesDb.open();

  runApp(
    PeopleBookApp(
      settings: settings,
      favourites: favourites,
      api: PeopleApi(),
    ),
  );
}

class PeopleBookApp extends StatelessWidget {
  const PeopleBookApp({
    required this.settings,
    required this.favourites,
    required this.api,
    super.key,
  });

  final SettingsStore settings;
  final FavouritesDb favourites;
  final PeopleApi api;

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider.value(value: settings),
      RepositoryProvider.value(value: favourites),
      RepositoryProvider.value(value: api),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => SettingsCubit(settings)),
        BlocProvider(
          create: (_) => PeopleCubit(api, settings)..load(),
        ),
        BlocProvider(
          create: (_) => FavouritesCubit(favourites)..load(),
        ),
      ],
      child: BlocBuilder<SettingsCubit, Settings>(
        builder: (context, state) => MaterialApp(
          title: 'People Book',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.teal,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          themeMode: state.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: const HomeScreen(),
        ),
      ),
    ),
  );
}