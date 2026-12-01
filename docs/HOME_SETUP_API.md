# Add Home (self sign-up) — API contract

Anyone can sign in with an OTP and ask to join a flat; the society office approves or rejects the request from the
admin panel. Backend: migration `V12__self_service_flat_requests.sql`, package `onboarding`, tests `OnboardingIT`,
`AuthServiceSelfSignupTest`. App: `lib/features/home_setup`, tests `test/unit/home_setup_test.dart`,
`test/widget/home_setup_flows_test.dart` and the live contract test `test/live/home_setup_live_api_test.dart`.

## Flow in the app

1. **Sign in** with any number. A new number gets an account when the OTP is verified (`role: null`,
   `profileComplete: false`).
2. **Profile setup** (name, optional email).
3. **My homes** (`/homes`): the whole app while the user has no approved flat (`AppUser.needsHome`). Shows the
   requests with their status, Add Flat/Villa/Office, Account Information, Notifications and Log out.
4. **Add Home** (`/homes/add`): Country → City (popular grid + A-Z) → Society search → SELECT BUILDING → flat
   search → You are: Owner (Flat Owner / Co-owner / Family member of the owner) or Tenant → Occupancy Status →
   Sales Deed or Rental Agreement (optional, up to 3 photos/PDFs) → Owner Details for tenants (optional) →
   **Add Flat/Villa**.
5. The office approves in the admin panel (Residents → Pending approvals). The user gets a push
   (`referenceType: RESIDENCE`); the app reloads `/users/me` and opens the resident home. My homes also re-checks
   every 30 seconds while a request is waiting.

Residents who already have a flat use the same screens from **Profile → Manage Flats → Add Flat/Villa/Office**.

`needsHome` = `role` is not RESIDENT/GUARD, or RESIDENT without any approved flat (the backend sends the resident
block with `flats: []` while a request is pending). Such a user can only open `/homes`, `/homes/add`,
`/settings/profile`, `/notifications` and `/settings/notifications`.

## Sign-in change

`POST /auth/request-otp` no longer answers 404 `USER_NOT_REGISTERED` or 403 `NO_ACTIVE_MEMBERSHIP` while self
sign-up is on (backend `SELF_SIGNUP_ENABLED`, default `true`). Blocked accounts still get 403 `USER_INACTIVE`. The
OTP rate limits apply to new numbers too. With `SELF_SIGNUP_ENABLED=false` the old rule is back.

A user without an approved flat has no society role: every society endpoint answers 403 (`NO_ACTIVE_MEMBERSHIP` or
`ACCESS_DENIED`) until the office approves a flat.

## Endpoints (`/api/v1/onboarding`, any signed-in user)

| Method | Path | Response |
| --- | --- | --- |
| GET | `/countries` | `[{ "name": "India", "societies": 12 }]` (countries with active societies; no country = India) |
| GET | `/cities?country=&q=` | `[{ "name": "Pune", "state": "Maharashtra", "societies": 4, "popular": true }]` A-Z; the 9 cities with the most societies are `popular` (none while searching) |
| GET | `/societies?country=&city=&q=` | `[{ "id", "name", "address", "city", "state", "pinCode" }]` by name, at most 50; `q` matches name or address |
| GET | `/societies/{id}/buildings` | `[{ "id", "code": "A", "name": "Tower A" }]` active towers; 404 for an unknown or inactive society |
| GET | `/buildings/{id}/flats?q=` | `[{ "id", "number": "101", "wing": null, "floor": 1, "label": "A-101" }]` active flats, by wing, floor, number; never who lives there |
| POST | `/flat-requests` | 201 flat request (below). JSON body, or multipart: part `data` (JSON) + up to 3 parts `documents` (JPEG, PNG, WebP or PDF, 5 MB each) |
| GET | `/flat-requests` | The caller's flats: ACTIVE first, then PENDING, then REJECTED of the last 30 days (only the latest rejection per flat, and none for a flat asked again) |
| DELETE | `/flat-requests/{id}` | 204. Withdraws a PENDING request the caller sent (documents deleted). 404 for someone else's, 409 `FLAT_REQUEST_NOT_PENDING` once decided |

