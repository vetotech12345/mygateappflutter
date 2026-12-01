# API integration guide

This is the REST contract the Flutter app is built against. As of 2026-11-29 every
endpoint in this guide is implemented by the Spring Boot backend (`master` branch,
migrations up to V10) and checked by the live contract tests in `test/live`.
Amenity booking and maintenance billing are in `docs/AMENITY_BILLING_API.md`; the
backend has them since migration V11 (2026-11-30). When the real API
differs, change the matching `*_dto.dart` / `*_remote_data_source.dart` file in
`lib/features/<feature>/data/`; screens and providers do not need to change.

Paths are defined in `lib/core/network/api_endpoints.dart`.

## Conventions

| Topic | Expectation |
| --- | --- |
| Base URL | `API_BASE_URL` dart-define, e.g. `https://api.example.com` |
| Auth | `Authorization: Bearer <accessToken>` on every call except `/auth/*` |
| Format | JSON, `Content-Type: application/json` (multipart only where noted) |
| Dates | ISO-8601 with offset, e.g. `2026-11-03T10:15:00Z` |
| Enums | `UPPER_SNAKE_CASE` strings (`IN_PROGRESS`, `PRE_APPROVED`) |
| Ids | Strings |
| Scoping | The backend derives society, flats and gate from the JWT. Residents only see their own flats; guards only their society. The app never sends a role. |

### Pagination

List endpoints accept `page` (0-based) and `size`, and return a Spring Data `Page`:

```json
{ "content": [ ... ], "number": 0, "size": 20, "totalElements": 42, "totalPages": 3, "last": false }
```

### Errors

```json
{
  "code": "VISITOR_ALREADY_PROCESSED",
  "message": "This request has already been handled.",
  "errors": [ { "field": "mobile", "message": "Mobile number is invalid" } ]
}
```

`message` is shown to the user as-is, so it should be human-readable. Field errors are shown under
the matching form fields (`name`, `mobile`, `email`, `title`, `description`).

| Status | App behaviour |
| --- | --- |
| 400 / 422 | Validation message, field errors under inputs |
| 401 | Refresh the token once and retry; if refresh fails, sign out ("session expired") |
| 403 | "Access denied" with the backend message (inactive account, wrong flat, missing permission, off duty) |
| 404 | "Not found" |
| 409 | Conflict (already approved, exit already recorded...) — the screen refreshes |
| 5xx | Generic "something went wrong" with retry |
| Timeout / no connection | Offline message with retry; the user stays signed in |

## Authentication

### `POST /api/v1/auth/request-otp`
Request `{ "mobile": "9876543210", "countryCode": "+91" }`
Response `{ "requestId": "otp_123", "resendAfterSeconds": 30, "expiresInSeconds": 300 }`
Errors: 403 `USER_INACTIVE`, 429 for rate limiting. Any other number gets a code: a new number signs up and starts on
Add Home (see `docs/HOME_SETUP_API.md`). Only with the backend's `SELF_SIGNUP_ENABLED=false`: 404
`USER_NOT_REGISTERED`, 403 `NO_ACTIVE_MEMBERSHIP`.

### `POST /api/v1/auth/verify-otp`
Request `{ "mobile": "9876543210", "otp": "123456", "requestId": "otp_123" }`
Response `{ "accessToken": "...", "refreshToken": "...", "expiresIn": 900, "user": { ...same as /users/me } }`
Errors: 400 `OTP_INVALID` ("Incorrect code. 4 attempts left."), 400 `OTP_EXPIRED`, 400 `OTP_LOCKED`.

### `POST /api/v1/auth/refresh`
Request `{ "refreshToken": "..." }` → same token response (rotating the refresh token is supported).
Any 4xx here signs the user out. Network failures do not.

### `POST /api/v1/auth/logout`
Request `{ "refreshToken": "..." }`. Best effort; local credentials are always cleared.

## Users and devices

### `GET /api/v1/users/me`
The role in this response is the **only** role the app uses.

