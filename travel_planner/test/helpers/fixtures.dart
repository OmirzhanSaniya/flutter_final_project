// One country as REST Countries v5 returns it inside data.objects,
// with response_fields (the shape was taken from a live v5 answer).
const kazakhstanJson = r'''
{
  "names": {"common": "Kazakhstan", "official": "Republic of Kazakhstan"},
  "codes": {"alpha_3": "KAZ"},
  "capitals": [
    {"name": "Almaty", "attributes": {"primary": false}},
    {"name": "Astana", "attributes": {"primary": true}, "coordinates": {"lat": 51.16, "lng": 71.45}}
  ],
  "region": "Asia",
  "subregion": "Central Asia",
  "population": 18754440,
  "flag": {"url_png": "https://flags.restcountries.com/v5/w640/kz.png", "description": "The flag of Kazakhstan has a turquoise field."},
  "currencies": [{"code": "KZT", "name": "Kazakhstani tenge", "symbol": "₸"}],
  "languages": [{"iso639_3": "kaz", "name": "Kazakh", "native_name": "Қазақ тілі"}, {"iso639_3": "rus", "name": "Russian", "native_name": "Русский"}],
  "links": {"google_maps": "https://goo.gl/maps/8VohJGu7ShuzZYyeA"}
}
''';

/// The v5 envelope: {"data": {"objects": [...], "meta": {...}}}.
String v5Page(List<String> objects, {bool more = false}) =>
    '{"data": {"objects": [${objects.join(',')}], '
    '"meta": {"total": ${objects.length}, "more": $more}}}';

// A trip as MockAPI returns it.
const tripJson = r'''
{
  "id": "7",
  "countryCode": "KAZ",
  "countryName": "Kazakhstan",
  "startDate": "2027-06-01",
  "endDate": "2027-06-08",
  "budget": 900,
  "rating": 5,
  "status": "booked",
  "notes": "Charyn canyon"
}
''';

// An expense as MockAPI returns it (tripId stored as a string).
const expenseJson = r'''
{
  "id": "11",
  "tripId": "7",
  "title": "Train to Almaty",
  "amount": 35.5,
  "category": "transport",
  "date": "2027-06-01",
  "note": null
}
''';
