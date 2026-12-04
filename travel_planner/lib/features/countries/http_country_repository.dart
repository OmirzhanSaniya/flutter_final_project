import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'countries_cache.dart';
import 'countries_result.dart';
import 'country.dart';
import 'country_repository.dart';

// The real catalogue: REST Countries v5 + the file cache.
//   https://api.restcountries.com/countries/v5
// Every answer is wrapped: {"data": {"objects": [...], "meta": {...}}}.
class HttpCountryRepository implements CountryRepository {
  HttpCountryRepository(this._api, this._cache);

  final ApiClient _api; // host + basePath /countries/v5 + the API key
  final CountriesCache _cache;

  /// The free plan returns at most 100 countries per request.
  static const pageSize = 100;

  @override
  Future<CountriesResult> search({String query = '', String? region}) async {
    final q = query.trim();
    // F4: the search goes to the API's own query (substring, any case).
    final (path, params) = q.isNotEmpty
        ? ('/names.common', {'q': q})
        : region != null
        ? ('', {'region': region}) // a filter on the list
        : ('', <String, String>{}); // everything
    try {
      final fresh = await _fetchAll(path, params);
      await _cache.save(fresh);
      return (items: fresh, fromCache: false);
    } on NotFoundException {
      // No match is an empty result, not an error.
      return (items: const <Country>[], fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow; // the honest offline view
      return (items: saved, fromCache: true);
    }
  }

  // Pages of 100 until the server says there is no more (about 250
  // countries = 3 requests for "all", 1 for a search or a region).
  Future<List<Country>> _fetchAll(
    String path,
    Map<String, String> params,
  ) async {
    final all = <Country>[];
    for (var offset = 0; ; offset += pageSize) {
      final page = await _fetchPage(path, {
        ...params,
        'limit': '$pageSize',
        'offset': '$offset',
      });
      all.addAll(page.items);
      if (!page.more || page.items.isEmpty) break;
    }
    // A sorted COPY; the server's list is never sorted in place.
    return [...all]..sort((a, b) => a.name.common.compareTo(b.name.common));
  }

  Future<({List<Country> items, bool more})> _fetchPage(
    String path,
    Map<String, String> params,
  ) async {
    final json = await _api.get(
      _api.uri(path, {...params, 'response_fields': Country.fields}),
    );
    try {
      final data =
          (json as Map<String, dynamic>)['data'] as Map<String, dynamic>;
      final meta = data['meta'] as Map<String, dynamic>?;
      return (
        items: [
          for (final item in data['objects'] as List<dynamic>)
            Country.fromJson(item as Map<String, dynamic>),
        ],
        more: meta?['more'] == true,
      );
    } on TypeError catch (e) {
      // R15: the resource and the field are in the message.
      throw BadResponseException('countries $path: $e');
    }
  }

  @override
  Future<Country> getByCode(String code) async {
    final page = await _fetchPage('/codes.alpha_3/$code', {});
    // v5 answers a list of one, never a bare object.
    if (page.items.isEmpty) throw const NotFoundException();
    return page.items.first;
  }
}
