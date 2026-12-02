// "currencies": {"KZT": {"name": "Kazakhstani tenge", "symbol": "₸"}}
// The code is the KEY of the map, so it is passed in separately.
class Currency {
  const Currency({required this.code, required this.name, this.symbol});

  final String code;
  final String name;
  final String? symbol;

  factory Currency.fromJson(String code, Map<String, dynamic> json) => Currency(
    code: code,
    name: json['name'] as String,
    symbol: json['symbol'] as String?,
  );

  Map<String, dynamic> toJson() => {'name': name, 'symbol': symbol};
}
