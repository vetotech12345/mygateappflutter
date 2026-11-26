# SafeGate — Society Management App (Phase 1 MVP)

One Flutter app for **residents** and **security guards**. After an OTP login the
backend-assigned role decides which dashboard opens. The Java Spring Boot backend
and the React admin panel are separate projects; this repo is the mobile app only.

"SafeGate" is the brand name, set in `lib/core/constants/app_constants.dart`.

## Status

| Area | State |
| --- | --- |
| Auth: splash, onboarding, login, mobile entry, OTP, loading, profile setup, role routing, logout | Working in mock mode. Real API wired, not yet tested against a server |
| Resident: dashboard, visitors (approve / reject / invite / history), deliveries, domestic help, complaints, notices, activity, profile | Working in mock mode |
| Guard: dashboard, duty toggle, visitor entry, approvals, invite-code check, visitor exit, delivery entry, staff check-in/out, history | Working in mock mode |
| REST integration (Dio client, JWT refresh, DTOs, repositories) | Built; endpoints are proposals — **awaiting the backend** |
| Push notifications (FCM) | Code in place; **blocked by Firebase config files** (see below). In mock mode, in-app banners and deep links work |
| Tests | 67 unit + widget tests passing (`flutter test`) |

## Quick start

Requirements: Flutter 3.44+ (Dart 3.12+), Android SDK; Xcode for iOS.

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080   # live backend (Android emulator → host)
flutter run --dart-define=USE_MOCK=true                         # mock data, no backend needed
```

### Demo accounts (mock mode only)

Every demo account uses OTP **123456**. They are shown on the login screen in mock mode.

| Mobile | Account |
| --- | --- |
| 98765 43210 | Resident — Aarav Mehta, Tower A, Flat 1204 |
| 98765 00001 | Guard — Ramesh Yadav, Main Gate (all permissions) |
| 98765 00002 | New resident — shows the profile-setup step |
| 98765 00003 | Guard without staff-attendance permission (starts off duty) |
| 98765 00009 | Inactive account — shows how blocked accounts are handled |

Mock data is in memory and resets on restart. Guard and resident share it, so a
request created as the guard appears for the resident after switching accounts.
**Profile → Demo tools** simulates the other side (a visitor at the gate, a
resident approving, a complaint update, a new notice) to try notifications on one device.

## Configuration

All settings are `--dart-define` values read in `lib/core/config/app_config.dart`.

| Define | Default | Meaning |
| --- | --- | --- |
| `APP_ENV` | `dev` (debug) / `prod` (release) | `dev`, `staging` or `prod`. Unknown values fall back to `prod` |
| `USE_MOCK` | `false` | Use the in-memory mock backend instead of the server. **Always off when `APP_ENV=prod`** |
| `API_BASE_URL` | `http://10.0.2.2:8080` | Spring Boot base URL (`10.0.2.2` = host machine from the Android emulator) |
| `ENABLE_PUSH` | `false` | Initialise Firebase Cloud Messaging |
| `PARKING_API` | `true` | Use the server's society profile, vehicle and parking APIs (implemented and live-tested). Set `false` to hide parking in real-API builds; mock builds always simulate it |

```bash
# Against a local Spring Boot server (default). Emulator: 10.0.2.2; Chrome/desktop: localhost; real phone: your PC's LAN IP
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080

# Offline with mock data
flutter run --dart-define=USE_MOCK=true

# Production build
flutter build apk --release --dart-define=APP_ENV=prod --dart-define=API_BASE_URL=https://api.example.com --dart-define=ENABLE_PUSH=true
```

Plain HTTP is allowed only in Android debug builds (`android/app/src/debug/AndroidManifest.xml`)
and for local networking on iOS. Release builds require HTTPS.

## Connecting the Spring Boot backend

See [docs/API_INTEGRATION.md](docs/API_INTEGRATION.md) for every proposed endpoint,
JSON shape, error format and enum value. Field mapping lives in one `*_dto.dart`
file per feature, so contract changes stay local.

Society context, vehicles and parking: [docs/SOCIETY_PARKING_FRONTEND_ANALYSIS.md](docs/SOCIETY_PARKING_FRONTEND_ANALYSIS.md),
[docs/PARKING_API_REQUIREMENTS.md](docs/PARKING_API_REQUIREMENTS.md) (contract, with what the backend already
has) and [docs/PARKING_IMPLEMENTATION_PLAN.md](docs/PARKING_IMPLEMENTATION_PLAN.md) (design and status).

