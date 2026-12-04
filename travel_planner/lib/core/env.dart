// R41: the only file that knows the variable names.
//   flutter run --dart-define=USE_FAKES=true
//   flutter run --dart-define-from-file=env/local.json
abstract final class Env {
  /// REST Countries v5 (v3.1 at restcountries.com was switched off).
  static const countriesHost = String.fromEnvironment(
    'COUNTRIES_HOST',
    defaultValue: 'api.restcountries.com',
  );
  static const countriesPath = String.fromEnvironment(
    'COUNTRIES_PATH',
    defaultValue: '/countries/v5',
  );

  /// The REST Countries API key — from env/*.json, never in git
  /// history in a public repository (see README).
  static const countriesKey = String.fromEnvironment('COUNTRIES_KEY');

  /// The CRUD backend for trips, e.g. a MockAPI project:
  /// `https://ID.mockapi.io/api/v1`  ->  host + path.
  static const tripsHost = String.fromEnvironment(
    'TRIPS_HOST',
    defaultValue: 'example.mockapi.io',
  );
  static const tripsPath = String.fromEnvironment(
    'TRIPS_PATH',
    defaultValue: '/api/v1',
  );

  static const useFakes = bool.fromEnvironment('USE_FAKES');
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
}