```json
{
  "id": "u_1", "name": "Aarav Mehta", "mobile": "9876543210", "email": "a@example.com",
  "role": "RESIDENT", "status": "ACTIVE", "profileComplete": true, "avatarUrl": null,
  "resident": {
    "society": { "id": "soc_1", "name": "Greenwood Residency", "city": "Pune" },
    "flats": [ { "id": "flat_A_1204", "tower": "A", "number": "1204" } ],
    "primaryFlatId": "flat_A_1204",
    "occupancy": "OWNER"
  },
  "guard": null
}
```

Guard variant: `"role": "GUARD"`, `"resident": null` and

```json
"guard": {
  "society": { "id": "soc_1", "name": "Greenwood Residency" },
  "gate": { "id": "gate_main", "name": "Main Gate" },
  "shift": "Day shift · 8:00 AM – 8:00 PM",
  "onDuty": true,
  "permissions": ["VISITOR_ENTRY", "DELIVERY_ENTRY", "STAFF_ATTENDANCE"]
}
```

`profileComplete: false` sends the user to profile setup. `status` other than `ACTIVE`,
or a role other than `RESIDENT` / `GUARD`, blocks sign-in.

### `PATCH /api/v1/users/me`
Request `{ "name": "Aarav Mehta", "email": null }` → updated user. Society, flats and role are not editable.

### `GET | PUT /api/v1/users/me/notification-preferences`
`{ "VISITOR_CHECKED_IN": true, "DELIVERY_ARRIVAL": false, ... }` keyed by notification type.
`VISITOR_APPROVAL_REQUEST` is always delivered.

### `POST /api/v1/devices` / `DELETE /api/v1/devices/{token}`
Request `{ "token": "<FCM installation id>", "platform": "ANDROID" | "IOS" }`. Called after sign-in
and on token refresh; deleted on logout.

## Reference data

### `GET /api/v1/config/lookups`
Configurable categories and rules. If this endpoint is missing, the app uses built-in defaults.

```json
{
  "visitorTypes": [ { "code": "GUEST", "label": "Guest" } ],
  "deliveryCategories": [ { "code": "FOOD", "label": "Food", "requiresApproval": true },
                          { "code": "COURIER", "label": "Courier", "requiresApproval": false } ],
  "staffCategories": [ { "code": "MAID", "label": "Maid" } ],
  "complaintCategories": [ { "code": "PLUMBING", "label": "Plumbing" } ],
  "noticeCategories": [ { "code": "MAINTENANCE", "label": "Maintenance" } ],
  "visitPurposes": ["Personal visit", "Delivery"],
  "deliveryCompanies": ["QuickBite", "ParcelGo"],
  "maxInviteValidityHours": 168,
  "approvalTimeoutSeconds": 180
}
```

### `GET /api/v1/society/flats`
`[ { "id": "flat_A_1204", "tower": "A", "number": "1204" } ]` — flats in the caller's society (guard destination picker).

## Dashboards and activity

### `GET /api/v1/residents/dashboard`
```json
{
  "pendingVisitors": [ Visitor ], "pendingDeliveries": [ Delivery ],
  "todayVisitorCount": 4, "insideNowCount": 1, "todayDeliveryCount": 2, "staffInsideCount": 1,
  "openComplaintCount": 2, "unreadNoticeCount": 3,
  "latestNotices": [ Notice ], "recentActivity": [ ActivityItem ]
}
```

### `GET /api/v1/guards/dashboard`
```json
{ "todayVisitorCount": 18, "pendingApprovalCount": 2, "approvedWaitingCount": 3, "insideNowCount": 5,
  "deliveriesTodayCount": 9, "staffInsideCount": 4, "recentActivity": [ ActivityItem ] }
```

### `POST /api/v1/guards/me/duty`
Request `{ "onDuty": true }` → updated user (same shape as `/users/me`).

### `GET /api/v1/residents/activity` and `GET /api/v1/guards/activity`
Query `kind` (`VISITOR | DELIVERY | STAFF | COMPLAINT`), `page`, `size`. Page of:

```json
{ "id": "act_1", "kind": "VISITOR", "title": "Vikram Iyer entered", "subtitle": "Guest · A-1204",
  "at": "2026-11-03T10:15:00Z", "referenceId": "vis_1001", "status": "CHECKED_IN" }
```

## Visitors

