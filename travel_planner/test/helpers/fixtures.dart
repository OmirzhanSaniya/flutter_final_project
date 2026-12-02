// A real-shaped answer of
// GET https://restcountries.com/v3.1/name/kazakhstan?fields=name,cca3,capital,region,subregion,population,flags,currencies,languages,maps
const kazakhstanJson = r'''
{
  "name": {
    "common": "Kazakhstan",
    "official": "Republic of Kazakhstan",
    "nativeName": {"kaz": {"official": "Қазақстан Республикасы", "common": "Қазақстан"}}
  },
  "cca3": "KAZ",
  "currencies": {"KZT": {"name": "Kazakhstani tenge", "symbol": "₸"}},
  "capital": ["Astana"],
  "region": "Asia",
  "subregion": "Central Asia",
  "languages": {"kaz": "Kazakh", "rus": "Russian"},
  "maps": {"googleMaps": "https://goo.gl/maps/8VohJGu7ShuzZYyeA", "openStreetMaps": "https://www.openstreetmap.org/relation/214665"},
  "population": 18754440,
  "flags": {"png": "https://flagcdn.com/w320/kz.png", "svg": "https://flagcdn.com/kz.svg", "alt": "The flag of Kazakhstan has a turquoise field."}
}
''';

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