## Push notifications (Firebase)

1. Create a Firebase project and register the Android app (`applicationId` in
   `android/app/build.gradle.kts`) and the iOS bundle id.
2. Put `google-services.json` in `android/app/` and `GoogleService-Info.plist` in
   `ios/Runner/` (add it to the Runner target in Xcode). The Gradle Google Services
   plugin is applied automatically once the JSON file exists. No credentials are in code.
3. iOS: enable the Push Notifications capability and upload an APNs key to Firebase.
4. Run with `--dart-define=ENABLE_PUSH=true`.

After sign-in the app asks for notification permission and registers the device with
`POST /api/v1/devices`. firebase_messaging 17 reports a Firebase Installation ID
through `onRegistered`; the backend should use it as the FCM send target.
Messages need a data payload: `type`, `referenceId`, `notificationId`
(details in the API doc). Foreground messages show an in-app banner and refresh
the screen; tapping a notification opens the matching detail screen.

## Project structure

```text
lib/
├── main.dart                 # calls bootstrap()
├── app/                      # bootstrap, MaterialApp, router (+ role guards), theme tokens
├── core/                     # config, constants, errors, network (Dio, auth interceptor),
│                             # storage, pagination, utils, shared widget library (core/widgets)
├── features/
│   ├── auth/  resident/  guard/  visitors/  deliveries/  domestic_help/
│   ├── complaints/  notices/  notifications/  profile/
│   │   ├── domain/           # entities + repository interfaces
│   │   ├── data/             # DTO mapping, remote data source, repository impl, mock repository
│   │   ├── application/      # Riverpod providers and controllers
│   │   └── presentation/     # screens and feature widgets
├── shared/                   # cross-feature models, widgets, services (push, reference data)
└── mock/                     # DEVELOPMENT ONLY in-memory backend, seed data, simulator
```

Key decisions:

- **Riverpod 3 without code generation**; GoRouter with `StatefulShellRoute` for each role's bottom navigation.
- **Role guards** are a pure function (`app/router/route_guard.dart`), unit tested. `/resident/*` and
  `/guard/*` routes are blocked for the other role. The backend remains the authority.
- **Session**: JWT pair in `flutter_secure_storage`; `AuthInterceptor` refreshes once on 401 for
  concurrent requests and signs the user out if the refresh token is rejected (not on network errors).
- **Fresh data**: every mutation and every push bumps `liveRefreshProvider`, which re-fetches visible
  lists and dashboards. Pending approval screens also poll every 5 seconds.
- **Mock mode** goes through the same repository interfaces as the real API and enforces the same
  rules (flat ownership, approval state machine, guard permissions, invite validity).
- **Design system**: tokens in `app/theme/` (`app_colors`, `app_typography`, `app_spacing`, `app_theme`);
  components in `core/widgets/` (`AppButton`, `AppTextField`, `AppCard`, `StatusChip`, `QuickActionTile`,
  `SectionHeader`, `EmptyState`, `LoadingView`, `ErrorView`, ...). Light and dark themes.

## Testing

```bash
flutter analyze
flutter test
```

- Unit: validators, config safety (no mock in prod), route guards, visitor rules
  (ownership, approve/reject, no entry when rejected, duplicate exit, invites), auth flow
  (OTP, restore, logout, expiry), token refresh interceptor, error mapping, notification routing.
- Widget: onboarding, OTP login to guard dashboard, role route blocking, profile setup,
  logout, approve/reject from the resident dashboard, guard entry → resident approval → mark entry,
  shared widgets in light and dark themes.
- Society & parking: vehicle-number rules, DTOs against the documented JSON, mock server rules, society switching,
  resident/guard flows and every parking screen at 100 % and 130 % text size.
- Live (skipped unless enabled): the app's data layer against a running backend on the dev profile:

  ```bash
  flutter test test/live --dart-define=LIVE_API_BASE_URL=http://localhost:8080
  ```

## Known gaps / next steps

- Endpoints are proposals; adjust DTOs once the Spring Boot API is final.
- Android `applicationId` / namespace is still `com.example.mygateapp`; set the real id before
  creating the Firebase project or publishing.
- iOS has not been built (developed on Windows).
- Mock notice attachments point to placeholder `example.com` URLs.
- The template's web, Windows, macOS and Linux folders are untouched and unused (Android and iOS only).
