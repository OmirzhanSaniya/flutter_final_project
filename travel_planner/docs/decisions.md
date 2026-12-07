# Decisions

One line each: the decision — the alternative that was rejected — the owner.

1. Only `ApiClient` knows `package:http`; repositories get decoded JSON or an `ApiException` — rejected: `http.get` inside screens. — Saniya
2. A sealed `ApiException` with an exhaustive `switch` in one `ApiErrorView` — rejected: `catch (e)` with a string per screen. — Saniya
3. Every repository is an `abstract interface class` with a Fake in `lib/` — rejected: fakes only in `test/` (then `USE_FAKES=true` could not run the app). — Saniya
4. `main.dart` is the only composition root — rejected: models that create their own repositories. — Saniya
5. Search as you type with a 400 ms debounce in the model, against the API's `/name/{q}` — rejected: filtering a list fetched whole. — Saniya
6. A 404 on a name search or on the expenses filter is an empty list — rejected: showing "Not found" as an error. — Saniya
7. The expenses join (trip + country + expenses) is computed in `TripBudgetModel` — rejected: combining the data inside `build()`. — Saniya
8. If the catalogue fails on the budget screen the expenses still show — rejected: one failure blanks the whole screen. — Saniya
9. A 401 calls `onUnauthorized` in `ApiClient`, which pops every screen and signs out — rejected: a "please sign in" message on every screen. — Saniya
10. The lists follow the server: a row is added / removed only after the server answered — rejected: optimistic updates that must be rolled back. — Saniya
11. Expenses are filtered by the server (`?tripId=`) and checked once more on the client — rejected: trusting MockAPI's loose filter. — Saniya
12. Bodies are decoded from bytes as UTF-8 — rejected: `response.body`, which turns ₸ into garbage without a charset. — Saniya
13. The token in secure storage, small settings in shared_preferences, lists in a file — rejected: everything in shared_preferences. — Saniya
14. Settings and the token are read in `main()` before `runApp` — rejected: reading them in `initState` (a flash of the wrong theme and of the login screen). — Saniya
15. Money is formatted by a 10-line function — rejected: adding the `intl` package for one format. — Saniya
16. The catalogue uses REST Countries v5 with its own key (`COUNTRIES_KEY`, sent instead of the login token, never committed) — rejected: staying on v3.1, which was switched off. — Saniya
