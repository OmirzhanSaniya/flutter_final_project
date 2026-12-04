import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/countries/country.dart';

import '../../helpers/fixtures.dart';

void main() {
  Map<String, dynamic> json() =>
      jsonDecode(kazakhstanJson) as Map<String, dynamic>;

  test('fromJson reads the nested objects', () {
    final c = Country.fromJson(json());
    expect(c.code, 'KAZ');
    expect(c.name.official, 'Republic of Kazakhstan');
    expect(c.capital, 'Astana');
    expect(c.currencies.single.symbol, '₸');
    expect(c.languages, ['Kazakh', 'Russian']);
    expect(c.flag.alt, isNotNull);
  });

  test('the PRIMARY capital wins, not the first in the list', () {
    expect(Country.fromJson(json()).capital, 'Astana'); // Almaty is first
  });

  test('an empty flag description becomes null alt text', () {
    final c = Country.fromJson(
      json()..['flag'] = {'url_png': 'x.png', 'description': ''},
    );
    expect(c.flag.alt, isNull);
  });

  test('toJson round-trips', () {
    final c = Country.fromJson(json());
    final again = Country.fromJson(c.toJson());
    expect(again, c);
    expect(again.currencies.single.code, 'KZT');
    expect(again.languages, c.languages);
  });

  test('population as a String throws at the cast', () {
    final bad = json()..['population'] = '18754440';
    expect(() => Country.fromJson(bad), throwsA(isA<TypeError>()));
  });

  test('no capital and no currencies are allowed', () {
    final c = Country.fromJson(
      json()
        ..remove('capitals')
        ..remove('currencies'),
    );
    expect(c.capital, isNull);
    expect(c.currencies, isEmpty);
  });
}
