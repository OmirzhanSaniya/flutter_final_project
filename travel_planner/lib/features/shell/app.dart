import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../about/about_screen.dart';
import '../auth/auth_model.dart';
import '../auth/login_screen.dart';
import '../countries/country.dart';
import '../countries/country_detail_screen.dart';
import '../countries/country_repository.dart';
import '../expenses/expense.dart';
import '../expenses/expense_form_args.dart';
import '../expenses/expense_form_screen.dart';
import '../expenses/expense_repository.dart';
import '../expenses/trip_budget_model.dart';
import '../expenses/trip_budget_screen.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_model.dart';
import '../trips/trip.dart';
import '../trips/trip_form_args.dart';
import '../trips/trip_form_screen.dart';
import 'home_shell.dart';

class App extends StatelessWidget {
  const App({super.key, this.navigatorKey});

  /// F3: main.dart uses it to close every screen after a 401.
  final GlobalKey<NavigatorState>? navigatorKey;

  // Screens with arguments get them typed, through onGenerateRoute.
  static Route<dynamic>? _route(RouteSettings s) {
    final args = s.arguments;
    final Widget? page = switch (s.name) {
      Routes.countryDetail when args is Country => CountryDetailScreen(args),
      Routes.tripForm when args is TripFormArgs => TripFormScreen(args),
      // A model per opened trip: created with the route, disposed with it.
      Routes.tripBudget when args is Trip => ChangeNotifierProvider(
        create: (c) => TripBudgetModel(
          args,
          c.read<CountryRepository>(),
          c.read<ExpenseRepository>(),
        )..load(),
        child: const TripBudgetScreen(),
      ),
      Routes.expenseForm when args is ExpenseFormArgs => ExpenseFormScreen(
        args,
      ),
      Routes.profile => const ProfileScreen(),
      Routes.about => const AboutScreen(),
      _ => null,
    };
    if (page == null) return null;
    // The form returns the saved Trip through pop (R25).
    if (s.name == Routes.tripForm) {
      return MaterialPageRoute<Trip>(settings: s, builder: (_) => page);
    }
    if (s.name == Routes.expenseForm) {
      return MaterialPageRoute<Expense>(settings: s, builder: (_) => page);
    }
    return MaterialPageRoute<void>(settings: s, builder: (_) => page);
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.select<SettingsModel, bool>((s) => s.dark);
    final signedIn = context.select<AuthModel, bool>((a) => a.signedIn);
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Travel planner',
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
      ),
      // R28: the first screen depends on the stored token.
      home: signedIn ? const HomeShell() : const LoginScreen(),
      onGenerateRoute: _route,
      onUnknownRoute: (s) => MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Center(child: Text('Not found'))),
      ),
    );
  }
}
