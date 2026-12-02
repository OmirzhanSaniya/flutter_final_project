import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/api_error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/message_view.dart';
import '../../core/widgets/stale_banner.dart';
import 'countries_model.dart';
import 'widgets/country_results.dart';
import 'widgets/country_search_field.dart';

// The catalogue: four states (R21), search as you type (F4), pull to refresh,
// a stale banner when offline (R30), a grid at 600 px (R27).
class CountriesScreen extends StatelessWidget {
  const CountriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<CountriesModel>(); // show -> watch
    final error = m.error;
    final Widget content;
    if (m.loading) {
      content = const LoadingView();
    } else if (error != null) {
      content = ApiErrorView(error, onRetry: m.load);
    } else if (m.items.isEmpty) {
      content = MessageView(
        icon: Icons.travel_explore,
        title: 'No countries match "${m.query}"',
        detail: 'Try another name.',
        actionLabel: 'Show all',
        onAction: () => context.read<CountriesModel>().search(''),
      );
    } else {
      content = CountryResults(m.items);
    }

    return Scaffold(
      appBar: AppBar(title: Text(m.region ?? 'All countries')),
      body: Column(
        children: [
          CountrySearchField(
            initial: m.query,
            onChanged: context.read<CountriesModel>().onQueryChanged,
            onSubmit: (q) => context.read<CountriesModel>().search(q),
          ),
          if (m.fromCache) StaleBanner(onRetry: m.load),
          Expanded(
            child: RefreshIndicator(onRefresh: m.load, child: content),
          ),
        ],
      ),
    );
  }
}
