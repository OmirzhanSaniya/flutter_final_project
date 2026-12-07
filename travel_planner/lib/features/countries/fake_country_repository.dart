import '../../core/api/api_exception.dart';
import 'countries_result.dart';
import 'country.dart';
import 'country_repository.dart';

// R7 / R19: deterministic, no network, fails on demand.
// Built from JSON maps, so a broken map breaks fromJson like a server.
class FakeCountryRepository implements CountryRepository {
  FakeCountryRepository({this.fail = false, this.delay = Duration.zero});

  bool fail; // true -> NoConnectionException
  final Duration delay;

  /// Every query that reached the "server" — the debounce test reads it.
  final List<String> queries = [];

  // The REST Countries v5 shape (only the fields we ask for).
  static const json = <Map<String, dynamic>>[
    {
      'codes': {'alpha_3': 'KAZ'},
      'names': {'common': 'Kazakhstan', 'official': 'Republic of Kazakhstan'},
      'capitals': [
        {
          'name': 'Astana',
          'attributes': {'primary': true},
        },
      ],
      'region': 'Asia',
      'subregion': 'Central Asia',
      'population': 20330104,
      'flag': {
        'url_png': 'https://flags.restcountries.com/v5/w640/kz.png',
        'description': 'A sky-blue flag with a golden sun and an eagle.',
      },
      'currencies': [
        {'code': 'KZT', 'name': 'Kazakhstani tenge', 'symbol': '₸'},
      ],
      'languages': [
        {'name': 'Kazakh'},
        {'name': 'Russian'},
      ],
      'links': {'google_maps': 'https://goo.gl/maps/8VohJGu7ShuzZYyeA'},
    },
    {
      'codes': {'alpha_3': 'JPN'},
      'names': {'common': 'Japan', 'official': 'Japan'},
      'capitals': [
        {
          'name': 'Tokyo',
          'attributes': {'primary': true},
        },
      ],
      'region': 'Asia',
      'subregion': 'Eastern Asia',
      'population': 123210000,
      'flag': {'url_png': 'https://flags.restcountries.com/v5/w640/jp.png'},
      'currencies': [
        {'code': 'JPY', 'name': 'Japanese yen', 'symbol': '¥'},
      ],
      'languages': [
        {'name': 'Japanese'},
      ],
      'links': {'google_maps': 'https://goo.gl/maps/NGTLSCSrA8bMrvnX9'},
    },
    {
      'codes': {'alpha_3': 'ITA'},
      'names': {'common': 'Italy', 'official': 'Italian Republic'},
      'capitals': [
        {
          'name': 'Rome',
          'attributes': {'primary': true},
        },
      ],
      'region': 'Europe',
      'subregion': 'Southern Europe',
      'population': 58993475,
      'flag': {'url_png': 'https://flags.restcountries.com/v5/w640/it.png'},
      'currencies': [
        {'code': 'EUR', 'name': 'Euro', 'symbol': '€'},
      ],
      'languages': [
        {'name': 'Italian'},
      ],
      'links': {'google_maps': 'https://goo.gl/maps/8M1K27TDj7StTRTq8'},
    },
  ];

  Future<void> _wait() async {
    await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  List<Country> get _all => [for (final j in json) Country.fromJson(j)];

  @override
  Future<CountriesResult> search({String query = '', String? region}) async {
    queries.add(query);
    await _wait();
    final q = query.trim().toLowerCase();
    final items = [
      for (final c in _all)
        if ((q.isEmpty || c.name.common.toLowerCase().contains(q)) &&
            (q.isNotEmpty || region == null || c.region == region))
          c,
    ]..sort((a, b) => a.name.common.compareTo(b.name.common));
    return (items: items, fromCache: false);
  }

  @override
  Future<Country> getByCode(String code) async {
    await _wait();
    for (final c in _all) {
      if (c.code == code) return c;
    }
    throw const NotFoundException();
  }
}