**Visitor**
```json
{
  "id": "vis_1001", "name": "Vikram Iyer", "mobile": "9822011122", "type": "GUEST", "photoUrl": null,
  "flat": { "id": "flat_A_1204", "tower": "A", "number": "1204" },
  "gate": { "id": "gate_main", "name": "Main Gate" },
  "purpose": "Family visit", "status": "PENDING",
  "requestedAt": "...", "decidedAt": null, "decidedBy": null, "rejectionReason": null,
  "entryAt": null, "exitAt": null, "vehicleNumber": null, "createdBy": "Ramesh Yadav",
  "passCode": null, "validFrom": null, "validUntil": null, "guestCount": 1,
  "history": [ { "title": "Request created at Main Gate", "at": "...", "actor": "Ramesh Yadav", "status": "PENDING" } ]
}
```

Statuses: `PENDING`, `APPROVED`, `REJECTED`, `PRE_APPROVED`, `CHECKED_IN`, `CHECKED_OUT`, `CANCELLED`, `EXPIRED`.

| Method | Path | Who | Notes |
| --- | --- | --- | --- |
| GET | `/api/v1/visitors?scope=&status=&q=&from=&page=&size=` | both | `scope`: `PENDING`, `EXPECTED` (approved + valid invites), `INSIDE`, `HISTORY` |
| GET | `/api/v1/visitors/{id}` | both | 403 if not visible to the caller |
| POST | `/api/v1/visitors` | guard | Body below. With a photo: multipart, part `data` (JSON) + part `photo` (image) |
| POST | `/api/v1/visitors/invites` | resident | Pre-approval; response includes a 6-digit `passCode` |
| POST | `/api/v1/visitors/{id}/approve` | resident | Only `PENDING` |
| POST | `/api/v1/visitors/{id}/reject` | resident | `{ "reason": "Not at home" }` (optional) |
| POST | `/api/v1/visitors/{id}/cancel` | both | Guard: pending requests. Resident: own invites |
| POST | `/api/v1/visitors/{id}/entry` | guard | Only `APPROVED`, or `PRE_APPROVED` inside its window |
| POST | `/api/v1/visitors/{id}/exit` | guard | Only `CHECKED_IN`; second call → 409 |
| POST | `/api/v1/visitors/verify-pass` | guard | `{ "passCode": "482913" }` → Visitor, or 404 / 400 / 409 |

Create: `{ "name", "mobile", "type", "flatId", "purpose", "vehicleNumber" }` — the gate comes from the guard's assignment.
Invite: `{ "name", "mobile", "type", "flatId", "purpose", "validFrom", "validUntil", "guestCount", "vehicleNumber" }`.

Rules the backend must enforce (the mock backend implements the same ones):
- Residents act only on visitors for their own flats; guards only in their society, while on duty, with `VISITOR_ENTRY`.
- A request is decided once (409 afterwards). Rejected visitors can never be checked in (403).
- Invite windows must end in the future and be no longer than `maxInviteValidityHours`; expired invites become `EXPIRED`.
- On create: notify the flat's residents (`VISITOR_APPROVAL_REQUEST`). On decision: notify the gate's guards
  (`VISITOR_APPROVED` / `VISITOR_REJECTED`). On entry: notify residents (`VISITOR_CHECKED_IN`).

## Deliveries

**Delivery**
```json
{ "id": "dlv_1", "category": "FOOD", "company": "QuickBite", "agentName": "Arjun", "agentMobile": "9000011111",
  "flat": { ... }, "gate": { ... }, "status": "PENDING", "requestedAt": "...", "requiresApproval": true,
  "decidedAt": null, "entryAt": null, "exitAt": null, "packageCount": 1, "notes": null, "history": [ ... ] }
```

Statuses: `PENDING`, `APPROVED`, `REJECTED`, `LEFT_AT_GATE`, `ENTERED`, `COMPLETED`, `CANCELLED`.

