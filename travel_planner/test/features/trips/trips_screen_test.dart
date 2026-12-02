import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trips_model.dart';
import 'package:travel_planner/features/trips/trips_screen.dart';

Future<void> pump(WidgetTester tester, TripsModel m) => tester.pumpWidget(
  ChangeNotifierProvider.value(
    value: m,
    child: MaterialApp(home: TripsScreen(onBrowse: () {})),
  ),
);

void main() {
  testWidgets('error state with Retry', (tester) async {
    final repo = FakeTripRepository(fail: true);
    final m = TripsModel(repo);
    await tester.runAsync(m.load);
    await pump(tester, m);
    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('empty state has a sentence and an action', (tester) async {
    final m = TripsModel(FakeTripRepository(seed: const []));
    await tester.runAsync(m.load);
    await pump(tester, m);
    expect(find.text('No trips yet'), findsOneWidget);
    expect(find.text('Browse countries'), findsOneWidget);
  });

  testWidgets('swipe asks before deleting; Keep keeps it', (tester) async {
    final m = TripsModel(FakeTripRepository());
    await tester.runAsync(m.load);
    await pump(tester, m);
    await tester.drag(find.text('Italy'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete this trip?'), findsOneWidget);
    await tester.tap(find.text('Keep'));
    await tester.pumpAndSettle();
    expect(find.text('Italy'), findsOneWidget);
    expect(m.count, 2);
  });
}
