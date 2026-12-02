import 'package:flutter/material.dart';

import '../../../core/widgets/date_field.dart';
import '../money.dart';
import '../trip_budget_model.dart';

// F5: what the join gives — the trip, its country from the catalogue
// and the expenses, in one card. Only shows values the model computed.
class BudgetSummary extends StatelessWidget {
  const BudgetSummary(this.m, {super.key});

  final TripBudgetModel m;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trip = m.trip;
    final country = m.country;
    final currency = m.localCurrency;
    final barColor = m.overBudget ? theme.colorScheme.error : null;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: country == null
                ? const Icon(Icons.flag)
                : Image.network(
                    country.flag.png,
                    width: 48,
                    errorBuilder: (_, _, _) => const Icon(Icons.flag),
                  ),
            title: Text(trip.countryName, style: theme.textTheme.titleLarge),
            subtitle: Text(
              '${DateField.format(trip.startDate)} – '
              '${DateField.format(trip.endDate)} · ${trip.nights} nights',
            ),
          ),
          if (country?.capital case final capital?) Text('Capital: $capital'),
          if (currency != null) Text('Local currency: $currency'),
          const SizedBox(height: 16),
          Text(
            'Spent ${money(m.spent)} of ${money(trip.budget)}',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: m.usedShare.clamp(0, 1).toDouble(),
            color: barColor,
          ),
          const SizedBox(height: 8),
          Text(
            m.overBudget
                ? 'Over budget by ${money(-m.left)}'
                : 'Left: ${money(m.left)}',
            style: TextStyle(color: barColor),
          ),
          const SizedBox(height: 16),
          for (final (category, total) in m.byCategory)
            Row(
              children: [
                Expanded(child: Text(category.label)),
                Text(money(total)),
              ],
            ),
        ],
      ),
    );
  }
}
