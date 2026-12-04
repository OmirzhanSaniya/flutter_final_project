# Changelog

All notable changes. Format: [Keep a Changelog](https://keepachangelog.com).

## [1.1.0+3] — TODO date (final project)
### Added
- Expenses: a budget screen per trip (country + spent / left + totals per category)
  and an expense form; CRUD on MockAPI `/expenses?tripId=`.
- Search as you type with a 400 ms debounce on the countries list.
- A 401 from any request signs out, closes every screen and opens the login screen
  with "Your session has expired".
- Two-column layout of the budget screen from 600 px.
- PROPOSAL.md, docs/decisions.md, 36 new tests (80 in total).
### Changed
- The catalogue moved to REST Countries v5 (v3.1 was switched off): API key, `data.objects`, paging by 100.
- Tapping a trip opens its budget; editing the trip is the pencil on that screen.
- 404 now says "This is gone" with "Go back"; any other 4xx shows its status.

## [1.0.1+2] — TODO date
- TODO: what changed (e.g. a fix found while testing on the phone).

## [1.0.0+1] — TODO date
- First release: countries catalogue with search, offline cache and a grid on wide
  screens; trips with create / edit / delete on MockAPI; login with a secure token;
  settings, profile photo, About.
