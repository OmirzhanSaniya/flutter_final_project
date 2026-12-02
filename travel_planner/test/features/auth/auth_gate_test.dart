import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:travel_planner/core/storage/secure_store.dart';
import 'package:travel_planner/features/auth/auth_model.dart';
import 'package:travel_planner/features/auth/login_screen.dart';
import 'package:travel_planner/features/countries/countries_model.dart';
import 'package:travel_planner/features/countries/fake_country_repository.dart';
import 'package:travel_planner/features/settings/settings_model.dart';
import 'package:travel_planner/features/shell/app.dart';
import 'package:travel_planner/features/shell/home_shell.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trips_model.dart';

// F3 / F12: the auth gate. No token -> login; a token -> the app;
// a 401 (sessionExpired) -> back to login with the reason.
Future<AuthModel> pumpApp(WidgetTester tester, {String? token}) async {
  // In-memory disks: no plugin in a test.
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  FlutterSecureStorage.setMockInitialValues({'token': ?token});
  final auth = AuthModel(const SecureStore(), token);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsModel(SharedPreferencesAsync(), dark: false),
        ),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(
          create: (_) => CountriesModel(FakeCountryRepository()),
        ),
        ChangeNotifierProvider(create: (_) => TripsModel(FakeTripRepository())),
      ],
      child: const App(),
    ),
  );
  return auth;
}

void main() {
  testWidgets('no token -> the login screen', (tester) async {
    await pumpApp(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HomeShell), findsNothing);
  });

  testWidgets('a stored token -> the app opens signed in', (tester) async {
    await pumpApp(tester, token: 'tok_1');
    expect(find.byType(HomeShell), findsOneWidget);
  });

  testWidgets('a 401 (sessionExpired) -> login, with the reason', (
    tester,
  ) async {
    final auth = await pumpApp(tester, token: 'tok_1');
    await tester.runAsync(auth.sessionExpired);
    await tester.pump();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(
      find.text('Your session has expired. Please sign in again.'),
      findsOneWidget,
    );
    expect(await const SecureStore().readToken(), isNull); // cleared
  });
}
