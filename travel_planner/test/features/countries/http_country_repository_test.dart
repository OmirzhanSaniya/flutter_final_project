import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/countries/countries_cache.dart';
import 'package:travel_planner/features/countries/http_country_repository.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/test_api.dart';

void main() {
  test('search asks v5 by name, with response_fields and a page', () async {
    late Uri asked;
    final repo = HttpCountryRepository(
      testApi((req) async {
        asked = req.url;
        return jsonResponse(v5Page([kazakhstanJson]), 200);
      }, basePath: '/countries/v5'),
      CountriesCache(directory: tempDir()),
    );
    final result = await repo.search(query: 'kaz');
    expect(asked.path, '/countries/v5/names.common');
    expect(asked.queryParameters['q'], 'kaz');
    expect(asked.queryParameters['limit'], '100');
    expect(asked.queryParameters['response_fields'], contains('codes.alpha_3'));
    expect(result.items.single.name.common, 'Kazakhstan');
    expect(result.fromCache, isFalse);
  });

  test('"all" follows meta.more: two pages, one sorted list', () async {
    final offsets = <String>[];
    final italy = kazakhstanJson
        .replaceFirst('"KAZ"', '"ITA"')
        .replaceFirst('"common": "Kazakhstan"', '"common": "Italy"');
    final repo = HttpCountryRepository(
      testApi((req) async {
        final offset = req.url.queryParameters['offset']!; // always sent
        offsets.add(offset);
        return offset == '0'
            ? jsonResponse(v5Page([kazakhstanJson], more: true), 200)
            : jsonResponse(v5Page([italy]), 200);
      }),
      CountriesCache(directory: tempDir()),
    );
    final result = await repo.search();
    expect(offsets, ['0', '100']);
    expect(result.items.map((c) => c.code), ['ITA', 'KAZ']);
  });

  test('getByCode reads the one object out of data.objects', () async {
    late Uri asked;
    final repo = HttpCountryRepository(
      testApi((req) async {
        asked = req.url;
        return jsonResponse(v5Page([kazakhstanJson]), 200);
      }),
      CountriesCache(directory: tempDir()),
    );
    final c = await repo.getByCode('KAZ');
    expect(asked.path, '/codes.alpha_3/KAZ');
    expect(c.capital, 'Astana');
  });

  test('getByCode with an empty objects list -> NotFound', () {
    final repo = HttpCountryRepository(
      testApi((_) async => jsonResponse(v5Page([]), 200)),
      CountriesCache(directory: tempDir()),
    );
    expect(repo.getByCode('XXX'), throwsA(isA<NotFoundException>()));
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
      testApi((_) async => jsonResponse(v5Page([kazakhstanJson]), 200)),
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
      testApi((_) async => jsonResponse(v5Page([bad]), 200)),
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
