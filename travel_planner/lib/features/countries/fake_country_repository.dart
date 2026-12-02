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

  static const json = <Map<String, dynamic>>[
    {
      'cca3': 'KAZ',
      'name': {'common': 'Kazakhstan', 'official': 'Republic of Kazakhstan'},
      'capital': ['Astana'],
      'region': 'Asia',
      'subregion': 'Central Asia',
      'population': 20330104,
      'flags': {
        'png': 'https://flagcdn.com/w320/kz.png',
        'alt': 'A sky-blue flag with a golden sun and an eagle.',
      },
      'currencies': {
        'KZT': {'name': 'Kazakhstani tenge', 'symbol': '₸'},
      },
      'languages': {'kaz': 'Kazakh', 'rus': 'Russian'},
      'maps': {'googleMaps': 'https://goo.gl/maps/8VohJGu7ShuzZYyeA'},
    },
    {
      'cca3': 'JPN',
      'name': {'common': 'Japan', 'official': 'Japan'},
      'capital': ['Tokyo'],
      'region': 'Asia',
      'subregion': 'Eastern Asia',
      'population': 123210000,
      'flags': {'png': 'https://flagcdn.com/w320/jp.png'},
      'currencies': {
        'JPY': {'name': 'Japanese yen', 'symbol': '¥'},
      },
      'languages': {'jpn': 'Japanese'},
      'maps': {'googleMaps': 'https://goo.gl/maps/NGTLSCSrA8bMrvnX9'},
    },
    {
      'cca3': 'ITA',
      'name': {'common': 'Italy', 'official': 'Italian Republic'},
      'capital': ['Rome'],
      'region': 'Europe',
      'subregion': 'Southern Europe',
      'population': 58993475,
      'flags': {'png': 'https://flagcdn.com/w320/it.png'},
      'currencies': {
        'EUR': {'name': 'Euro', 'symbol': '€'},
      },
      'languages': {'ita': 'Italian'},
      'maps': {'googleMaps': 'https://goo.gl/maps/8M1K27TDj7StTRTq8'},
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
