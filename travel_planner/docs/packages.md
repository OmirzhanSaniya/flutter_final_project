# Packages — one-sentence verdicts (R33)

Order: publisher · last release · platforms · pub points · dependencies · licence.
Checked on pub.dev, November 2026. TODO: open each page once and correct a number if it changed.

**dependencies**
- **http** — verified dart.dev (the Dart team), 1.6.0 from November 2025, all six platforms, 160/160, depends on async / http_parser / meta / web, BSD-3-Clause.
- **provider** — verified dash-overflow.net (Remi Rousselet), 6.1.5+1 from August 2025, all six platforms, 150/160, depends on collection and nested, MIT.
- **shared_preferences** — verified flutter.dev, 2.5.6 from October 2026, all six platforms, 160/160, only its own platform packages, BSD-3-Clause.
- **flutter_secure_storage** — verified steenbakker.dev (a community maintainer), 11.2.0 from September 2026, all six platforms, 160/160, its platform packages and meta, BSD-3-Clause.
- **path_provider** — verified flutter.dev, 2.1.6 from June 2026, five platforms (no web), 160/160, only its platform packages, BSD-3-Clause.
- **image_picker** — verified flutter.dev, 1.2.4 from October 2026, all six platforms, 160/160, only its platform packages, Apache-2.0 + BSD-3-Clause.
- **permission_handler** — verified baseflow.com (a company), 13.0.2 from September 2026, Android / iOS / Windows / web, 160/160, its platform packages and meta, MIT.
- **url_launcher** — verified flutter.dev, 6.3.3 from October 2026, all six platforms, 160/160, only its platform packages, BSD-3-Clause.
- **package_info_plus** — verified fluttercommunity.dev, 10.2.2 from October 2026, all six platforms, 150/160, more dependencies than most (ffi, win32, http, path…), BSD-3-Clause.
- **cupertino_icons** — verified flutter.dev, 2.0.0 from September 2026, all six platforms, 160/160, no dependencies, MIT (the app uses 1.x from the template).

**dev_dependencies** (not in the app; used to build or test it)
- **flutter_lints** — verified flutter.dev, 6.0.0 from May 2025, all platforms, 160/160, depends on lints, BSD-3-Clause.
- **flutter_launcher_icons** — verified fluttercommunity.dev, 0.14.4 from June 2025, five platforms, 150/160, a command-line tool (image, yaml, args…), MIT.
- **flutter_native_splash** — verified jonhanson.net (one maintainer), 2.4.8 from May 2026, Android / iOS / web, 150/160, a command-line tool (image, xml, html…), MIT.
- **fake_async** — verified dart.dev, 1.3.3 from January 2025, all platforms, 150/160, depends on clock and collection, Apache-2.0 — lets a test move time forward (the 10-second timeout test runs in milliseconds).

`pubspec.lock` is committed: it is an app, every machine must build with the same versions.
`^1.6.0` accepts `>=1.6.0 <2.0.0` — fixes and features, never a breaking major version.