Plus `POST /api/v1/notifications/test` (204): pushes "Test notification" to the caller's devices even if they turned
general notifications off ("Not getting notifications? Test now").

### Request body

```json
{ "flatId": "…", "relation": "TENANT", "occupancyStatus": "MOVING_IN",
  "ownerName": "Suresh Rao", "ownerMobile": "9876543210" }
```

* `relation`: `OWNER` (Flat Owner), `CO_OWNER`, `OWNER_FAMILY` (Family member of the owner), `TENANT`.
  The membership's `occupancy` becomes OWNER, OWNER, FAMILY, TENANT.
* `occupancyStatus`: `RESIDING`, `MOVING_IN`, `LET_OUT`, `VACANT`. The last two only for OWNER / CO_OWNER
  (else 400 on `occupancyStatus`).
* `ownerName`, `ownerMobile`: tenants only, both optional; ignored for owners. The owner's number cannot be the
  caller's own (400 on `ownerMobile`).

Errors: 400 on `name` (the caller has no name yet), 404 `FLAT_NOT_FOUND`, 400 `INVALID_FLAT` (inactive flat or
building), 409 `RESIDENT_ALREADY_LINKED` ("You have already added this flat."), 409 `FLAT_REQUEST_LIMIT` (3 requests
waiting), 400 on `documents` (more than 3), 413/415 for file size/type.

### Flat request (response)

```json
{ "id": "…", "society": { "id": "…", "name": "Greenwood Residency", "city": "Pune" },
  "flat": { "id": "…", "tower": "B", "wing": null, "number": "1103", "label": "B-1103" },
  "building": "Tower B", "relation": "TENANT", "occupancy": "TENANT", "occupancyStatus": "MOVING_IN",
  "status": "PENDING", "rejectionReason": null, "ownerName": "Suresh Rao", "ownerMobile": "9811100000",
  "selfRequested": true, "primary": false, "cancellable": true,
  "documents": [ { "id": "…", "kind": "RENTAL_AGREEMENT", "name": "agreement.pdf",
                   "contentType": "application/pdf", "sizeBytes": 23, "url": "https://…/api/v1/files/…?expires=…&signature=…" } ],
  "createdAt": "2026-12-01T09:10:00Z", "approvedAt": null }
```

`id` is the flat membership id, the same id the admin panel approves (`POST /residents/{id}/approve`) or rejects
(`POST /residents/{id}/reject`, `{ "reason": "…" }`). Office-added flats have `relation: null` and
`selfRequested: false`.

## Society office side (admin panel, unchanged)

The request is a PENDING resident, so the existing **Pending approvals** list, Approve and Reject work as before.
`GET /residents` and `GET /residents/{id}` now also return `selfRequested`, `relation`, `occupancyStatus`,
`ownerName`, `ownerMobile` and `documents` (signed links) for the panel to show later. Society admins get a
"New resident request" notification whose text carries the details, e.g. *"Ravi Kumar wants to join A-201 as tenant
(moving in). Owner: Suresh Rao, 9876543210. 1 document attached."*

On approval the user gets "Residence approved"; on rejection "Request not approved" with the reason (both
`type: GENERAL`, `referenceType: RESIDENCE`, `referenceId` = membership id). An approved "Family member of the
owner" is listed in the owner's My Family with app access, so the owner can remove it.

## Build settings

* `--dart-define=TERMS_URL=…`, `PRIVACY_URL=…`: the Settings footer links (hidden when not set).
* `--dart-define=APP_SHARE_URL=…`: store link added to "Tell a friend".
* Backend `SELF_SIGNUP_ENABLED=false`: only numbers the office added can sign in.
