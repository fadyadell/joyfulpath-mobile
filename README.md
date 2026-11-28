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
All planned phases are written. Verified by `flutter analyze` and the tests, which
use a fake server. **Not yet verified:** an Android or iOS build, a real device,
and the real backend.

| Area | What is in the app |
| --- | --- |
| Account | Login, saved accounts, profile, change password, complete profile |
| Dashboards | Per role, announcements, notifications, reading plan |
| Learning | Students, classes, attendance, lessons, tasks, quizzes |
| Engagement | Blessing Store, leaderboard, badges, memory match |
| Community and admin | Events, prayer requests, users, families, reports |

Only on the web for now: Excel import and CSV export, uploading or opening files,
camera QR scanning (students type the code), the other games, memory verses.

## Release
1. Serve the API over HTTPS. Release builds block plain HTTP.
2. Create a keystore ([Flutter guide](https://docs.flutter.dev/deployment/android))
   and `android/key.properties` (never commit either):
   ```
   storeFile=upload-keystore.jks
   storePassword=...
   keyAlias=upload
   keyPassword=...
   ```
   `storeFile` is relative to `android/`.
3. Set your own `applicationId` in `android/app/build.gradle.kts` before the first
   upload; it cannot change afterwards.
4. Replace the default launcher icons (Android `mipmap-*`, iOS `AppIcon`).
5. `flutter build appbundle --dart-define=API_BASE_URL=https://your-host/api`
   (iOS needs a Mac: `flutter build ipa` with the same define).