| Method | Path | Who | Notes |
| --- | --- | --- | --- |
| GET | `/api/v1/deliveries?scope=&q=&from=&page=&size=` | both | `scope`: `PENDING`, `ACTIVE`, `HISTORY` |
| GET | `/api/v1/deliveries/{id}` | both | |
| POST | `/api/v1/deliveries` | guard | `{ "category", "company", "agentName", "agentMobile", "flatId", "packageCount", "notes" }`. The backend sets `PENDING` or `APPROVED` from the category rule |
| POST | `/api/v1/deliveries/{id}/approve` · `/reject` · `/leave-at-gate` | resident | Only `PENDING` |
| POST | `/api/v1/deliveries/{id}/entry` · `/exit` | guard | `APPROVED` → `ENTERED` → `COMPLETED` |

## Domestic staff

```json
{ "id": "stf_1", "name": "Sunita Devi", "mobile": "9123456780", "category": "MAID", "photoUrl": null,
  "assignedFlats": [ { ... } ], "inside": true, "lastCheckInAt": "...", "lastCheckOutAt": "...",
  "workingSince": "2023-04-01T00:00:00Z", "passNumber": "GR-S-1021" }
```

| Method | Path | Who | Notes |
| --- | --- | --- | --- |
| GET | `/api/v1/domestic-staff?q=&presence=&category=&page=&size=` | both | `presence`: `INSIDE` / `OUTSIDE`. Residents get staff assigned to their flats |
| GET | `/api/v1/domestic-staff/{id}` | both | |
| GET | `/api/v1/domestic-staff/attendance?staffId=&from=&page=&size=` | both | Page of `{ "id", "staffId", "staffName", "category", "checkInAt", "checkOutAt", "gate", "recordedBy" }` |
| POST | `/api/v1/domestic-staff/{id}/check-in` · `/check-out` | guard | Requires `STAFF_ATTENDANCE` and on duty; duplicate → 409. Check-in notifies residents (`DOMESTIC_HELP_ARRIVAL`) |

## Complaints

```json
{ "id": "cmp_1", "ticketNumber": "CMP-1042", "category": "LIFT", "title": "...", "description": "...",
  "attachments": ["https://..."], "createdAt": "...", "updatedAt": "...", "status": "OPEN",
  "adminRemarks": null, "flat": { ... }, "history": [ ... ] }
```

Statuses: `OPEN`, `IN_PROGRESS`, `RESOLVED`, `CLOSED`.

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/api/v1/complaints?status=&page=&size=` | Resident's own flats |
| GET | `/api/v1/complaints/{id}` | |
| POST | `/api/v1/complaints` | `{ "category", "title", "description", "flatId" }`. With an image: multipart, part `data` (JSON) + part `image` |

Status changes come from the admin panel; send `COMPLAINT_UPDATE` notifications.

## Notices

```json
{ "id": "ntc_1", "title": "...", "body": "...", "category": "MAINTENANCE", "publishedAt": "...",
  "postedBy": "Society Office", "important": true, "read": false, "audience": "All residents",
  "attachments": [ { "name": "Schedule.pdf", "url": "https://...", "size": "240 KB" } ] }
```

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/api/v1/notices?category=&unread=&page=&size=` | Only notices for the caller's society and audience; `read` is per user |
| GET | `/api/v1/notices/{id}` | |
| POST | `/api/v1/notices/{id}/read` | Called when a notice is opened |

## Family members

Family members belong to a flat, not to a user, so every resident of the flat sees the same
list. The list also contains the flat's registered residents (owners / tenants from the
society office), flagged `registeredResident: true`; residents cannot change those. The app
shows the entry whose `userId` is the caller as "You".

```json
{ "id": "fm_1", "name": "Priya Mehta", "relation": "SPOUSE", "mobile": "9876543211",
  "minor": false, "appAccess": true, "userId": "u_7", "registeredResident": false }
```

