import 'country_flag.dart';
import 'country_name.dart';
import 'currency.dart';

// R13 / R14: immutable, const, copyWith, fromJson / toJson round-trip.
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

  final String code; // cca3, e.g. KAZ
  final CountryName name; // nested
  final String region;
  final String? subregion;
  final String? capital; // the API sends a list; most have one
  final int population; // read as num, converted
  final CountryFlag flag; // nested
  final List<Currency> currencies;
  final List<String> languages;
  final String? mapsUrl; // maps.googleMaps, opened with url_launcher

  /// The fields we ask for: REST Countries allows at most 10 at a time.
  static const fields =
      'name,cca3,capital,region,subregion,population,flags,currencies,languages,maps';

  factory Country.fromJson(Map<String, dynamic> json) {
    final capitals = json['capital'] as List<dynamic>?;
    final currencies = json['currencies'] as Map<String, dynamic>?;
    final languages = json['languages'] as Map<String, dynamic>?;
    final maps = json['maps'] as Map<String, dynamic>?;
    return Country(
      code: json['cca3'] as String,
      name: CountryName.fromJson(json['name'] as Map<String, dynamic>),
      region: json['region'] as String,
      subregion: json['subregion'] as String?,
      capital: (capitals == null || capitals.isEmpty)
          ? null
          : capitals.first as String,
      population: (json['population'] as num).toInt(),
      flag: CountryFlag.fromJson(json['flags'] as Map<String, dynamic>),
      currencies: [
        for (final e in (currencies ?? const {}).entries)
          Currency.fromJson(e.key, e.value as Map<String, dynamic>),
      ],
      languages: [for (final v in (languages ?? const {}).values) v as String],
      mapsUrl: maps?['googleMaps'] as String?,
    );
  }

  // The same shape the server sent (so the cache can read it back).
  Map<String, dynamic> toJson() => {
    'cca3': code,
    'name': name.toJson(),
    'region': region,
    'subregion': subregion,
    'capital': [?capital],
    'population': population,
    'flags': flag.toJson(),
    'currencies': {for (final c in currencies) c.code: c.toJson()},
    'languages': {for (final (i, l) in languages.indexed) 'l$i': l},
    'maps': {'googleMaps': mapsUrl},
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
