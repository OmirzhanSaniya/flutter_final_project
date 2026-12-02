import 'package:flutter/material.dart';

import '../country.dart';
import 'country_card.dart';
import 'country_tile.dart';

// R27: a list on a phone, a grid from 600 px — decided by the space
// this widget actually gets (LayoutBuilder), not by the screen size.
class CountryResults extends StatelessWidget {
  const CountryResults(this.countries, {super.key});

  final List<Country> countries;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth >= 600) {
          return GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              childAspectRatio: 1.2,
            ),
            itemCount: countries.length,
            itemBuilder: (_, i) => CountryCard(countries[i]),
          );
        }
        return ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: countries.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (_, i) => CountryTile(countries[i]),
        );
      },
    );
  }
}