Relations: `SPOUSE`, `SON`, `DAUGHTER`, `FATHER`, `MOTHER`, `BROTHER`, `SISTER`, `GRANDPARENT`,
`IN_LAW`, `RELATIVE`, `OTHER`.

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/api/v1/flats/{flatId}/family-members` | Plain array, registered residents first. 403 unless the caller is a resident of the flat |
| POST | `/api/v1/flats/{flatId}/family-members` | `{ "name", "relation", "mobile"?, "minor", "appAccess" }` → the member. At most 10 family members per flat (409) |
| PUT | `/api/v1/flats/{flatId}/family-members/{id}` | Same body. 403 for registered residents and for the caller's own record |
| DELETE | `/api/v1/flats/{flatId}/family-members/{id}` | Also revokes app access. 403 for registered residents and the caller |

Validation (`400` with `fieldErrors`): `name` 2–60 letters; `mobile` a valid Indian number,
unique within the flat; `appAccess` needs a `mobile` (error on `mobile`) and an adult
(error on `appAccess`); with `appAccess` the number must not belong to another account.

`appAccess: true` creates a `RESIDENT` membership for that number on the flat: they sign in with
OTP like any resident, get the flat's visitor approvals and SOS alerts, and can manage the
family list. Turning it off or deleting the member removes the membership and ends their
sessions. During an SOS, `notifiedFamily` lists every member (other than the person raising
it) who has a mobile number or app access; those without app access should get an SMS/call.

## Service visits

No new endpoint: a service visit is a visitor invite (`POST /api/v1/visitors/invites`) with
`"type": "SERVICE"` and a purpose such as `"Plumber · UrbanFix"`. The app lists them with the
new `type` filter on `GET /api/v1/visitors?scope=&type=SERVICE`; please support `type` on that list
(any visitor type code, ignored when absent).

## Pets

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/api/v1/flats/{flatId}/pets` | Plain array. 403 unless the caller is a resident of the flat |
| POST | `/api/v1/flats/{flatId}/pets` | `{ "name", "species", "breed"?, "vaccinatedUntil"?, "notes"? }`. At most 6 per flat (409) |
| PUT | `/api/v1/flats/{flatId}/pets/{id}` | Same body |
| DELETE | `/api/v1/flats/{flatId}/pets/{id}` | |

`{ "id": "pet_1", "name": "Bruno", "species": "DOG", "breed": "Labrador", "vaccinatedUntil": "2027-03-12", "notes": "Friendly, red collar" }`.
Species: `DOG`, `CAT`, `BIRD`, `RABBIT`, `OTHER`. `vaccinatedUntil` is a date without a time
(`yyyy-MM-dd`). Validation: `name` 1–30, `breed` ≤ 40, `notes` ≤ 200 characters,
`vaccinatedUntil` within the next 3 years.

## Directory

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/api/v1/directory/contacts` | `[ { "id", "name", "role", "phone", "category" } ]`, categories `SECURITY`, `EMERGENCY`, `OFFICE`, `COMMITTEE`. Society-managed (gate phones, office, committee) plus national emergency numbers |
| GET | `/api/v1/directory/residents?q=&page=&size=` | Page of `{ "userId", "name", "flat": {...}, "mobile" }` for the caller's society, by tower, flat number, name. `q` matches name or flat. **`mobile` must be `null` unless that resident opted in** |
| GET / PUT | `/api/v1/directory/me` | `{ "showMobile": false }`. Off by default |

Residents only (403 for guards).

## Help and feedback

FAQ content ships with the app. `POST /api/v1/feedback` `{ "message", "appVersion", "platform" }`
(message 10–1000 characters) goes to the app team, not the society office.

## Polls

```json
{ "id": "poll_1", "question": "...", "options": [ { "id": "o1", "text": "Yes", "votes": 18 } ],
  "createdBy": { "id": "u_1", "name": "Meera Joshi" }, "createdAt": "...", "closesAt": "...",
  "closedEarlyAt": null, "myOptionId": "o1" }
```

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/api/v1/polls?scope=OPEN\|CLOSED&page=&size=` | Open: closing soonest first. Closed: most recent first. `myOptionId` is the caller's vote |
| GET | `/api/v1/polls/{id}` | |
| POST | `/api/v1/polls` | `{ "question", "options": ["..."], "closesAt" }`: question 10–200 characters, 2–5 distinct options (≤ 80 each), closes 1 hour to 30 days ahead. Sends `POLL` to the society's residents |
| POST | `/api/v1/polls/{id}/vote` | `{ "optionId" }`. One vote per resident, can be changed while open; 409 when closed |
| POST | `/api/v1/polls/{id}/close` | Creator only (403), sets `closedEarlyAt` |

