import 'package:flutter/material.dart';

import '../country.dart';

// The nested objects, rendered: name, currencies, languages.
class CountryFacts extends StatelessWidget {
  const CountryFacts(this.country, {super.key});

  final Country country;

  @override
  Widget build(BuildContext context) {
    final c = country;
    final currencies = c.currencies
        .map(
          (x) =>
              '${x.name} (${x.code}${x.symbol == null ? '' : ', ${x.symbol}'})',
        )
        .join('\n');
    return Column(
      children: [
        ListTile(
          title: const Text('Official name'),
          subtitle: Text(c.name.official),
        ),
        ListTile(
          title: const Text('Capital'),
          subtitle: Text(c.capital ?? '—'),
        ),
        ListTile(
          title: const Text('Region'),
          subtitle: Text([c.region, ?c.subregion].join(' · ')),
        ),
        ListTile(
          title: const Text('Population'),
          subtitle: Text('${c.population}'),
        ),
        ListTile(
          title: const Text('Currencies'),
          subtitle: Text(currencies.isEmpty ? '—' : currencies),
        ),
        ListTile(
          title: const Text('Languages'),
          subtitle: Text(c.languages.isEmpty ? '—' : c.languages.join(', ')),
        ),
      ],
    );
  }
}
