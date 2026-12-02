import 'package:flutter/material.dart';

import '../../../core/routes.dart';
import '../country.dart';

// One row in the list (narrow screens).
class CountryTile extends StatelessWidget {
  const CountryTile(this.country, {super.key});

  final Country country;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: SizedBox(
        width: 48,
        child: Image.network(
          country.flag.png,
          errorBuilder: (_, _, _) => const Icon(Icons.flag),
        ),
      ),
      title: Text(country.name.common),
      subtitle: Text(country.capital ?? country.region),
      onTap: () =>
          Navigator.of(context)
              .pushNamed(Routes.countryDetail, arguments: country),
    );
  }
}
