# PROPOSAL — Travel planner

**The user and the sentence.** A student who travels on a small budget picks a
country, plans the trip and sees, while travelling, how much of the budget is left.

**Features** (each a folder under `lib/features/`, one owner — working alone, see TEAM.md)

| Feature | What it does | Owner |
|---|---|---|
| `countries` | the catalogue: search as you type, region filter, detail, offline cache | Saniya |
| `trips` | the collection: create / edit / delete trips (dates, budget, status, rating) | Saniya |
| `expenses` | the budget of one trip: expenses CRUD, spent / left, totals per category | Saniya |
| `auth`, `settings`, `profile`, `about`, `shell` | sign-in gate, theme, photo, build info, tabs | Saniya |

**Screens** (10)

| Screen | Shows | States |
|---|---|---|
| Login | email + password, "session expired" after a 401 | form, busy, error |
| Countries | search as you type, list / grid at 600 px, stale banner | loading, error, empty, data, stale |
| Country detail | flag, capital, currencies, languages, map link, "Add to my trips" | data, refreshed |
| My trips | trips sorted by country, swipe to delete | loading, error, empty, data |
| Trip form | dates, budget, status, rating, notes | new, edit, saving |
| Trip budget | country + budget bar + per-category totals + expenses; two columns at 600 px | loading, error, empty, data |
| Expense form | title, amount, category, date inside the trip, note | new, edit, saving |
| Settings | dark mode, default region, About, sign out | — |
| Profile | photo with the permission flow | granted, denied, permanently denied |
| About | version, build mode, environment, hosts | — |

**Data**
- Catalogue: REST Countries v5 — `https://api.restcountries.com/countries/v5` (API key, read-only, `/names.common?q=` search).
- Collection: MockAPI.io — `https://6b1011a5c997849d0c515801.mockapi.io/api/v1`, resources `trips` and `expenses`.
- `Trip(id, countryCode, countryName, startDate, endDate, budget, rating, status, notes?)`
- `Expense(id, tripId, title, amount, category, date, note?)`
- `Country(code, name{common, official}, region, subregion?, capital?, population, flag{png, alt?}, currencies[], languages[], mapsUrl?)` — nested and nullable fields.

**Storage and device**
- token → secure storage; dark mode, default region, avatar path → shared_preferences;
  countries list → a JSON file in Documents; profile photo → a file in Documents.
- Device feature: the camera / gallery for the profile photo (permission_handler, image_picker).

**Split** — working alone: I own and demo every feature (TEAM.md).

**Risks**
1. MockAPI's free plan or the network in the exam room fails → the demo runs with
   `--dart-define=USE_FAKES=true`; every screen has a deterministic fake.
2. REST Countries changes or limits `/all` → we always ask for `?fields=` (at most 10)
   and keep the last good list in the file cache with a stale banner.
