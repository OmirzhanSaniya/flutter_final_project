import 'package:flutter/material.dart';

import '../countries/countries_screen.dart';
import '../settings/settings_screen.dart';
import '../trips/trips_screen.dart';
import 'trips_badge.dart';

// Three tabs. IndexedStack keeps each tab's scroll position.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  void _goTo(int tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          const CountriesScreen(),
          TripsScreen(onBrowse: () => _goTo(0)),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _goTo,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.public), label: 'Countries'),
          NavigationDestination(icon: TripsBadge(), label: 'My trips'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
