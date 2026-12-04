// REST Countries v5: "flag": {"url_png": "...", "url_svg": "...",
// "description": "...", "emoji": "🇰🇿", ...}. We keep two of them.
class CountryFlag {
  const CountryFlag({required this.png, this.alt});

  final String png; // flag.url_png
  final String? alt; // flag.description — "" in the API means "none"

  factory CountryFlag.fromJson(Map<String, dynamic> json) {
    final description = json['description'] as String?;
    return CountryFlag(
      png: json['url_png'] as String,
      alt: (description == null || description.isEmpty) ? null : description,
    );
  }

  Map<String, dynamic> toJson() => {'url_png': png, 'description': alt};
}
