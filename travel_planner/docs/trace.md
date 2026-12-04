# A planted crash, read in thirty seconds (R38)

Planted: in `FakeCountryRepository`, Kazakhstan's `'population': 20330104` became
`'population': '20330104'` (a String). Run with `--dart-define=USE_FAKES=true`.

```
type 'String' is not a subtype of type 'num' in type cast                     <- 1. the message
#0      new Country.fromJson (package:travel_planner/features/countries/country.dart:50:39)   <- 2. my first frame: line 50, column 39
#1      FakeCountryRepository._all (package:travel_planner/features/countries/fake_country_repository.dart:67:60)
#2      FakeCountryRepository.search (package:travel_planner/features/countries/fake_country_repository.dart:74:23)
<asynchronous suspension>                                                     <- an await was here
#3      CountriesModel.load (package:travel_planner/features/countries/countries_model.dart:41:22)   <- 3. the path down to the model
<asynchronous suspension>
```
(TODO: paste the trace from your own run; a line number may differ by one.)

**What went in:** field `population` of country `KAZ` was a String; the model reads `as num`.

**Why #0 is the right place to throw and the wrong place to fix:** `Country.fromJson`
is where the broken contract becomes visible, but a server's mistake must not crash
the app. The fix belongs one level down the path: `HttpCountryRepository` catches the
`TypeError` and throws `BadResponseException('countries /names.common: …: …')` (R15), and the
screen shows the generic error. The test that proves it:
`test/features/countries/http_country_repository_test.dart` → "a broken field ->
BadResponseException naming the resource".
