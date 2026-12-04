import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/countries/countries_cache.dart';
import 'features/countries/countries_model.dart';
import 'features/countries/country_repository.dart';
import 'features/countries/fake_country_repository.dart';
import 'features/countries/http_country_repository.dart';
import 'features/expenses/expense_repository.dart';
import 'features/expenses/fake_expense_repository.dart';
import 'features/expenses/http_expense_repository.dart';
import 'features/settings/settings_model.dart';
import 'features/shell/app.dart';
import 'features/trips/fake_trip_repository.dart';
import 'features/trips/http_trip_repository.dart';
import 'features/trips/trip_repository.dart';
import 'features/trips/trips_model.dart';

// R19: the composition root — the only file that names an Http… class.
// The order matters: the binding, then the disk, then runApp.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // before any plugin

  // R20: settings read BEFORE the first frame — no flash of light theme.
  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final region = await prefs.getString('defaultRegion'); // String?
  final avatarPath = await prefs.getString('avatarPath'); // String?

  // R29: the token from the Keychain / Keystore.
  const store = SecureStore();
  final token = await store.readToken();
  final auth = AuthModel(store, token);

  // F3: a 401 from ANY request closes every screen and signs out;
  // app.dart then shows LoginScreen because signedIn became false.
  final navigatorKey = GlobalKey<NavigatorState>();
  void onUnauthorized() {
    navigatorKey.currentState?.popUntil((route) => route.isFirst);
    auth.sessionExpired();
  }

  // USE_FAKES=true -> the whole app with no network (the defence mode).
  final CountryRepository countries = Env.useFakes
      ? FakeCountryRepository()
      : HttpCountryRepository(
          // The catalogue's own key, NOT the user's token. A 401 here
          // means a bad key, not an expired session: no sign-out.
          ApiClient.real(
            host: Env.countriesHost,
            basePath: Env.countriesPath,
            store: store,
            apiKey: Env.countriesKey,
          ),
          CountriesCache(),
        );
  // Trips and expenses: two resources of the same MockAPI project.
  final crud = ApiClient.real(
    host: Env.tripsHost,
    basePath: Env.tripsPath,
    store: store,
    onUnauthorized: onUnauthorized,
  );
  final TripRepository trips = Env.useFakes
      ? FakeTripRepository()
      : HttpTripRepository(crud);
  final ExpenseRepository expenses = Env.useFakes
      ? FakeExpenseRepository()
      : HttpExpenseRepository(crud);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsModel(
            prefs,
            dark: dark,
            defaultRegion: region,
            avatarPath: avatarPath,
          ),
        ),
        // .value: the model was created above (onUnauthorized needs it).
        ChangeNotifierProvider.value(value: auth),
        Provider<CountryRepository>.value(value: countries),
        Provider<ExpenseRepository>.value(value: expenses),
        ChangeNotifierProvider(
          create: (_) => CountriesModel(countries, region: region)..load(),
        ),
        ChangeNotifierProvider(create: (_) => TripsModel(trips)..load()),
      ],
      child: App(navigatorKey: navigatorKey),
    ),
  );
}
