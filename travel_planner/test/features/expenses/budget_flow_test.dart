import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:travel_planner/core/storage/secure_store.dart';
import 'package:travel_planner/features/auth/auth_model.dart';
import 'package:travel_planner/features/countries/countries_model.dart';
import 'package:travel_planner/features/countries/country_repository.dart';
import 'package:travel_planner/features/countries/fake_country_repository.dart';
import 'package:travel_planner/features/expenses/expense_repository.dart';
import 'package:travel_planner/features/expenses/fake_expense_repository.dart';
import 'package:travel_planner/features/settings/settings_model.dart';
import 'package:travel_planner/features/shell/app.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trips_model.dart';

// The whole route: My trips -> tap Japan -> the budget screen ->
// Add expense -> the form. Everything on fakes, like USE_FAKES=true.
void main() {
  testWidgets('a trip opens its budget, the FAB opens the form', (
    tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    FlutterSecureStorage.setMockInitialValues({'token': 'tok_1'});
    final countries = FakeCountryRepository();
    final trips = TripsModel(FakeTripRepository());
    await tester.runAsync(trips.load);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => SettingsModel(SharedPreferencesAsync(), dark: false),
          ),
          ChangeNotifierProvider(
            create: (_) => AuthModel(const SecureStore(), 'tok_1'),
          ),
          Provider<CountryRepository>.value(value: countries),
          Provider<ExpenseRepository>.value(value: FakeExpenseRepository()),
          ChangeNotifierProvider(create: (_) => CountriesModel(countries)),
          ChangeNotifierProvider.value(value: trips),
        ],
        child: const App(),
      ),
    );
    await tester.tap(find.text('My trips'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Japan'));
    await tester.pumpAndSettle();
    expect(find.text(r'Spent $2,025.00 of $2,500.00'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('New expense'), findsOneWidget);
  });
}
