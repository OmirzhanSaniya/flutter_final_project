import 'package:flutter/material.dart';

import '../../../core/routes.dart';
import '../country.dart';

// One cell in the grid (600 px and wider).
class CountryCard extends StatelessWidget {
  const CountryCard(this.country, {super.key});

  final Country country;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.of(context)
                .pushNamed(Routes.countryDetail, arguments: country),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Image.network(
                country.flag.png,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(Icons.flag),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                country.name.common,
                style: text.titleSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
