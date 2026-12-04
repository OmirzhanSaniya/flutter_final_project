// REST Countries v5: "currencies": [{"code": "KZT", "name": "Kazakhstani tenge", "symbol": "₸"}]
// A list of objects; the code is a field of each object.
class Currency {
  const Currency({required this.code, required this.name, this.symbol});

  final String code;
  final String name;
  final String? symbol;

  factory Currency.fromJson(Map<String, dynamic> json) => Currency(
    code: json['code'] as String,
    name: json['name'] as String,
    symbol: json['symbol'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'code': code,
    'name': name,
    'symbol': symbol,
  };
}
