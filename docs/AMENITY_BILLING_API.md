# Amenity booking and maintenance bills: API contract

Status (2026-11-30): **built in the app and on the backend** (Spring Boot, migration
`V11__amenities_and_maintenance_bills.sql`), checked by
`test/live/amenity_billing_live_api_test.dart`. Live builds show both features by default.
For a server older than V11, build with `--dart-define=AMENITY_API=false` /
`--dart-define=BILLING_API=false` to hide the entry points.

The backend also has society office endpoints the app does not call (admin panel):
create and change amenities (opening hours `opensAt`/`closesAt`, slot length, fee, rules,
`active`), approve or reject pending bookings, issue bills, record payments and waive
bills. See the backend's `FLUTTER_BACKEND_API_MAPPING.md` §13.

Conventions are those of `docs/API_INTEGRATION.md`: JWT auth, society from the token (or
`X-Society-Id`), ISO-8601 dates, `UPPER_SNAKE_CASE` enums, Spring `Page` for lists, the
standard error body. Money is `{ "amount": "1500.00", "currency": "INR" }`.

Action endpoints return the full updated object (200/201 JSON). The app parses it, so an
empty 204 would fail.

## Amenities (resident)

### `GET /api/v1/amenities`

```json
[
  {
    "id": "am_1", "name": "Clubhouse hall", "description": "Air-conditioned hall with a pantry.",
    "location": "Tower C, ground floor",
    "slotMinutes": 180, "maxGuests": 60, "maxAdvanceDays": 30,
    "fee": { "amount": "1500.00", "currency": "INR" },
    "requiresApproval": true, "cancelCutoffMinutes": 1440,
    "rules": ["No loud music after 10 PM"], "active": true
  }
]
```

`GET /api/v1/amenities/{id}` returns one amenity in the same shape.

### `GET /api/v1/amenities/{id}/slots?date=2026-12-01`

Slots of that calendar day (society time zone), in order:

```json
[ { "startsAt": "2026-12-01T03:30:00Z", "endsAt": "2026-12-01T06:30:00Z", "available": true, "bookedByMe": false } ]
```

`available` is false when taken, blocked by the society, in the past, outside
`maxAdvanceDays`, or when the amenity is not `active`. `bookedByMe` is true when one of the
caller's flats holds the slot.

### `GET /api/v1/amenity-bookings?scope=UPCOMING|PAST&page=0&size=20`

Bookings of the caller's flats. `UPCOMING` = `PENDING`/`CONFIRMED` whose end is in the
future, soonest first. `PAST` = everything else, newest first.

```json
{
  "id": "ab_1",
  "amenity": { "id": "am_1", "name": "Clubhouse hall" },
  "flat": { "id": "f1", "tower": "A", "number": "1204" },
  "startsAt": "...", "endsAt": "...", "guests": 25,
  "status": "PENDING",
  "fee": { "amount": "1500.00", "currency": "INR" },
  "cancelCutoffMinutes": 1440,
  "note": "Birthday party", "rejectionReason": null,
  "bookedBy": { "id": "u_1", "name": "Aarav Mehta" },
  "createdAt": "..."
}
```

`status`: `PENDING` (needs office approval), `CONFIRMED`, `REJECTED`, `CANCELLED`, `COMPLETED`
(a confirmed booking whose end has passed).

`GET /api/v1/amenity-bookings/{id}` returns one booking (403 for another flat's booking).

### `POST /api/v1/amenity-bookings` (needs an `Idempotency-Key`)

```json
{ "amenityId": "am_1", "flatId": "f1", "startsAt": "...", "endsAt": "...", "guests": 25, "note": "Birthday party" }
```

Returns 201 with the booking: `PENDING` if the amenity `requiresApproval`, else `CONFIRMED`.
Rules the app also checks (`validateAmenityBooking` in `lib/features/amenities/domain/amenity.dart`):

| Rule | Error |
| --- | --- |
| Slot must be one of the listed slots, not started | 400 `startsAt` |
| Day within `maxAdvanceDays` | 400 `startsAt` |
| `guests` 1 to `maxGuests` | 400 `guests` |
| `note` up to 200 characters | 400 `note` |
| Amenity `active` | 409 `AMENITY_CLOSED` |
| Slot already taken (race) | 409 `AMENITY_SLOT_TAKEN` |
| At most 2 upcoming bookings per flat per amenity | 409 `AMENITY_BOOKING_LIMIT` |
| Flat must be the caller's | 403 |

### `POST /api/v1/amenity-bookings/{id}/cancel`

Allowed while `PENDING`/`CONFIRMED` and before `startsAt - cancelCutoffMinutes`; else
409. Returns the cancelled booking.

Pushes: `AMENITY_BOOKING` when the office confirms or rejects a booking (opens the
booking).

## Maintenance bills (resident, read-only)

### `GET /api/v1/maintenance-bills/summary`

```json
{ "outstanding": { "amount": "4550.00", "currency": "INR" }, "overdueCount": 1, "nextDueDate": "2026-12-15" }
```

### `GET /api/v1/maintenance-bills?scope=DUE|PAID&page=0&size=20`

Bills of the caller's flats. `DUE` = not settled, oldest due date first. `PAID` = `PAID`
or `WAIVED`, newest period first.

```json
{
  "id": "bill_1", "billNumber": "GR/2026-11/A-1204",
  "flat": { "id": "f1", "tower": "A", "number": "1204" },
  "period": "2026-11-01", "issuedAt": "2026-11-01T03:30:00Z", "dueDate": "2026-11-15",
  "lines": [
    { "label": "Maintenance (1,250 sq ft × ₹3)", "amount": { "amount": "3750.00", "currency": "INR" } },
    { "label": "Sinking fund", "amount": { "amount": "500.00", "currency": "INR" } }
  ],
  "total": { "amount": "4250.00", "currency": "INR" },
  "paid": { "amount": "2000.00", "currency": "INR" },
  "status": "PARTIALLY_PAID",
  "note": null,
  "payments": [
    { "id": "pay_1", "amount": { "amount": "2000.00", "currency": "INR" }, "paidAt": "...", "method": "UPI", "reference": "UPI 4321 8765" }
  ]
}
```

`status`: `UNPAID`, `PARTIALLY_PAID`, `PAID`, `WAIVED`. The app works out "overdue" from
`dueDate` (unpaid after the end of that day), so the server does not need an `OVERDUE`
status. `method`: `UPI`, `CASH`, `CHEQUE`, `BANK_TRANSFER`, `ONLINE`.

`GET /api/v1/maintenance-bills/{id}` returns one bill (403 for another flat's bill).

Issuing a bill, recording payments and waiving are society office endpoints on the backend;
bulk generation and the defaulters report are admin-dashboard work (Task 1, week 4). None
of them is called by the app.

Pushes: `MAINTENANCE_BILL` when a bill is issued (opens the bill). Not sent yet: a reminder
3 days before the due date.
