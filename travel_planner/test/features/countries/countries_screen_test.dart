import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/features/countries/countries_model.dart';
import 'package:travel_planner/features/countries/countries_screen.dart';
import 'package:travel_planner/features/countries/fake_country_repository.dart';

Future<void> pump(WidgetTester tester, CountriesModel m) => tester.pumpWidget(
  ChangeNotifierProvider.value(
    value: m,
    child: const MaterialApp(home: CountriesScreen()),
  ),
);

void main() {
  testWidgets('shows the countries', (tester) async {
    final m = CountriesModel(FakeCountryRepository());
    await tester.runAsync(m.load);
    await pump(tester, m);
    expect(find.text('Kazakhstan'), findsOneWidget);
  });

  testWidgets('error state, then Retry starts a load', (tester) async {
    final repo = FakeCountryRepository(
      fail: true,
      delay: const Duration(seconds: 1),
    );
    final m = CountriesModel(repo);
    await tester.runAsync(m.load);
    await pump(tester, m);
    expect(find.text('No connection'), findsOneWidget);

    repo.fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 1)); // the fake finishes
    await tester.pump();
    expect(find.text('Kazakhstan'), findsOneWidget);
  });
}