Residents only. The app shows results after the caller votes or once the poll is closed.

## Events

```json
{ "id": "evt_1", "title": "Diwali celebration", "description": "...", "category": "FESTIVAL",
  "venue": "Clubhouse lawn", "startsAt": "...", "endsAt": "...",
  "organizer": { "id": "u_1", "name": "Meera Joshi" }, "createdAt": "...",
  "cancelled": false, "goingCount": 46, "myPeople": 2 }
```

Categories: `FESTIVAL`, `MEETING`, `SPORTS`, `KIDS`, `WORKSHOP`, `OTHER`.

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/api/v1/events?scope=UPCOMING\|PAST&page=&size=` | Upcoming (not ended) soonest first; past most recent first |
| GET | `/api/v1/events/{id}` | `myPeople` is the caller's head count, `null` when not going |
| POST | `/api/v1/events` | `{ "title", "description", "category", "venue", "startsAt", "endsAt" }`: title 5–80, venue 2–80, description ≤ 1000 characters; starts in the future (≤ 6 months), lasts ≤ 3 days. The organizer is marked as going (1). Sends `EVENT` to the society's residents |
| PUT | `/api/v1/events/{id}/rsvp` | `{ "people": 0-10 }`, 0 withdraws. 409 when cancelled or over |
| POST | `/api/v1/events/{id}/cancel` | Organizer only (403). Sends `EVENT` to everyone who RSVP'd |

Residents only.

## Gate passes

A resident's permission to take items out of the society (shifting, repair, sale, donation).
The person carrying the items shows a 6-digit code; security checks the items and lets them out
once, or stops them with a reason.

```json
{ "id": "gp_1", "code": "482913", "flat": { ... }, "purpose": "SHIFTING",
  "items": [ { "name": "Carton box", "quantity": 6 }, { "name": "Study table", "quantity": 1 } ],
  "carrier": { "name": "Raju (Shree Packers)", "mobile": "9890011223" }, "vehicleNumber": "MH12 KT 4410",
  "validFrom": "...", "validUntil": "...", "status": "ACTIVE",
  "createdBy": { "name": "Sanjay Kulkarni", "mobile": "98..." }, "createdAt": "...",
  "checkedAt": null, "checkedBy": null, "gate": null, "rejectionReason": null, "history": [ ... ] }
```

Purposes: `SHIFTING`, `REPAIR`, `SALE`, `DONATION`, `OTHER`. Statuses: `ACTIVE` → `EXITED` or
`REJECTED` (one use only); `ACTIVE` can also become `CANCELLED` (resident) or `EXPIRED` (window
ended unused, server job).

| Method | Path | Role | Notes |
| --- | --- | --- | --- |
| GET | `/api/v1/gate-passes?scope=CURRENT\|PAST&page=&size=` | both | `CURRENT` = `ACTIVE`, valid-now first. Residents: their flats. Guards: the society |
| GET | `/api/v1/gate-passes/{id}` | both | 403 for another flat's pass (resident) |
| GET | `/api/v1/gate-passes/verify?code=` | guard | `VISITOR_ENTRY`. The most recent pass with that code in any status (so the guard sees why an old code fails); 404 if none |
| POST | `/api/v1/gate-passes` | resident | `{ "flatId", "purpose", "items": [ { "name", "quantity" } ], "carrier": { "name", "mobile"? }, "vehicleNumber"?, "validFrom", "validUntil" }`. The server generates `code`, unique among `ACTIVE` passes |
| POST | `/api/v1/gate-passes/{id}/cancel` | resident | Only `ACTIVE` |
| POST | `/api/v1/gate-passes/{id}/allow-exit` | guard | Only `ACTIVE`, from 30 min before `validFrom` until `validUntil`; else 409 with a message the guard can act on |
| POST | `/api/v1/gate-passes/{id}/reject` | guard | `{ "reason" }` (required, ≤ 200 chars). Only `ACTIVE` |

Validation (`400` with `fieldErrors`): `items` 1–20 lines, names 2–60 characters, quantities
1–99; `carrierName` 2–60 characters; `carrierMobile` a valid Indian number; `vehicleNumber` a
valid plate; window at most 24 h, ending in the future, starting at most 7 days ahead.
Allow-exit and reject send `GATE_PASS_UPDATE` to the flat's residents (reject includes the reason).

## Kid exit passes

A parent's permission for a child of the flat (a family member with `minor: true`) to leave the
premises during a time window. Security records the exit and the return; both notify the flat.

```json
{ "id": "kxp_1", "flat": { ... }, "child": { "memberId": "fm_2", "name": "Kabir Mehta" },
  "validFrom": "...", "validUntil": "...", "status": "EXITED",
  "createdBy": { "name": "Aarav Mehta", "mobile": "9876543210" }, "createdAt": "...",
  "companion": "Driver Ramu", "note": "Tuition",
  "exitAt": "...", "exitGate": { "id": "gate_main", "name": "Main Gate" }, "exitRecordedBy": "Ramesh Yadav",
  "returnAt": null, "returnRecordedBy": null, "history": [ ... ] }
