# Society & parking: frontend analysis

Analysis done on 2026-11-12, before any society or parking code was written. It covers the Flutter
app (`C:\Users\hp\Desktop\mygateapp`), the Spring Boot backend (`C:\mygateappbackend\mygateapp-backend`, read
only) and the React admin (`C:\Users\hp\Desktop\mygateweb`, package `mygateapp-admin`, read only).

> The master prompt names `C:\Users\hp\Desktop\mygateapp-backend` and `C:\Users\hp\Desktop\mygateapp-admin`.
> Neither folder exists. The backend lives in `C:\mygateappbackend\mygateapp-backend` and the admin in
> `C:\Users\hp\Desktop\mygateweb`.

## 1. Existing Flutter architecture

| Area | What exists | Files |
| --- | --- | --- |
| SDK / packages | Dart `^3.12.1`, Flutter 3.44.1, `flutter_riverpod 3.4`, `go_router 17.5`, `dio 5.11`, `flutter_secure_storage`, `shared_preferences`, `intl`, `firebase_messaging`, `mocktail` (tests) | `pubspec.yaml` |
| Entry point | `main()` → `bootstrap()` loads `AppConfig.fromEnvironment()`, SharedPreferences and Firebase, then runs `SocietyApp` in a `ProviderScope` | `lib/main.dart`, `lib/app/bootstrap.dart`, `lib/app/app.dart` |
| State management | Riverpod 3 only: `Provider`, `FutureProvider.autoDispose(.family)`, `Notifier`, `AsyncNotifier` (`PagedNotifier<T>` for infinite lists). No other state library | `lib/core/pagination/paged_notifier.dart` |
| Data refresh | `liveRefreshProvider` counter: every server-backed provider watches it and every mutation bumps it. `sessionKeyProvider` drops user data on logout/account switch | `lib/shared/services/live_refresh.dart`, `lib/features/auth/application/auth_providers.dart` |
| Duplicate submissions | `BusyIds` notifier: an id can only be "in flight" once; buttons read it for loading state | `lib/shared/services/busy_ids.dart` |
| Feature layout | `features/<name>/{application,data,domain,presentation}`: domain models and repository interface; data DTOs, `*RemoteDataSource`, `*RepositoryImpl` and `Mock*Repository`; application providers and action classes; presentation screens/widgets | `lib/features/*` |
| Mock / real switch | `selectRepository(ref, mock:, real:)` picks the implementation from `AppConfig.useMockData` (dart-define `USE_MOCK`, default true, forced off in prod). Mock repositories run on an in-memory `MockBackend` that enforces the same rules the server should | `lib/mock/*`, `lib/core/config/app_config.dart` |
| Networking | `ApiClient` (Dio wrapper) converts every failure into a sealed `AppException` (`Network`, `Timeout`, `Unauthorized`, `Forbidden`, `NotFound`, `Conflict`, `Validation` with field errors, `Server`, `Unknown`). Spring error bodies `{code, message, errors[]}` are mapped | `lib/core/network/*`, `lib/core/errors/app_exception.dart` |
| Auth & tokens | Mobile OTP → JWT pair stored only in `flutter_secure_storage`. `AuthInterceptor` adds the bearer token, refreshes once on 401 (single-flight), and emits `SessionEvent.expired` when the refresh token is rejected | `lib/core/network/auth_interceptor.dart`, `lib/core/storage/token_storage.dart` |
| Session & role | `AuthController` owns `AuthState` (`Unknown` / `Unauthenticated` / `Authenticated(user)`). The role always comes from `GET /users/me`; `ensureAllowed` rejects inactive users, unknown roles, residents without a flat and guards without a gate. Offline start reuses a cached profile | `lib/features/auth/application/auth_controller.dart` |
| Routing | One `GoRouter`; `resolveRedirect` is a pure function (unit tested) that sends users to `/resident/home` or `/guard/home` and blocks `/resident/**` for guards and `/guard/**` for residents. Each role has a `StatefulShellRoute` with 4 tabs; detail/forms are pushed full-screen routes | `lib/app/router/*` |
| Resident module | Shell: Home, Visitors, Activity, Profile. Home = gradient header (society, tower, flat) + "waiting for you" + stats + 8 quick actions + activity + notices | `lib/features/resident/*` |
| Guard module | Shell: Home, New Entry, History, Profile. Home = duty switch + 6 stats + large action grid (`GuardActionGrid`). New Entry hub reuses the grid. Guards must be on duty (`GUARD_OFF_DUTY`) and hold a per-feature `GuardPermission` | `lib/features/guard/*` |
| Design system | Material 3, light/dark themes, `AppSpacing/AppRadius/AppSizes` tokens, `AppSemanticColors` + `StatusTone` (success, warning, danger, info, neutral, primary, highlight). Shared widgets: `AppCard`, `AppButton` (loading/disabled), `StatusChip`, `ToneIcon`, `StatTile/StatGrid`, `QuickActionTile(.large)`, `InfoRow/InfoGroup`, `InlineBanner`, `EmptyState`, `ErrorView` (per exception type, incl. "Access denied"), `SkeletonList`, `PagedListView`, `AppSearchField` (debounced), `ChoiceChipBar`, `SelectField` (searchable sheet), `PickerTile`, `FormScaffoldBody`, `BottomActionBar`, `showConfirmDialog`, `DemoModeBadge` | `lib/app/theme/*`, `lib/core/widgets/*`, `lib/shared/widgets/*` |
| Notifications | In-app list + unread badge, FCM push (when enabled), mock push stream. `NotificationType` enum with an exhaustive `routeForNotification` | `lib/features/notifications/*` |
| Tests | 11 files: unit (config, auth flow, interceptor, routing, validators, visitor rules, notification routing) and widget (auth/routing, shared widgets, visitor flows) using a mock-mode `ProviderContainer` harness with zero latency | `test/**` |

