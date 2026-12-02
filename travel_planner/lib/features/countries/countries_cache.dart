import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'country.dart';

// R30: the last good list, in Documents (never Temporary — R32).
class CountriesCache {
  CountriesCache({Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _directory; // tests pass a temp dir

  Future<File> _file() async {
    final dir = await _directory();
    return File('${dir.path}${Platform.pathSeparator}countries.json');
  }

  Future<void> save(List<Country> list) async {
    final file = await _file();
    await file.writeAsString(jsonEncode([for (final c in list) c.toJson()]));
  }

  /// null = nothing saved yet.
  Future<List<Country>?> load() async {
    final file = await _file();
    if (!await file.exists()) return null;
    try {
      final json = jsonDecode(await file.readAsString()) as List<dynamic>;
      return [
        for (final item in json) Country.fromJson(item as Map<String, dynamic>),
      ];
    } on FormatException catch (e) {
      log('countries cache is broken: $e', name: 'cache');
      return null;
    } on TypeError catch (e) {
      log('countries cache has an old shape: $e', name: 'cache');
      return null;
    }
  }
}