```

Statuses: `ACTIVE` → `EXITED` → `RETURNED`; `ACTIVE` can become `CANCELLED` (parent) or
`EXPIRED` (window ended unused, set by a server job). `companion: null` means the child goes alone.

| Method | Path | Role | Notes |
| --- | --- | --- | --- |
| GET | `/api/v1/kid-exit-passes?scope=CURRENT\|PAST&page=&size=` | both | `CURRENT` = `ACTIVE` + `EXITED`. Residents: their flats. Guards: the society. Current sorted overdue, out, valid now, later |
| GET | `/api/v1/kid-exit-passes/{id}` | both | 403 for another flat's pass (resident) |
| POST | `/api/v1/kid-exit-passes` | resident | `{ "flatId", "childMemberId", "validFrom", "validUntil", "companion"?, "note"? }` |
| POST | `/api/v1/kid-exit-passes/{id}/cancel` | resident | Only `ACTIVE` (409 once the child has left) |
| POST | `/api/v1/kid-exit-passes/{id}/exit` | guard | `VISITOR_ENTRY` permission. Only `ACTIVE` and from 15 min before `validFrom` until `validUntil`, else 409 with a message the guard can act on |
| POST | `/api/v1/kid-exit-passes/{id}/return` | guard | Only `EXITED` |

Validation (`400` with `fieldErrors`): `child` must be a minor member of the flat; `validUntil`
after `validFrom` and in the future, window at most 12 h; `validFrom` at most 7 days ahead;
`companion` / `note` at most 80 characters. Overlapping current passes for the same child → 409.
Exit and return send `KID_EXIT_UPDATE` to the flat's residents (with the gate, the time, the
companion and the expected return time).

## Emergency alerts (SOS)

```json
{ "id": "alr_1", "category": "MEDICAL", "status": "ACKNOWLEDGED", "flat": { ... },
  "raisedBy": { "name": "Aarav Mehta", "mobile": "9876543210" }, "raisedAt": "...",
  "note": "Mother feeling dizzy",
  "acknowledgedBy": { "name": "Ramesh Yadav", "mobile": "9876500001" }, "acknowledgedAt": "...",
  "closedAt": null, "closingNote": null,
  "notifiedFamily": ["Priya Mehta", "Lata Mehta"], "history": [ ... ] }
