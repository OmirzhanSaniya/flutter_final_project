// Nested object: "flags": {"png": "...", "svg": "...", "alt": "..."}
class CountryFlag {
  const CountryFlag({required this.png, this.alt});

  final String png;
  final String? alt; // not every country has a description

  factory CountryFlag.fromJson(Map<String, dynamic> json) =>
      CountryFlag(png: json['png'] as String, alt: json['alt'] as String?);

  Map<String, dynamic> toJson() => {'png': png, 'alt': alt};
}
