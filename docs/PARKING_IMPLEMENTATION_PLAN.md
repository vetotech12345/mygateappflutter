# Society & parking: implementation plan

Companion to `SOCIETY_PARKING_FRONTEND_ANALYSIS.md` (what exists) and `PARKING_API_REQUIREMENTS.md` (the
contract). The work extends the existing app in place: same Riverpod/go_router architecture, same
`application / data / domain / presentation` feature layout, same mock/real repository switch, same widgets
and theme.

## 1. Guiding rules

- Additive changes only to existing files; no feature is removed or restructured.
- The backend is the authority for roles, society scope, gate decisions, availability, prices and payments. The app
  shows server results and never computes a charge.
- Three backend modes, chosen once per build:

| Build | `USE_MOCK` | `PARKING_API` | Society & parking data |
| --- | --- | --- | --- |
| Development (default) | `true` | ignored | In-memory simulation, labelled "Demo data" |
| Real API today | `false` | `false` (default) | Society context from `/users/me` + `/flats/{id}`; parking entry points hidden, deep links show "not enabled" |
| Real API once the backend ships parking | `false` | `true` | Real calls per `PARKING_API_REQUIREMENTS.md` |

## 2. Changes to existing files

| File | Change |
| --- | --- |
| `core/config/app_config.dart` | `parkingApiEnabled` (`--dart-define=PARKING_API=true`) |
| `core/errors/app_exception.dart` | `FeatureUnavailableException` |
| `core/network/api_client.dart` | optional `headers` on `postJson`; `X-Society-Id` interceptor reading the selected society |
| `core/network/api_endpoints.dart` | society, vehicle and parking paths |
| `core/storage/app_preferences.dart` | selected society id (cleared with user data) |
| `core/constants/app_constants.dart` | parking limits and the preference key |
| `core/widgets/error_view.dart` | icon/title for `FeatureUnavailableException` |
| `shared/models/society_refs.dart` | `FlatRef.wing`; `SocietyMembership` |
| `features/auth/domain/app_user.dart`, `data/app_user_dto.dart` | `memberships`, `activeSocietyId`, `GuardPermission.vehicleEntry` |
| `features/auth/application/auth_providers.dart` | session key includes the active society, so caches reset on a switch |
| `features/notifications/**` | `NotificationType.parkingUpdate` (icon, tone, label, route, settings) |
| `features/profile/**` | "Society & parking" entry, permission label, parking demo tools |
| `features/resident/presentation/screens/resident_home_screen.dart` | tappable society header, parking card + quick action |
| `features/guard/presentation/**` | vehicle entry / parking tiles, parking card on home |
| `app/router/app_routes.dart`, `app_router.dart` | new routes (below) |
| `mock/mock_backend.dart` | multi-society profiles, parking state, public `schedule` |

## 3. New code

```
lib/features/society/
  domain/society.dart                 SocietyProfile, TowerSummary, FlatDetails, SocietyRepository
  data/society_dto.dart, society_remote_data_source.dart, society_repository_impl.dart, mock_society_repository.dart
  application/society_providers.dart  selected society, overview, flat details, SocietyContextController
  presentation/screens/society_overview_screen.dart
  presentation/widgets/society_switcher.dart, parking_rules_card.dart
lib/features/vehicles/
  domain/vehicle_type.dart, vehicle_number.dart (IN + BH + generic formats), vehicle.dart (+ repository)
  data/vehicle_dto.dart, vehicle_remote_data_source.dart, vehicle_repository_impl.dart, mock_vehicle_repository.dart
  application/vehicle_providers.dart
  presentation/screens/my_vehicles_screen.dart, vehicle_form_screen.dart, vehicle_detail_screen.dart
  presentation/widgets/vehicle_card.dart
lib/features/parking/
  domain/parking_common.dart (Money, refs, usage), parking_models.dart, guard_parking.dart, parking_repository.dart
  data/parking_dto.dart, parking_remote_data_source.dart, parking_repository_impl.dart,
       unavailable_repositories.dart, mock_parking_repository.dart
  application/parking_providers.dart (queries + ParkingActions with busy-id duplicate protection)
  presentation/shared/parking_ui.dart (labels, icons, tones), parking_widgets.dart (badges, money, quote card,
       availability card, session card, permission/unavailable views)
  presentation/resident/ hub, slots, permits, requests, new request, visitor parking (list + form), paid parking,
       history, receipt, session detail
  presentation/guard/ dashboard, entry (verify → confirm), exit, sessions, session detail (charge → payment → exit),
       search (incl. society/staff vehicles), availability (+ slot map)
lib/mock/mock_society_seed.dart, mock_parking_state.dart, mock_parking_seed.dart, mock_parking_simulator.dart
```

## 4. Routes

Resident (`/resident/**`, guarded by the existing role redirect):

