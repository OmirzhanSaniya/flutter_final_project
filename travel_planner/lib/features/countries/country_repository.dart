import 'countries_result.dart';
import 'country.dart';

// R7: the contract. CountriesModel only knows this.
abstract interface class CountryRepository {
  /// Search by name through the API's own query (R22); an empty query
  /// lists a region (or everything when [region] is null).
  Future<CountriesResult> search({String query = '', String? region});

  Future<Country> getByCode(String code);
}
