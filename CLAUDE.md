# KL The Guide (KLTG) — Flutter app

Tourist guide app for Kuala Lumpur by Bluedale. Android first; iOS planned (blocked on Apple Developer account + Mac).
Package / bundle ID: `my.com.kltheguide`. The app is meant to become a template for other "The Guide" city apps later, so keep city-specific values in config, not scattered in code.

## Commands
- Flutter is pinned to **3.41.6 via FVM**. Always use `fvm flutter ...` (newer Flutter needs AGP 9 and breaks the build).
- Analyze: `fvm flutter analyze` — there are ~30 known older issues; do not add new ones.
- Tests: `fvm flutter test`
- Run: `fvm flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=<web client id>`
- Release builds need the same `--dart-define` flags.

## Architecture (must follow)
- **MVVM with Provider + ChangeNotifier.** No Bloc/Cubit/Riverpod/GetX.
  - View → ViewModel (ChangeNotifier) → Repository → Service (ApiClient).
  - Widgets never call the API or http directly. ViewModels never call http directly.
  - `setState` only for purely local UI state (toggles, tab index, animations).
- Feature code: `lib/features/<feature>/` (page + view model).
- Data layer: `lib/data/services/`, `lib/data/repositories/`, `lib/data/models/`. Providers registered in `lib/data/data_providers.dart`.
- Shared: `lib/core/` (Result<T>, AsyncViewModel, theme, widgets, config).
- Use `Result<T>` for repository results and `ResponseCache.cacheFirst` for content that should show offline (with a sensible max age; hardcoded fallbacks live in `lib/data/content_fallbacks.dart`).
- UI uses the theme tokens in `lib/core/theme/` (colours, spacing, radius, Plus Jakarta Sans / JetBrains Mono). Support light and dark mode.
- Navigation: `ShellPage` + `ShellViewModel` (5 tabs: Home, Explore, Maps, E-Book, Passport), each tab with its own nested Navigator.
- Analytics: log through `AnalyticsService` only (Firebase Analytics, respects UMP consent).
- Old pages (e.g. `home_page_v2.dart`, `trip_planner_page.dart`, `settings_page.dart`) are kept until their replacements are verified. Don't delete them unless asked; list what becomes unused.
- City-specific values (city name in texts, API base URL, service IDs, Explore categories) go in lib/core/config/, never hardcoded in widgets — the app will later be reused for other cities.

## Data rules
- **Never show fake data** (ratings, points, counts, galleries) as if real. If the backend has no data for something in the design, hide it, show an empty/"coming soon" state, and tell me what data is missing.
- Don't break existing users' saved local data (trips, bookmarks, settings). Migrate formats if they must change.

## Designs
- Google Stitch exports live in `docs/design/<screen>/` (HTML and/or PNG). Follow them for layout and spacing, mapped to our theme tokens.

## Backend (PHP on cPanel, MySQL)
- Copies of server files are in `backend/` for reference: `backend/app-api.php`, `backend/functions.php`, `backend/auth/auth_lib.php`, `backend/auth/countries.php`. The live server is the source of truth — tell me if a change is needed on the server; I upload it myself.
- App endpoints are POST actions (form-encoded), e.g. `appSiteInfo=1`. **New app endpoints go in `pagefunctions/app-api.php`**, not in `admin/functions.php` (shared with the website admin).
- Auth (members table, shared with the website's KL Buddy Google sign-in): `appAuthRegister`, `appAuthLogin`, `appAuthGoogle`, `appAuthApple`, `appAuthMe`, `appAuthProfile`, `appAuthLogout`. Token sent as `Authorization: Bearer <token>` plus POST field `token` as fallback. Responses: `{ok, token?, member, profile_completed, show_profile}` or `{ok:false, error}`.
- Profile option lists (age groups, countries, Malaysian states, interests) must match `backend/auth/countries.php`.
- Use prepared statements for any SQL. Never hardcode secrets; read them from `.env` (the server loads `public_html/.env`).

## Security / repo hygiene
- Never commit secrets, keystores, `.env`, `key.properties`, or Firebase/OAuth client JSON downloads.
- Don't commit `ios/Flutter/ephemeral/*` or `.vscode/settings.json`.
- Don't amend commits that are already pushed.

## Working style
- Before large changes, say which files you will touch. Keep changes within the task's scope.
- After changes: run `fvm flutter analyze`, fix new errors, then summarise files changed and what I should test manually.