| Path | Screen |
| --- | --- |
| `/resident/society` | Society overview: society, towers, flats (tower/wing/floor), memberships + switcher, parking rules, areas, quick actions |
| `/resident/parking` | Parking hub: summary, alerts, shortcuts |
| `/resident/parking/vehicles`, `/new`, `/:id`, `/:id/edit` | My vehicles, add, details (registration status, approval request, history), edit |
| `/resident/parking/slots` | My parking slots (allocations) |
| `/resident/parking/permits` | Digital parking permits |
| `/resident/parking/requests`, `/new` | Requests by status; new additional slot / temporary / paid monthly request |
| `/resident/parking/visitor`, `/new` | Visitor parking requests; request form (registered or new visitor, availability check) |
| `/resident/parking/paid` | Rates, server fee estimate, payment history, expiry/overstay alerts |
| `/resident/parking/payments/:id` | Digital receipt |
| `/resident/parking/history` | Entry/exit history with date range, vehicle filter and paging |
| `/resident/parking/sessions/:id` | Session details |

Guard (`/guard/**`):

| Path | Screen |
| --- | --- |
| `/guard/society` | Assigned society and gate, parking rules |
| `/guard/parking` | Vehicle dashboard: inside, entries, exits, waiting visitor vehicles, availability, pending requests, paid sessions |
| `/guard/parking/entry` | Verify number → authorisation result → confirm entry (resident, visitor, paid, society/staff) |
| `/guard/parking/exit` | Active sessions with search → session |
| `/guard/parking/sessions`, `/:id` | Sessions by state; details with charge, payment and exit |
| `/guard/parking/search` | Search by vehicle, flat, slot or permit; category filter (society & staff vehicles) |
| `/guard/parking/availability` | Area availability and slot map |

## 5. Mock simulation

- Societies: Greenwood Residency (Pune, default), Lakeview Towers (Bengaluru, second active membership of the demo
  resident) and Palm Meadows (Hyderabad, pending membership; cannot be selected).
- Greenwood: 6 areas (resident basement, two-wheeler, visitor, paid, society/service, emergency) with slots;
  resident vehicles in every registration state; allocations, permits (one expiring soon); visitor parking requests;
  active, overstaying, paid and completed sessions; payments with receipts; society, staff, service and emergency
  vehicles with permits; hourly/daily/monthly rates. Lakeview has its own smaller dataset.
- Every mock write enforces the server rules (flat ownership, society scope, duty and `VEHICLE_ENTRY`, verification
  freshness, duplicate sessions, payment before exit). With `mockAutoResponseDelay` set, the "society office"
  approves vehicles and requests after a delay and sends `PARKING_UPDATE` notifications. Demo tools in the profile
  trigger the same events on demand.

## 6. Tests

| Area | Test |
| --- | --- |
| Society selection | mock switch to Lakeview changes society/flats; pending membership rejected; controller reverts on failure; overview widget |
| Role-based navigation | `resolveRedirect` blocks `/guard/parking` for residents and `/resident/parking` for guards |
| Vehicle form validation | `VehicleNumber` (IN, BH, generic), form errors in the widget |
| Vehicle registration | create, duplicate number, other flat forbidden, submit for approval, edit resets approval |
| Parking requests | create, duplicate pending, cancel, approved-vehicle rule |
| Visitor parking | auto-approval with slot, capacity exhausted → `PARKING_UNAVAILABLE`, foreign visitor id rejected |
| Availability states | availability card renders available / none / paid alternative |
| Fee estimate | quote card renders server lines, tax and total |
| Duplicate entry | double tap on confirm creates one session; second verification says already inside |
| Exit | confirmation dialog; unpaid charges block exit until payment is recorded |
| API failures | DTO parsing of the documented JSON; error states; unavailable repository |
| Permission denied | guard without `VEHICLE_ENTRY`, off-duty guard, resident reading another flat's vehicle |

## 7. Order of work

A. Inspect (done) → B. docs (this file) → C. core changes, models, DTOs, repositories → D. society context →
E. resident vehicles and parking → F. guard entry/exit → G. visitor and paid parking → H. real-API wiring and flags →
I. tests, `flutter analyze`, `flutter test`, docs status update.

## 8. Status (2026-11-12)

All steps A–I are done. `flutter analyze`: no issues. `flutter test`: 134 tests pass (85 existing, 49 new).
`flutter build web --release` succeeds.

