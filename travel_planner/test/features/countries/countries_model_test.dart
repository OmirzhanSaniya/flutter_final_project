import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/countries/countries_model.dart';
import 'package:travel_planner/features/countries/fake_country_repository.dart';

void main() {
  test('load -> items, sorted by name', () async {
    final m = CountriesModel(FakeCountryRepository());
    await m.load();
    expect(m.items.map((c) => c.name.common), ['Italy', 'Japan', 'Kazakhstan']);
    expect(m.loading, isFalse);
    expect(m.error, isNull);
  });

  test('load -> NoConnection sets error', () async {
    final m = CountriesModel(FakeCountryRepository(fail: true));
    await m.load();
    expect(m.error, isA<NoConnectionException>());
    expect(m.loading, isFalse);
  });

  test('the region filter goes to the repository', () async {
    final m = CountriesModel(FakeCountryRepository(), region: 'Europe');
    await m.load();
    expect(m.items.single.code, 'ITA');
  });

  test('F4: typing "jap" fast sends ONE request, after the pause', () {
    fakeAsync((async) {
      final repo = FakeCountryRepository();
      final m = CountriesModel(repo);
      m.onQueryChanged('j');
      async.elapse(const Duration(milliseconds: 100));
      m.onQueryChanged('ja');
      async.elapse(const Duration(milliseconds: 100));
      m.onQueryChanged('jap');
      async.elapse(const Duration(milliseconds: 399));
      expect(repo.queries, isEmpty); // still typing
      async.elapse(const Duration(milliseconds: 1));
      async.flushMicrotasks();
      expect(repo.queries, ['jap']); // one request, the last text
      expect(m.items.single.code, 'JPN');
    });
  });

  test('F4: dispose cancels a pending search', () {
    fakeAsync((async) {
      final repo = FakeCountryRepository();
      final m = CountriesModel(repo);
      m.onQueryChanged('ita');
      m.dispose();
      async.elapse(const Duration(seconds: 1));
      expect(repo.queries, isEmpty);
    });
  });
}
