# TEAM

**Working alone.** The project is done by one person: Saniya Omirzhan (GitHub: OmirzhanSaniya).
Every requirement still applies; the review rule (R2) is followed as: every change
goes through a pull request from a `feature/<name>` branch, read once more and merged
by me. (TODO: confirm with the instructor that this is accepted.)

## Owners

| Area | Owner | Reviewer |
|---|---|---|
| `lib/core/api/` (ApiClient, ApiException) | Saniya | Saniya |
| `lib/core/storage/`, `lib/core/widgets/`, `lib/core/env.dart` | Saniya | Saniya |
| `lib/features/countries/` (catalogue) | Saniya | Saniya |
| `lib/features/trips/` (collection, CRUD, form) | Saniya | Saniya |
| `lib/features/expenses/` (budget of a trip, expenses CRUD, the join) | Saniya | Saniya |
| `lib/features/auth/`, `settings/`, `profile/`, `about/`, `shell/` | Saniya | Saniya |
| `test/` | Saniya | Saniya |
| release (signing, icon, splash, env files) | Saniya | Saniya |

## Backend

- Catalogue: **REST Countries v5** — `https://api.restcountries.com/countries/v5` (API key, read-only).
- Collection: **MockAPI.io** — `https://6b1011a5c997849d0c515801.mockapi.io/api/v1`, resources `trips` and
  `expenses` (GET / POST / PUT / DELETE, real 404s; `expenses?tripId=` filters).

## Workflow

Branches `feature/<name>` → pull request → merge into `main`. Nothing is pushed to
`main` directly.

## Contributions

```
TODO: paste `git shortlog -sn` on the day of the defence
```

## Decisions

See [docs/decisions.md](docs/decisions.md).