| Completion criterion | Status |
| --- | --- |
| 1. Existing functionality intact | All 85 existing tests pass unchanged; existing files only received additive changes (section 2) |
| 2. Society context | Real: memberships + `activeSocietyId` from `/users/me`, `X-Society-Id`, `/flats/{id}`; switcher with revert on failure; caches reset per society. Society address/contacts need `GET /societies/my` (missing) |
| 3. Resident vehicles | List, search, add (IN / BH / generic validation), edit (re-approval warning), details, approval request, deactivate |
| 4. Resident parking | Hub with alerts, slots, permits, requests (additional / temporary / paid monthly), history with vehicle + date filters and paging |
| 5. Visitor parking | Expected visitor (linked by id) or new visitor, availability check, auto-approval or office approval, `PARKING_UNAVAILABLE` handling, bookings list with cancel |
| 6. Paid parking | Rates, server estimates (`QuoteCard`), dues and overstay/expiry alerts, payment history, receipts. No online checkout (no provider) |
| 7. Society / common parking | Areas by usage (society, staff, service, emergency, common, reserved); permits decide access; reserved-area warnings at the gate |
| 8. Guard entry / exit | Dashboard, verify → confirm entry (resident, visitor, permit, paid), exit with server charge → recorded gate payment → exit, search, availability slot map, idempotency keys, duplicate-tap protection |
| 9. Role-based navigation | Routes under `/resident/**` and `/guard/**` keep the existing role guard; entry points on both dashboards and profiles |
| 10. Real API status documented | `PARKING_API_REQUIREMENTS.md` (endpoint table with Exists / Missing) |
| 11. Mock vs real | `ParkingBackendMode` (mock / live / unavailable); "Simulated parking data" banner on every parking screen in mock builds |
| 12. Analysis and tests | Clean / passing (see above) |

New tests: `test/unit/vehicle_number_test.dart`, `parking_dto_test.dart` (documented JSON, real repository with a
mocked data source, implementation selection), `parking_rules_test.dart` (server rules in the mock: ownership,
duplicates, limits, approvals, capacity, quotes, guard permission and duty, verification, idempotency, visitor
check-in/out, payment before exit, society scoping), `society_context_test.dart`, `parking_navigation_test.dart`,
`test/widget/parking_flows_test.dart` (end-to-end resident and guard flows, error and unavailable states, rendering of
server results) and `parking_screens_smoke_test.dart` (every new screen at 100 % and 130 % text size).

### Try it (mock build)

`flutter run` (mock mode is the default in debug), OTP `123456`:

- Resident `9876543210`: dashboard "Parking & vehicles" card. Tap the society name in the header, then "Switch" next
  to Lakeview Towers (Palm Meadows shows as pending). Profile → Demo tools → "Society office reviews parking"
  approves pending vehicles and requests.
- Guard `9876500001`: "Vehicle Entry" tile. Try `MH12JK3456` (resident, allowed), `MH12RT5566` (booked visitor),
  `MH12KD4521` (visitor awaiting approval), `MH12XX1111` (expired staff permit), `KA01ZZ7777` (unknown → paid
  parking). Vehicle exit → `MH12DN3030` is overstaying and must pay first.
- Guard `9876500003` (no vehicle permission): permission-denied screens.

### Real backend (2026-11-13)

The backend now implements the whole contract (uncommitted in the backend repo). Verified end to end with
`test/live/parking_live_api_test.dart`, which drives the app's own `ApiClient`, `AuthInterceptor`, repositories and
DTOs against a running server (17 checks pass):

- resident: profile with memberships, society profile, flat details, parking config, vehicle registration (duplicate
  refused, office approval), additional slot → allocation, temporary permit (duplicate refused, cancel), paid
  monthly permit request, availability, rates, server fee estimate (exact amounts), visitor parking auto-approved
  with a slot, `PARKING_UNAVAILABLE` once the visitor bay is full, summary, `PARKING_UPDATE` notifications,
  notification preferences round trip, payment history; changing an approved number sends it back for approval;
- guard: `VEHICLE_ENTRY` in the profile, dashboard, search by vehicle / flat / slot, slot map, resident entry (same
  `Idempotency-Key` replays, used verification refused), already-inside check, exit and double exit, booked visitor
  entry/exit, unknown vehicle → paid entry → `PAYMENT_PENDING` → server quote → cash payment with receipt (retry not
  charged twice) → exit, re-numbered vehicle denied at the gate, off-duty guard refused, guard without the toggle
  refused.

The run found one backend bug (guard search by slot/permit ignored hyphenated numbers), fixed in the backend.

Run it (backend on the dev profile, demo accounts, OTP 123456):

```bash
flutter test test/live --dart-define=LIVE_API_BASE_URL=http://localhost:8080
```

It creates parking settings, areas `LV-RES`/`LV-VIS`/`LV-PAID`, two rates and test data, and grants the demo guard
`VEHICLE_ENTRY`. Normal `flutter test` runs skip it.

App against the real backend: `flutter run --dart-define=USE_MOCK=false --dart-define=PARKING_API=true`
(Android emulator default URL `http://10.0.2.2:8080`), or a web build with
`--dart-define=API_BASE_URL=http://localhost:8080` served from an origin in the backend's `CORS_ALLOWED_ORIGINS`.

### Pending outside the app

1. Commit the backend parking work and run the screens by hand on a device (the data layer is verified; the UI was
   checked with widget tests on mock data).
2. Admin dashboard: parking areas, slots, rates, rules, approvals and permits (the backend APIs exist; see the
   backend's `REACT_ADMIN_PARKING_API_MAPPING.md`).
3. Online payments need a payment provider integrated in the backend first; the app intentionally has none.

### Found while testing (not changed, outside this module)

The existing `visitor_card.dart:39` and `delivery_card.dart:38` rows overflow on the resident dashboard at 130 % text
size. The parking smoke test discards exceptions from that starting screen for this reason.
