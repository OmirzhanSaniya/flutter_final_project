import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/api_error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/message_view.dart';
import 'trips_model.dart';
import 'widgets/trip_list.dart';

// The collection: the same four states as the catalogue (R21).
class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key, required this.onBrowse});

  final VoidCallback onBrowse; // the empty state's action

  @override
  Widget build(BuildContext context) {
    final m = context.watch<TripsModel>();
    final error = m.error;
    final Widget content;
    if (m.loading) {
      content = const LoadingView();
    } else if (error != null) {
      content = ApiErrorView(error, onRetry: m.load);
    } else if (m.items.isEmpty) {
      content = MessageView(
        icon: Icons.luggage,
        title: 'No trips yet',
        detail: 'Pick a country and add your first trip.',
        actionLabel: 'Browse countries',
        onAction: onBrowse,
      );
    } else {
      content = TripList(m.items);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('My trips')),
      body: RefreshIndicator(onRefresh: m.load, child: content),
    );
  }
}
