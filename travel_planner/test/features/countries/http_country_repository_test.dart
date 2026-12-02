import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/countries/countries_cache.dart';
import 'package:travel_planner/features/countries/http_country_repository.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/test_api.dart';

void main() {
  test('search asks the API by name, with fields', () async {
    late Uri asked;
    final repo = HttpCountryRepository(
      testApi((req) async {
        asked = req.url;
        return jsonResponse('[$kazakhstanJson]', 200);
      }),
      CountriesCache(directory: tempDir()),
    );
    final result = await repo.search(query: 'kaz');
    expect(asked.path, '/v3.1/name/kaz');
    expect(asked.queryParameters['fields'], contains('cca3'));
    expect(result.items.single.name.common, 'Kazakhstan');
    expect(result.fromCache, isFalse);
  });

  test('404 on a name search is an empty list, not an error', () async {
    final repo = HttpCountryRepository(
      testApi((_) async => jsonResponse('{"status":404}', 404)),
      CountriesCache(directory: tempDir()),
    );
    final result = await repo.search(query: 'zzz');
    expect(result.items, isEmpty);
  });

  test('offline with a cache -> the saved list, fromCache', () async {
    final cache = CountriesCache(directory: tempDir());
    await HttpCountryRepository(
      testApi((_) async => jsonResponse('[$kazakhstanJson]', 200)),
      cache,
    ).search();
    final offline = HttpCountryRepository(
      testApi((_) async => throw const SocketException('down')),
      cache,
    );
    final result = await offline.search();
    expect(result.fromCache, isTrue);
    expect(result.items.single.code, 'KAZ');
  });

  test('offline with no cache -> NoConnectionException', () async {
    final repo = HttpCountryRepository(
      testApi((_) async => throw const SocketException('down')),
      CountriesCache(directory: tempDir()),
    );
    expect(repo.search(), throwsA(isA<NoConnectionException>()));
  });

  test('a broken field -> BadResponseException naming the resource', () async {
    final bad = kazakhstanJson.replaceFirst(
      '"population": 18754440',
      '"population": "many"',
    );
    final repo = HttpCountryRepository(
      testApi((_) async => jsonResponse('[$bad]', 200)),
      CountriesCache(directory: tempDir()),
    );
    expect(
      repo.search(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          contains('countries'),
        ),
      ),
    );
  });
}
