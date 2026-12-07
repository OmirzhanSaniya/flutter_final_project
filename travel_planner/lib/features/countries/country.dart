import 'country_flag.dart';
import 'country_name.dart';
import 'currency.dart';

// R13 / R14: immutable, const, copyWith, fromJson / toJson round-trip.
// The JSON shape is REST Countries v5 (v3.1 was switched off in 2026).
// Every `as` is a claim about the JSON; a broken one throws and the
// repository turns it into BadResponseException (R15).
class Country {
  const Country({
    required this.code,
    required this.name,
    required this.region,
    this.subregion,
    this.capital,
    required this.population,
    required this.flag,
    this.currencies = const [],
    this.languages = const [],
    this.mapsUrl,
  });

  final String code; // codes.alpha_3, e.g. KAZ
  final CountryName name; // names {common, official} — nested
  final String region;
  final String? subregion;
  final String? capital; // the API sends a LIST of objects; we keep one
  final int population; // read as num, converted
  final CountryFlag flag; // flag {url_png, description} — nested
  final List<Currency> currencies; // a list of {code, name, symbol}
  final List<String> languages; // a list of {name, ...} — we keep the names
  final String? mapsUrl; // links.google_maps, opened with url_launcher

  /// REST Countries v5: ask only for what we show (response_fields).
  /// A full v5 country is ~15 KB (translations, leaders...); this keeps
  /// the list and the cache small.
  static const fields =
      'names.common,names.official,codes.alpha_3,capitals,region,subregion,'
      'population,flag.url_png,flag.description,currencies,languages,'
      'links.google_maps';

  factory Country.fromJson(Map<String, dynamic> json) {
    final codes = json['codes'] as Map<String, dynamic>;
    final capitals = json['capitals'] as List<dynamic>?;
    final currencies = json['currencies'] as List<dynamic>?;
    final languages = json['languages'] as List<dynamic>?;
    final links = json['links'] as Map<String, dynamic>?;
    return Country(
      code: codes['alpha_3'] as String,
      name: CountryName.fromJson(json['names'] as Map<String, dynamic>),
      region: json['region'] as String,
      subregion: _blankToNull(json['subregion'] as String?),
      capital: _primaryCapital(capitals),
      population: (json['population'] as num).toInt(),
      flag: CountryFlag.fromJson(json['flag'] as Map<String, dynamic>),
      currencies: [
        for (final c in currencies ?? const [])
          Currency.fromJson(c as Map<String, dynamic>),
      ],
      languages: [
        for (final l in languages ?? const [])
          (l as Map<String, dynamic>)['name'] as String,
      ],
      mapsUrl: links?['google_maps'] as String?,
    );
  }

  /// "capitals": [{"name": "Ottawa", "attributes": {"primary": true}}]
  /// The primary one, else the first, else null (some have none).
  static String? _primaryCapital(List<dynamic>? capitals) {
    if (capitals == null || capitals.isEmpty) return null;
    final list = [for (final c in capitals) c as Map<String, dynamic>];
    final primary = list.where((c) {
      final attributes = c['attributes'] as Map<String, dynamic>?;
      return attributes?['primary'] == true;
    });
    return (primary.isEmpty ? list.first : primary.first)['name'] as String;
  }

  static String? _blankToNull(String? s) => (s == null || s.isEmpty) ? null : s;

  // The same shape the server sent (so the cache reads it back with
  // the same fromJson).
  Map<String, dynamic> toJson() => {
    'codes': {'alpha_3': code},
    'names': name.toJson(),
    'region': region,
    'subregion': subregion,
    'capitals': [
      if (capital case final c?)
        {
          'name': c,
          'attributes': {'primary': true},
        },
    ],
    'population': population,
    'flag': flag.toJson(),
    'currencies': [for (final c in currencies) c.toJson()],
    'languages': [
      for (final l in languages) {'name': l},
    ],
    'links': {'google_maps': mapsUrl},
  };

  Country copyWith({String? capital, int? population}) => Country(
    code: code,
    name: name,
    region: region,
    subregion: subregion,
    capital: capital ?? this.capital,
    population: population ?? this.population,
    flag: flag,
    currencies: currencies,
    languages: languages,
    mapsUrl: mapsUrl,
  );

  @override
  bool operator ==(Object other) => other is Country && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => 'Country($code ${name.common})';
}
