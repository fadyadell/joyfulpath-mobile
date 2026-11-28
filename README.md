# JoyfulPath Mobile (نوصل و نوصل)

Flutter client for the existing JoyfulPath NestJS backend. It adds no backend
or database; users, roles, data and permissions are shared with the website.

## Run
```
flutter pub get
flutter gen-l10n            # regenerates lib/core/localization/app_localizations*.dart
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3001/api   # Android emulator
flutter test
```
`API_BASE_URL` defaults to `http://10.0.2.2:3001/api`. Release builds need an
HTTPS URL (cleartext is allowed in the debug manifest only).

## Architecture
`lib/core` (api, auth, config, routing, theme, localization, utils),
`lib/features/<feature>`, `lib/shared`. Riverpod for state/DI, go_router with
an auth redirect guard, Dio behind a single `ApiClient`, tokens in
`flutter_secure_storage` only. UI is Arabic (Egyptian) RTL by default, English
secondary.

See `docs/API_CONTRACT.md` for the verified backend contract and the gaps.

## Status
Phase 3 done: shared button and loading/empty/error states, bottom navigation per
role, profile editing, change password (forced for temporary passwords). Other
sections show a "coming soon" placeholder.

Phase 2 done: colors, radii, shadows and fonts (Cairo, Inter) taken from the web
app (`lib/core/theme`). Light mode only, as on the web.

Phase 1 done: project, architecture, API client, secure session storage,
login/logout, persistent login, 401 handling, account switching (store +
controller), route guard, ar/en localization scaffold.
Next: Phase 4 (role dashboards). Not done yet: the web's "complete profile" step
for new students.
