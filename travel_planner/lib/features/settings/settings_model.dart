import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// R20: settings in shared_preferences, read in main() BEFORE runApp and
// handed in through the constructor — no flash of the wrong theme.
class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this.dark,
    this.defaultRegion,
    this.avatarPath,
  });

  final SharedPreferencesAsync _prefs;

  static const regions = ['Africa', 'Americas', 'Asia', 'Europe', 'Oceania'];

  bool dark;
  String? defaultRegion; // the catalogue's default filter; null = all
  String? avatarPath; // R32: the photo path survives a restart

  // notifyListeners() FIRST: the screen must not wait for the disk.
  Future<void> setDark(bool v) async {
    dark = v;
    notifyListeners();
    await _prefs.setBool('darkMode', v);
  }

  Future<void> setDefaultRegion(String? region) async {
    defaultRegion = region;
    notifyListeners();
    if (region == null) {
      await _prefs.remove('defaultRegion');
    } else {
      await _prefs.setString('defaultRegion', region);
    }
  }

  Future<void> setAvatarPath(String path) async {
    avatarPath = path;
    notifyListeners();
    await _prefs.setString('avatarPath', path);
  }
}
