# Travel planner — a Flutter app for trips on a budget

A student who travels on a small budget picks a country, plans the trip and sees,
while travelling, how much of the budget is left.

| Countries | Trip budget | My trips | Offline |
|---|---|---|---|
| ![countries](docs/countries.png) | ![budget](docs/budget.png) | ![trips](docs/trips.png) | ![offline](docs/offline.png) |

> TODO: four screenshots into `docs/`, and the two-minute recording of the main flow
> (`docs/demo.mp4` or a link here).

## Run it

The catalogue needs a free REST Countries key. Put it in `env/key.json` (ignored by git):
`{"COUNTRIES_KEY": "your key"}`. Without it the catalogue shows an error; fakes need no key.

```
flutter pub get
flutter run --dart-define=USE_FAKES=true                # no network needed (the defence mode)
flutter run --dart-define-from-file=env/local.json --dart-define-from-file=env/key.json   # real APIs
flutter test                                            # 80 tests, offline, ~10 s
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json --dart-define-from-file=env/key.json
```
Release APK (arm64): see **Releases** → v1.1.0.

## Architecture (five lines)
- `lib/features/<name>/` — model, repository (interface + Http + Fake), ChangeNotifier, screens: `countries`, `trips`, `expenses`
- `lib/core/api/` — ApiClient: Uri.https, 10 s timeout, Bearer token, 401 → sign out, sealed ApiException
- `lib/core/widgets/` — one shared set of loading / error / empty / stale views, dialogs, date field
- storage: secure storage (token), shared_preferences (settings), files in Documents (catalogue cache, photo)
- `main.dart` is the only composition root; `tool/check_layers.sh` proves the layers

## Data
- Catalogue: REST Countries v5 — `https://api.restcountries.com/countries/v5` (API key, free plan 1000 requests/month)
- Collection: MockAPI — `https://6b1011a5c997849d0c515801.mockapi.io/api/v1` — `/trips`, `/expenses?tripId=`

## Team

| Area | Owner | Reviewer |
|---|---|---|
| everything (working alone — see TEAM.md) | Saniya | Saniya |

## Decisions
Fifteen one-line decisions with the rejected alternative: [docs/decisions.md](docs/decisions.md).

## Pre-release checklist

> TODO: compare the wording with the lecture's fourteen boxes.

- [ ] 1. applicationId is mine, reverse-domain — `kz.saniya.travel`
- [ ] 2. version bumped, build number went up — `1.1.0+3`
- [ ] 3. versionCode / versionName come from pubspec — `flutter.versionCode`
- [ ] 4. signed with my upload key — `docs/keytool.txt`
- [ ] 5. keystore and key.properties never committed — `git log --all --diff-filter=A`
- [ ] 6. INTERNET in the main manifest; only the permissions I use — `AndroidManifest.xml`
- [ ] 7. production hosts from env/prod.json — About shows `prod`
- [ ] 8. nothing logged in release, the token never — `kDebugMode` in ApiClient
- [ ] 9. own adaptive icon — `flutter_launcher_icons`
- [ ] 10. own splash, Android 12 included — `flutter_native_splash`
- [ ] 11. app name "Travel" — `android:label`, `CFBundleDisplayName`
- [ ] 12. obfuscated, symbols archived per version — `releases/1.1.0+3/`
- [ ] 13. installed from the file on a real phone over mobile data — `screenshot_about_release.png`
- [ ] 14. analyze 0, format clean, tests green, layer script empty — output below

## Quality checklist

```
$ flutter analyze
No issues found!

$ dart format .
Formatted 90 files (0 changed)

$ flutter test
00:08 +80: All tests passed!

$ bash tool/check_layers.sh
(nothing)
```
