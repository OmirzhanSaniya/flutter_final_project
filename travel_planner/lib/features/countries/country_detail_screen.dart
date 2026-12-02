import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/routes.dart';
import '../trips/trip.dart';
import '../trips/trip_form_args.dart';
import 'country.dart';
import 'country_repository.dart';
import 'widgets/country_facts.dart';

class CountryDetailScreen extends StatefulWidget {
  const CountryDetailScreen(this.country, {super.key});

  final Country country; // what the list already had

  @override
  State<CountryDetailScreen> createState() => _CountryDetailScreenState();
}

class _CountryDetailScreenState extends State<CountryDetailScreen> {
  // R12: the fresh copy is a Future in a FIELD and FutureBuilder shows
  // it. Back during the load -> FutureBuilder is gone, the late answer
  // is ignored, the console stays clean (no setState after dispose).
  late final Future<Country> _fresh;

  @override
  void initState() {
    super.initState();
    // read (not watch), once, outside build.
    _fresh = context.read<CountryRepository>().getByCode(widget.country.code);
  }

  Future<void> _openMap(String url) async {
    final ok = await launchUrl(Uri.parse(url)); // R27: the bool is checked
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('No app can open this')));
    }
  }

  Future<void> _addTrip(Country country) async {
    final saved = await Navigator.of(
      context,
    ).pushNamed<Trip>(Routes.tripForm, arguments: TripFormArgs.create(country));
    // The three lines after await: null, mounted, then act.
    if (saved == null) return;
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Trip to ${saved.countryName} saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Country>(
      future: _fresh,
      initialData: widget.country,
      builder: (context, snapshot) {
        final c = snapshot.data ?? widget.country; // on error: keep the old
        final maps = c.mapsUrl;
        return Scaffold(
          appBar: AppBar(title: Text(c.name.common)),
          body: ListView(
            children: [
              AspectRatio(
                aspectRatio: 2,
                child: Image.network(
                  c.flag.png,
                  semanticLabel: c.flag.alt,
                  errorBuilder: (_, _, _) => const Icon(Icons.flag, size: 64),
                ),
              ),
              CountryFacts(c),
              if (maps != null)
                ListTile(
                  leading: const Icon(Icons.map),
                  title: const Text('Open in Google Maps'),
                  onTap: () => _openMap(maps),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _addTrip(c),
            icon: const Icon(Icons.add),
            label: const Text('Add to my trips'),
          ),
        );
      },
    );
  }
}
