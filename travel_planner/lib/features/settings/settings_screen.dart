import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../auth/auth_model.dart';
import '../countries/countries_model.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _setRegion(BuildContext context, String? region) async {
    final countries = context.read<CountriesModel>();
    await context.read<SettingsModel>().setDefaultRegion(region);
    await countries.setRegion(region);
  }

  Future<void> _signOut(BuildContext context) async {
    await context.read<AuthModel>().logout();
    if (!context.mounted) return;
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: (v) => context.read<SettingsModel>().setDark(v),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: DropdownButtonFormField<String?>(
              initialValue: settings.defaultRegion,
              decoration: const InputDecoration(labelText: 'Default region'),
              items: [
                const DropdownMenuItem(value: null, child: Text('All')),
                for (final r in SettingsModel.regions)
                  DropdownMenuItem(value: r, child: Text(r)),
              ],
              onChanged: (r) => _setRegion(context, r),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.account_circle),
            title: const Text('Profile photo'),
            onTap: () => Navigator.of(context).pushNamed(Routes.profile),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.of(context).pushNamed(Routes.about),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}
