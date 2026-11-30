# Lab 12 notes

## Part 1: Setup and request

- With `seed=lab12`, Random User Generator returns the same people for the same page and parameters. Without a seed each request can return a different set, so a later page may not continue the earlier list and tests cannot expect repeatable data.
- In the saved response, `location.coordinates.latitude` is nested two levels deep; the postcode can be a JSON number or string; `login.uuid` is the stable person identifier. The saved first postcode is numeric (`20672`), while its coordinates arrive as strings.
- In the 20-person request with `nat=us,gb,nl`, postcodes were both JSON numbers (4) and strings (16). The model calls `toString()` so neither representation fails.
- A request with both a seed and `gender=female` returned non-female results in my check; do not assume that filter is honored together with a seed.
- `info` gives the current page and seed but no total, so the app cannot know when a final page has been reached. It offers Load more without claiming a total.

## Part 2: Models and API

- Latitude and longitude arrive as strings such as `"-69.8246"`; `as double` would throw. Parse with `double.parse(value.toString())`.
- The model ignores fields it does not display or persist, including passwords and password hashes. This keeps the model small and avoids retaining sensitive, unnecessary data.
- `Person` and `PeoplePage` are handwritten in `lib/models/`; they are not generated.

## Part 3: People list

- Retry reuses the seed so it retries the same repeatable set/page. Pull-to-refresh deliberately chooses and stores a new seed to request a fresh set.
- The list response already contains the data used on the details screen, so details receives the existing `Person`. An API that returns only a summary would require a second request; this API returns the full user object.

## Part 4: shared_preferences

- The theme and last seed belong in preferences: each is a small setting/value, not a queryable record. A login token does not belong in ordinary preferences because it is sensitive and should use secure storage; this app has no login. Five hundred favourite people do not belong in preferences because they are structured, searchable records; SQLite is appropriate.
- Misspelling a key is not a compile-time error. The getter reads `null` and uses its default, so the user sees the default setting while the value saved under the other key is effectively lost.
- On Android, SharedPreferences is stored as XML under the app's private `shared_prefs` directory; keys are the constant strings such as `dark_mode`, `page_size`, `nationalities`, and `seed`. Device Explorer inspection was not performed as part of this workspace-only implementation.
- Uninstalling normally removes the app's private preferences; reinstalling therefore starts with defaults and creates a new seed. Device/backup behavior was not verified on a physical device.

## Part 5: SQLite favourites

- Birthday is stored as ISO-8601 `TEXT`, coordinates as `REAL`, and the optional ID and note as nullable `TEXT`. The version-2 upgrade adds the new columns while preserving existing rows; old rows receive a neutral placeholder birthday and zero coordinates because version-1 did not store those values.
- Interpolating `O'Brien` into a quoted SQL string breaks the SQL literal and can also let input alter the query. A `?` placeholder with `whereArgs` sends it as data, correctly matches the apostrophe, and prevents SQL injection.
- Editing `CREATE TABLE` does not alter an already-created database. A new database version and `onUpgrade` can add columns without deleting favourites; uninstall/reinstall also creates the new schema, but loses the user's saved favourites. Migration is the acceptable fix for installed users.
- The whole person is stored because the API cannot retrieve one person by UUID, and offline favourites must still show details without a network.
- The instructor's device-only App Inspection query is `SELECT nat, COUNT(*) FROM favourites GROUP BY nat`. It was not run against a physical device here, so no result is fabricated.

## Checkpoint answers

1. The HTTP response is decoded into a `Map` by `lib/data/people_api.dart`. `PeoplePage.fromJson` reads the result list and `Person.fromJson` flattens each JSON map into a `Person` (`lib/models/`). A favourite becomes a SQLite row using `Person.toMap` and `FavouritesDb.add` (`lib/data/favourites_db.dart`). After restart, `FavouritesDb.all` reads rows and `Person.fromMap` restores each `Person`; `FavouritesCubit` emits its loaded state and `PersonTile` draws it. This path does not require the API.
2. The network supplies fresh people and needs internet, so it is not durable local settings or offline storage. Preferences hold small settings (theme, page size, nationalities and seed), not searchable collections of records. SQLite holds favourite people and notes for offline queries; it is excessive for a few scalar settings and cannot make the API return fresh people.
3. Seed selects a repeatable random set; page selects a page within that set. Saving the seed lets the app retry and load subsequent pages consistently after a restart.
4. `onCreate` runs for a new database. `onUpgrade` runs when an existing database version is lower than the requested version. Reinstalling instead of migrating loses local favourites.
5. SQL values must use placeholders and `whereArgs` so input is data rather than executable SQL. Preference keys should be constants so reads and writes cannot silently diverge due to a typo.

## Device-only submission items

A physical-device restart/airplane-mode demonstration, Android Studio Device Explorer/App Inspection, and the under-60-second screen recording were not performed here and still need to be demonstrated on the target device.