## 2. Existing society / flat / vehicle concepts

| Concept | Current state | Gap for this work |
| --- | --- | --- |
| `SocietyRef {id, name, city}` | Embedded in the resident/guard profile from `/users/me` | No address, PIN, contact phone/email, status. No model for a full society profile |
| `FlatRef {id, tower, number}` | `label` = `tower-number`. Backend also sends `wing` and `label` (e.g. `A-East-1204`); Flutter ignores both | Wing is lost; floor, tower name, flat type and area are not loaded anywhere |
| Towers | Only the tower code inside `FlatRef` | No tower model |
| Society memberships | Backend `/users/me` returns `activeSocietyId`, `roles[]` and `memberships[] {societyId, societyName, role, status}`. `AppUserDto` ignores them | Multi-society users cannot see or switch society |
| Society context | Backend resolves the society from the JWT, or from an optional `X-Society-Id` header validated against the caller's memberships (`AccessService.currentSocietyId`). Flutter never sends the header | No society selector; multi-society users always get the backend default (role precedence RESIDENT → GUARD → SOCIETY_ADMIN) |
| Guard assignment | `GuardProfile {society, gate, isOnDuty, shiftLabel, permissions}` | Fine; shown on the profile `SocietyInfoCard` |
| Guard permissions | `VISITOR_ENTRY`, `DELIVERY_ENTRY`, `STAFF_ATTENDANCE` (same values in the backend `GuardPermission` enum) | No vehicle/parking permission |
| Vehicles | Only a free-text `vehicleNumber` on visitors (validated `^[A-Z0-9 -]{4,13}$`, same as the backend) | No vehicle registry, ownership, slots, sessions or charges |
| Parking | Nothing in Flutter. Backend has a complaint category `PARKING` and a gate type `VEHICLE` only | Entire module missing |

## 3. Backend (Spring Boot) findings — read only

Controllers: auth, users, societies, flats/towers, guards, residents, visitors, deliveries, domestic staff,
complaints, notices, notifications, dashboards, files, audit, lookups, platform. A search for `vehicle|parking`
across `src/main`, migrations `V1`–`V8` and docs finds only the visitor `vehicle_number` column, the `PARKING`
complaint category and the `VEHICLE` gate type.

Usable today for this work:

| Endpoint | Who | Use in the app |
| --- | --- | --- |
| `GET /api/v1/users/me` | any signed-in user | society name/city, flats (with wing), primary flat, gate, `activeSocietyId`, `memberships[]` |
| Header `X-Society-Id: <uuid>` | any signed-in user | selects the active society on every request; 403 `SOCIETY_ACCESS_DENIED` for foreign societies |
| `GET /api/v1/flats/{id}` | admins, or a resident of that flat | tower name, wing, floor, flat type, area, status (`FlatService.getFlat` → `isResidentOf`) |
| `GET /api/v1/society/flats` | any member | already used by the flat picker |
| `Idempotency-Key` header on `POST` | any | `IdempotencyFilter` replays the first response for a repeated key, which protects gate entry/exit and payments from double submission |