```

Categories: `MEDICAL`, `FIRE`, `SECURITY`, `LIFT_STUCK`, `ANIMAL`, `OTHER`.
Statuses: `RAISED` → `ACKNOWLEDGED` → `RESPONDING` → `RESOLVED`, or `CANCELLED` by the resident
while open. `active=true` means `RAISED`, `ACKNOWLEDGED` or `RESPONDING`.

| Method | Path | Role | Notes |
| --- | --- | --- | --- |
| GET | `/api/v1/emergency-alerts?active=&page=&size=` | both | Residents: their flats. Guards: the whole society. Newest first |
| GET | `/api/v1/emergency-alerts/{id}` | both | 403 for another flat's alert (resident) |
| POST | `/api/v1/emergency-alerts` | resident | `{ "category", "flatId", "note"? }` (note ≤ 200 chars), `Idempotency-Key` header. 409 if the flat already has an open alert. Sends `EMERGENCY_ALERT` to every guard of the society (all gates, on or off duty) and to the flat's other residents; family members with a phone number or app access are listed in `notifiedFamily` (see Family members) |
| POST | `/api/v1/emergency-alerts/{id}/acknowledge` | guard | Only from `RAISED`, else 409 (another guard took it). Sets `acknowledgedBy` |
| POST | `/api/v1/emergency-alerts/{id}/respond` | guard | "On the way". From `RAISED` it acknowledges first |
| POST | `/api/v1/emergency-alerts/{id}/resolve` | guard | `{ "note"? }` |
| POST | `/api/v1/emergency-alerts/{id}/cancel` | resident | `{ "reason"? }`. Tells guards to stand down |

Every status change sends `EMERGENCY_ALERT_UPDATE` to the flat's residents (cancel: to guards).
Neither type can be turned off in notification preferences. Without push the app polls
`?active=true` every 10 s on the guard dashboard, and the open alert every 5 s.

## Notifications

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/api/v1/notifications?page=&size=` | Page of `{ "id", "type", "title", "body", "createdAt", "read", "referenceId", "referenceType" }` |
| GET | `/api/v1/notifications/unread-count` | `{ "count": 3 }` |
| POST | `/api/v1/notifications/{id}/read` | |
| POST | `/api/v1/notifications/read-all` | |
| POST | `/api/v1/notifications/test` | 204; pushes "Test notification" to the caller's devices (Settings → Test Now) |

`referenceType: RESIDENCE` (an Add Home request was approved or not) opens My homes; on such a push the app reloads
`/users/me` so an approval opens the resident home at once.

Types: `VISITOR_APPROVAL_REQUEST`, `VISITOR_APPROVED`, `VISITOR_REJECTED`, `VISITOR_CHECKED_IN`,
`DELIVERY_ARRIVAL`, `DOMESTIC_HELP_ARRIVAL`, `COMPLAINT_UPDATE`, `ANNOUNCEMENT`, `PARKING_UPDATE`,
`EMERGENCY_ALERT`, `EMERGENCY_ALERT_UPDATE`, `KID_EXIT_UPDATE`, `GATE_PASS_UPDATE`, `POLL`, `EVENT`, `GENERAL`.

`EMERGENCY_ALERT` should be sent as a high-priority FCM message on a dedicated Android channel
with an alarm sound. In the foreground the app opens the alert straight away instead of
showing a banner.

### FCM payload

Send a `notification` block (title / body) for the system tray plus a `data` block:

```json
{
  "notification": { "title": "Vikram Iyer is at the Main Gate", "body": "Guest · Family visit" },
  "data": { "type": "VISITOR_APPROVAL_REQUEST", "referenceId": "vis_1001", "notificationId": "ntf_2" }
}
```

`referenceId` decides which screen opens (visitor, delivery, staff member, complaint, notice,
emergency alert, kid exit pass, gate pass, poll or event), using the signed-in role. `notificationId` is marked read when the notification is opened.

## Society context, vehicles and parking

Documented separately in [PARKING_API_REQUIREMENTS.md](PARKING_API_REQUIREMENTS.md). In short: the app now reads
`activeSocietyId` and `memberships[]` from `GET /users/me`, sends `X-Society-Id` after a multi-society user picks a
society, and reads `GET /flats/{id}` (all three already exist on the backend). Vehicle and parking endpoints are
proposed there and only called with `--dart-define=PARKING_API=true`. Push type `PARKING_UPDATE` opens the parking
home of the signed-in role.

## Android notification channels (push)

The app creates two channels on start (`android/app/src/main/kotlin/.../MainActivity.kt`):

| Channel id | Used for | Behaviour |
| --- | --- | --- |
| `emergency_alerts` | `EMERGENCY_ALERT` pushes | Alarm sound, long vibration, shown on the lock screen |
| `gate_updates` | everything else (manifest default) | Default sound, heads-up |

For an SOS to ring the guard's phone like an alarm, the backend must send
`android.notification.channel_id = "emergency_alerts"` (and `priority = HIGH`, which it
already does) on `EMERGENCY_ALERT` pushes. Without the channel id the push still arrives,
on `gate_updates`.
