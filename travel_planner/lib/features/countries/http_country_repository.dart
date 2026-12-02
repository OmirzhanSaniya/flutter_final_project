import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'countries_cache.dart';
import 'countries_result.dart';
import 'country.dart';
import 'country_repository.dart';

// The real catalogue: restcountries.com + the file cache.
class HttpCountryRepository implements CountryRepository {
  HttpCountryRepository(this._api, this._cache);

  final ApiClient _api;
  final CountriesCache _cache;

  static const _fields = {'fields': Country.fields};

  @override
  Future<CountriesResult> search({String query = '', String? region}) async {
    final q = query.trim();
    final path = q.isNotEmpty
        ? '/v3.1/name/$q'
        : region != null
        ? '/v3.1/region/$region'
        : '/v3.1/all';
    try {
      final fresh = await _fetchList(path);
      await _cache.save(fresh);
      return (items: fresh, fromCache: false);
    } on NotFoundException {
      // REST Countries answers 404 when no name matches: that is an
      // empty result, not an error.
      return (items: const <Country>[], fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow; // the honest offline view
      return (items: saved, fromCache: true);
    }
  }

  Future<List<Country>> _fetchList(String path) async {
    final json = await _api.get(_api.uri(path, _fields));
    try {
      final list = [
        for (final item in json as List<dynamic>)
          Country.fromJson(item as Map<String, dynamic>),
      ];
      // A sorted COPY; the server's list is never sorted in place.
      return [...list]..sort((a, b) => a.name.common.compareTo(b.name.common));
    } on TypeError catch (e) {
      // R15: the resource and the field are in the message.
      throw BadResponseException('countries $path: $e');
    }
  }

  @override
  Future<Country> getByCode(String code) async {
    final json = await _api.get(_api.uri('/v3.1/alpha/$code', _fields));
    try {
      // With ?fields= the API answers an object; without, a list of one.
      final map = json is List ? json.first : json;
      return Country.fromJson(map as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw BadResponseException('countries/$code: $e');
    }
  }
}