Not usable by residents or guards: `GET /api/v1/societies/{id}` and `/societies/{id}/settings` are restricted to
`SUPER_ADMIN`/`SOCIETY_ADMIN`, so residents cannot read the society address or contact details. Society creation
is `SUPER_ADMIN` only — correct, and the app must not offer it.

**No vehicle, parking, rate, quote, session or payment endpoint exists.** All of them are listed in
`docs/PARKING_API_REQUIREMENTS.md`.

React admin (`mygateweb`): has gate types and the `PARKING` complaint category only. Society admins therefore cannot
yet configure parking areas, slots, rates, or approve vehicles/requests anywhere in the stack.

## 4. What must be extended (existing files, additive changes only)

| File | Change | Why |
| --- | --- | --- |
| `features/auth/domain/app_user.dart`, `data/app_user_dto.dart` | Optional `memberships` + `activeSocietyId` on `AppUser`; `GuardPermission.vehicleEntry` (`VEHICLE_ENTRY`) | Society selection; guard parking permission |
| `shared/models/society_refs.dart` | Optional `wing` on `FlatRef`, label honours it (`A-East-1204`) | Show wing; matches the backend label |
| `core/config/app_config.dart` | `parkingApiEnabled` from `--dart-define=PARKING_API=true` | Real parking calls only once the server implements them |
| `core/network/api_client.dart` | Optional `headers` on `postJson`; society-context interceptor | `Idempotency-Key`, `X-Society-Id` |
| `core/storage/app_preferences.dart` | Persist the selected society id; cleared on logout | Society selection survives restarts |
| `core/errors/app_exception.dart` | `FeatureUnavailableException` | Clear "not enabled on this server" state instead of a misleading 404 |
| `app/router/*` | New resident/guard routes under the existing prefixes | Role guards keep working by path |
| `resident_home_screen.dart`, `guard_action_grid.dart`, profile screens | New entry points (Parking, My society, Vehicles) | Navigation |
| `notifications` | `NotificationType.parkingUpdate` (+ icon, label, route) | Parking notifications |
| `mock/*` | Second demo society, membership switching, parking seed | Interactive simulation |

## 5. What is missing and will be built new

- `features/society`: society profile, memberships, flat details, active-society switching.
- `features/vehicles`: vehicle registry (list, add, edit, details, registration approval request).
- `features/parking`: areas, slots, allocations, permits, requests, visitor parking, rates, server quotes, sessions,
  payments and receipts, resident hub, guard dashboard, verification, entry, exit, search, availability,
  society/common vehicles.
- Mock repositories for all of the above, clearly labelled as simulations.

## 6. Risks and decisions

1. **No parking backend.** Real-mode repositories are written against the proposed contract but are only wired in
   when `PARKING_API=true`. Otherwise production builds show "Parking isn't enabled on your society's server yet"
   and hide the entry points, so users never see fake data or 404s.
2. **Billing authority.** Rates, quotes, final charges and payment status are always read from the backend. The app
   never computes a charge; the mock backend computes them server-side style and the UI labels them "calculated by
   the server" / "Demo data".
3. **No online payments.** There is no payment provider in the backend or app. The app shows payment status and
   receipts, and lets a guard record a cash/UPI-at-gate payment only through a backend call. No card data is ever
   collected.
4. **Gate authority.** A vehicle number existing is never enough: the guard must run a server verification, and
   entry/exit are recorded only with the returned verification id. Server timestamps are displayed.
5. **Society isolation.** Every parking request is scoped by the JWT plus `X-Society-Id`; mock repositories reject
   cross-society ids. Residents only see vehicles of their own flats.
6. **Guard permission.** Parking needs a new backend `GuardPermission.VEHICLE_ENTRY`. Until the backend sends it, real
   guards see a permission-denied screen (correct fail-closed behaviour).
7. **Visitor duplication.** Visitor parking links to existing visitor records (`visitorId`) instead of creating new
   visitor identities; the guard visitor-vehicle flow reuses the existing approval flow.
