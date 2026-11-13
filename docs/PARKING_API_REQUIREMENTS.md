# Society & parking API requirements

> **Update 2026-11-13: the backend now implements this whole contract** (packages `vehicle`, `parking`,
> `parkingpayment`, `parkingreport`, migration `V9__vehicles_and_parking.sql`; not yet committed in the backend repo).
> Its own mapping is `C:\mygateappbackend\mygateapp-backend\docs\FLUTTER_PARKING_API_MAPPING.md`. The app's real
> data layer was verified against a running backend with `test/live/parking_live_api_test.dart` (17 checks, all
> passing). The "Missing" markers below describe the state on 2026-11-12. Differences found:
>
> - `GET /parking/slots` returns a Spring page; `ApiClient.getList` reads its `content`, so nothing changes.
> - Office payments can use `UPI` and `BANK_TRANSFER`; the app's `PaymentMethod` enum now includes both.
> - A missing guard toggle is reported as `403 GUARD_PERMISSION_DENIED` (any 403 shows the permission screen).
> - Charges are counted in whole minutes, so a paid stay shorter than one minute is free.
> - Guards created before V9 must be granted `VEHICLE_ENTRY` (`PUT /api/v1/guards/{id}`).
> - Guard search by slot or permit did not find hyphenated numbers (`B1-042`); fixed in the backend on 2026-11-13.
> - Slot search returns the vehicle currently allotted to or parked in the slot, not future allocations.

Contract used by the Flutter society, vehicle and parking module. Every row says whether the Spring Boot backend
(`C:\mygateappbackend\mygateapp-backend`, checked 2026-11-12) implements it.

- **Exists**: implemented and used by the app today.
- **Missing**: proposed here. The app has a typed client for it in `lib/features/*/data/*_remote_data_source.dart`, but
  only calls it when the app is built with `--dart-define=PARKING_API=true`. Without the flag, real-API builds show
  "not enabled on your society's server yet" and hide the parking entry points. Mock builds (`USE_MOCK=true`) use
  in-memory simulations instead.

The Flutter code is the reference for field names: DTOs live in `lib/features/parking/data/parking_dto.dart`,
`lib/features/vehicles/data/vehicle_dto.dart` and `lib/features/society/data/society_dto.dart`, and
`test/unit/parking_dto_test.dart` parses the examples in this document.

## 1. Conventions

All conventions of `docs/API_INTEGRATION.md` apply: `/api/v1` prefix, bearer JWT, ISO-8601 UTC timestamps, Spring
pages `{content, number, size, totalElements, last}`, errors `{code, message, errors[{field, message}]}`.

| Topic | Rule |
| --- | --- |
| Society scope | The backend derives the society from the JWT membership. Users with several memberships send `X-Society-Id: <uuid>` (already supported by `AccessService`). Every parking query and command must be limited to that society; ids from other societies return `404` or `403 SOCIETY_ACCESS_DENIED` |
| Resident scope | Residents only see and change vehicles, requests, allocations, permits, sessions and payments of their own active flats in the current society |
| Guard scope | Guards see the current society. Writes require an on-duty guard (`403 GUARD_OFF_DUTY`) with the new permission `VEHICLE_ENTRY` (`403 PERMISSION_DENIED` otherwise) |
| Vehicle numbers | Sent as typed; the server normalises to upper case without spaces/hyphens (`MH12AB1234`) and stores the normalised form. Display formatting is client-side |
| Money | `{ "amount": "120.00", "currency": "INR" }`: decimal string, never a float. The client never calculates totals; it only formats server amounts |
| Idempotency | `POST` entry, exit and payment calls carry `Idempotency-Key: <uuid v4>` (existing `IdempotencyFilter`). A retried key must return the first response |
| Server time | Entry/exit timestamps, validity windows, quotes and payment times are always set by the server |
| Empty bodies | Endpoints called with `POST` return JSON (Flutter's `ApiClient.postJson` rejects empty `204` bodies) |

## 2. Endpoint status

| # | Method & path | Caller | Status | Used by |
| --- | --- | --- | --- | --- |
| S1 | `GET /users/me` (+ `activeSocietyId`, `memberships[]`) | any | **Exists** | session, society switcher |
| S2 | Header `X-Society-Id` | any | **Exists** | every request after a society is chosen |
| S3 | `GET /flats/{id}` | resident of the flat | **Exists** | tower name, wing, floor, type, area |
| S4 | `GET /society/flats` | member | **Exists** | flat picker (unchanged) |
| S5 | `GET /societies/my` | resident, guard | Missing | society address, contacts, towers |
| P1 | `GET /parking/config` | resident, guard | Missing | rules, feature switches, areas |
| V1 | `GET /vehicles?q=&page=&size=` | resident | Missing | My vehicles |
| V2 | `GET /vehicles/{id}` | resident | Missing | vehicle details |
| V3 | `POST /vehicles` | resident | Missing | add vehicle |
| V4 | `PATCH /vehicles/{id}` | resident | Missing | edit vehicle, deactivate |
| V5 | `POST /vehicles/{id}/submit` | resident | Missing | request registration approval |
| P2 | `GET /parking/summary` | resident | Missing | parking hub, home card, alerts |
| P3 | `GET /parking/allocations/mine` | resident | Missing | My parking slots |
| P4 | `GET /parking/permits/mine` | resident | Missing | parking permits |
| P5 | `GET /parking/requests/mine?status=&type=&page=&size=` | resident | Missing | requests, visitor parking list |
| P6 | `POST /parking/requests` | resident | Missing | additional slot, temporary permit, paid monthly permit |
| P7 | `POST /parking/requests/{id}/cancel` | resident | Missing | cancel a pending request |
| P8 | `POST /parking/visitor-requests` | resident | Missing | visitor parking |
| P9 | `GET /parking/availability?usage=&vehicleType=&from=&until=` | resident, guard | Missing | availability check |
| P10 | `GET /parking/rates?vehicleType=` | resident, guard | Missing | rate cards |
| P11 | `POST /parking/quotes` | resident, guard | Missing | fee estimate / exit charge |
| P12 | `GET /parking/sessions?scope=&...` | resident, guard | Missing | history, sessions, exit list |
| P13 | `GET /parking/sessions/{id}` | resident, guard | Missing | session details |
| P14 | `GET /parking/payments?page=&size=` | resident | Missing | payment history |
| P15 | `GET /parking/payments/{id}` | resident, guard | Missing | receipt |
| G1 | `GET /guards/parking/dashboard` | guard | Missing | vehicle dashboard |
| G2 | `GET /parking/vehicles/search?q=&by=&category=` | guard | Missing | vehicle search, society vehicles |
| G3 | `GET /parking/slots?areaId=` | guard | Missing | slot map in availability |
| G4 | `POST /parking/verifications` | guard | Missing | verify before entry |
| G5 | `POST /parking/sessions` | guard | Missing | record entry |
| G6 | `POST /parking/sessions/{id}/payments` | guard | Missing | record a cash / UPI-at-gate payment |
| G7 | `POST /parking/sessions/{id}/close` | guard | Missing | record exit |
| N1 | Notification type `PARKING_UPDATE` | resident, guard | Missing | parking notifications (push + list) |
| A1 | `GuardPermission.VEHICLE_ENTRY` in `/users/me` | guard | Missing | gates every guard parking write |

The master prompt's `GET /api/v1/auth/me` is **not** used: the established contract is `GET /api/v1/users/me` (S1).
Its suggested `GET /api/v1/parking/slots` is G3 (guard slot map); residents use P3 instead.

Admin-side prerequisites (React admin + backend, out of scope for the app): CRUD for parking areas, slots, rates and
rules; vehicle approval/rejection; request approval/rejection with slot assignment; permit issue/revoke for
society, staff, service and emergency vehicles; overstay job; payment reconciliation and refunds.

## 3. Payloads

### S1 `GET /users/me` (exists — fields the app now reads)

```json
{
  "id": "usr_res_aarav", "name": "Aarav Mehta", "mobile": "9876543210", "role": "RESIDENT", "status": "ACTIVE",
  "activeSocietyId": "soc_greenwood",
  "memberships": [
    { "societyId": "soc_greenwood", "societyName": "Greenwood Residency", "role": "RESIDENT", "status": "ACTIVE" },
    { "societyId": "soc_lakeview", "societyName": "Lakeview Towers", "role": "RESIDENT", "status": "ACTIVE" }
  ],
  "resident": { "society": { "id": "soc_greenwood", "name": "Greenwood Residency", "city": "Pune" },
                "flats": [ { "id": "flat_A_1204", "tower": "A", "wing": null, "number": "1204", "label": "A-1204" } ],
                "primaryFlatId": "flat_A_1204", "occupancy": "OWNER", "familyMembers": [] },
  "guard": null
}
```

Switching society: the app stores the chosen id, sends it as `X-Society-Id` and re-reads `/users/me`. If the
returned `activeSocietyId` differs (membership no longer valid) the app reverts the selection.

### S3 `GET /flats/{id}` (exists)

```json
{ "id": "flat_A_1204", "towerCode": "A", "towerName": "Tower A", "wingName": null, "floorNumber": 12,
  "flatNumber": "1204", "label": "A-1204", "flatType": "3BHK", "areaSqft": 1450, "status": "ACTIVE" }
```

### S5 `GET /societies/my`

```json
{ "id": "soc_greenwood", "code": "GREENWOOD", "name": "Greenwood Residency",
  "addressLine1": "Survey No. 42, Baner Road", "addressLine2": "Near Balewadi Phata", "city": "Pune",
  "state": "Maharashtra", "pinCode": "411045", "country": "India",
  "contactPhone": "+91 20 4000 1234", "contactEmail": "office@greenwood.example", "officeHours": "Mon–Sat, 9 AM – 6 PM",
  "towers": [ { "id": "twr_A", "code": "A", "name": "Tower A", "floorCount": 14, "wings": [] } ] }
```

### Shared fragments

```json
"vehicleRef": { "id": "veh_1001", "registrationNumber": "MH12AB1234", "vehicleType": "CAR",
                "make": "Hyundai", "model": "Creta", "color": "White" }
"areaRef":    { "id": "pa_gw_b1", "name": "Basement 1", "level": "B1" }
"slotRef":    { "id": "ps_gw_b1_042", "number": "B1-042", "area": { "...areaRef" }, "vehicleTypes": ["CAR"] }
"permitRef":  { "id": "pmt_1001", "permitNumber": "GW-RES-0142", "type": "RESIDENT", "status": "ACTIVE",
                "validUntil": "2027-03-31T18:29:59Z" }
"money":      { "amount": "120.00", "currency": "INR" }
```

### P1 `GET /parking/config`

```json
{ "visitorParkingEnabled": true, "paidParkingEnabled": true, "onlinePaymentEnabled": false,
  "visitorParkingAutoApprove": true, "maxVisitorParkingHours": 12, "maxVehiclesPerFlat": 4,
  "maxTemporaryPermitDays": 30, "vehicleNumberFormat": "INDIA",
  "rules": [ "Park only in your allotted slot.", "Visitor vehicles must leave by 11 PM." ],
  "areas": [ { "id": "pa_gw_b1", "code": "B1", "name": "Basement 1", "level": "B1", "usage": "RESIDENT",
               "vehicleTypes": ["CAR"], "totalSlots": 40, "availableSlots": 6, "reserved": false,
               "notes": "Allotted resident car parking" } ] }
```

`usage`: `RESIDENT`, `VISITOR`, `PAID`, `SOCIETY` (society-owned vehicles), `STAFF` (management staff), `SERVICE`
(maintenance / service vehicles), `EMERGENCY`, `COMMON` (authorised common use), `RESERVED`.
`vehicleNumberFormat`: `INDIA` (state code, RTO, series, number, plus Bharat `BH` series) or `GENERIC` (4–13 letters
or digits).

### Vehicles V1–V5

```json
{ "id": "veh_1001", "registrationNumber": "MH12AB1234", "vehicleType": "CAR", "make": "Hyundai", "model": "Creta",
  "color": "White", "society": { "id": "soc_greenwood", "name": "Greenwood Residency", "city": "Pune" },
  "flat": { "id": "flat_A_1204", "tower": "A", "number": "1204" }, "ownerName": "Aarav Mehta", "active": true,
  "registration": { "status": "APPROVED", "submittedAt": "2026-01-10T05:00:00Z", "reviewedAt": "2026-01-11T06:00:00Z",
                    "reviewedBy": "Society Office", "remarks": null },
  "assignedSlot": { "...slotRef" }, "createdAt": "2026-01-10T05:00:00Z", "updatedAt": "2026-01-11T06:00:00Z" }
```

- `vehicleType`: `CAR`, `BIKE`, `SCOOTER`, `OTHER`.
- `registration.status`: `NOT_SUBMITTED`, `PENDING`, `APPROVED`, `REJECTED`, `SUSPENDED`.
- V3 body: `{ "registrationNumber", "vehicleType", "make", "model", "color", "flatId", "submitForApproval": true }`.
  `409 VEHICLE_ALREADY_REGISTERED` when the normalised number exists in the society; `422 VEHICLE_LIMIT_REACHED`
  above `maxVehiclesPerFlat`; `403` for a flat the caller does not occupy. Ownership is **claimed**, not proven: the
  society office approves it (documents are checked offline).
- V4 body (all optional): `{ "make", "model", "color", "registrationNumber", "vehicleType", "active" }`. Changing
  the number or type of an approved vehicle moves it back to `PENDING` and suspends its allocation until re-approved.
- V5: allowed from `NOT_SUBMITTED` or `REJECTED`; `409` otherwise. Returns the vehicle.

### P2 `GET /parking/summary`

```json
{ "vehicleCount": 3, "approvedVehicleCount": 2, "pendingVehicleCount": 1, "activeAllocationCount": 1,
  "pendingRequestCount": 1, "activePermitCount": 1, "visitorVehiclesInside": 0,
  "unpaidAmount": { "amount": "0.00", "currency": "INR" },
  "alerts": [ { "id": "alr_1", "type": "PERMIT_EXPIRING", "severity": "WARNING", "title": "Permit expires in 5 days",
                "message": "GW-TMP-0007 for KA05MN4455 ends on 17 Nov.", "referenceId": "pmt_1003",
                "at": "2026-11-12T04:00:00Z" } ] }
```

`type`: `PERMIT_EXPIRING`, `OVERSTAY`, `PAYMENT_DUE`, `REQUEST_UPDATE`, `VEHICLE_UPDATE`, `GENERAL`;
`severity`: `INFO`, `WARNING`, `CRITICAL`.

### P3 allocation, P4 permit

```json
{ "id": "alc_1001", "slot": { "...slotRef" }, "allocationType": "PERMANENT", "status": "ACTIVE",
  "flat": { "id": "flat_A_1204", "tower": "A", "number": "1204" }, "vehicle": { "...vehicleRef" },
  "validFrom": "2025-04-01T00:00:00Z", "validUntil": null }
```

```json
{ "id": "pmt_1001", "permitNumber": "GW-RES-0142", "type": "RESIDENT", "status": "ACTIVE", "holderName": "Aarav Mehta",
  "vehicleNumber": "MH12AB1234", "vehicleType": "CAR", "flat": { "...flatRef" }, "slot": { "...slotRef" },
  "area": { "...areaRef" }, "validFrom": "2026-04-01T00:00:00Z", "validUntil": "2027-03-31T18:29:59Z",
  "issuedBy": "Society Office", "conditions": [ "Valid only for slot B1-042" ] }
```

- `allocationType`: `PERMANENT`, `TEMPORARY`, `VISITOR`, `PAID`, `SOCIETY`. Allocation `status`: `ACTIVE`, `PENDING`,
  `EXPIRED`, `REVOKED`, `SUSPENDED`.
- Permit `type`: `RESIDENT`, `TEMPORARY`, `VISITOR`, `PAID_MONTHLY`, `SOCIETY`, `STAFF`, `SERVICE`, `EMERGENCY`.
  Permit `status`: `ACTIVE`, `PENDING_PAYMENT`, `EXPIRED`, `REVOKED`, `SUSPENDED`.

### P5–P8 requests

```json
{ "id": "prq_1001", "referenceNumber": "PR-1042", "type": "VISITOR_SLOT", "status": "APPROVED",
  "flat": { "...flatRef" }, "vehicle": null, "vehicleNumber": "MH14XY4321", "vehicleType": "CAR",
  "preferredArea": null, "rate": null, "validFrom": "2026-11-12T12:30:00Z", "validUntil": "2026-11-12T16:30:00Z",
  "reason": "Family dinner", "createdAt": "2026-11-12T09:00:00Z", "decidedAt": "2026-11-12T09:00:01Z",
  "decidedBy": "Auto-approved", "decisionRemarks": null, "assignedSlot": { "...slotRef" }, "permit": null,
  "visitor": { "visitorId": "vis_1005", "name": "Neha Kulkarni", "mobile": "9822012345", "purpose": "Family visit",
               "expectedArrival": "2026-11-12T12:30:00Z", "expectedDeparture": "2026-11-12T16:30:00Z" },
  "quote": null }
```

- `type`: `ADDITIONAL_SLOT`, `TEMPORARY_PERMIT`, `VISITOR_SLOT`, `PAID_PERMIT`. `status`: `PENDING`, `APPROVED`,
  `REJECTED`, `EXPIRED`, `CANCELLED`.
- P6 body: `{ "type", "flatId", "vehicleId", "vehicleNumber", "vehicleType", "preferredAreaId", "rateId",
  "validFrom", "validUntil", "reason" }`. `ADDITIONAL_SLOT` and `PAID_PERMIT` need an approved vehicle of the flat;
  `TEMPORARY_PERMIT` takes a number and a window of at most `maxTemporaryPermitDays`; `PAID_PERMIT` needs a `MONTHLY`
  rate. `409 REQUEST_ALREADY_PENDING` for a duplicate.
- P8 body: `{ "flatId", "visitorId", "visitorName", "visitorMobile", "vehicleNumber", "vehicleType",
  "expectedArrival", "expectedDeparture", "purpose", "parkingType": "VISITOR" | "PAID", "rateId" }`. `visitorId` links
  an existing visitor record of the same flat instead of creating a new identity. The server allocates a temporary
  slot (`APPROVED` + `assignedSlot`) or leaves it `PENDING` for the office; `409 PARKING_UNAVAILABLE` when no slot is
  free in the window.

### P9 availability

```json
{ "usage": "VISITOR", "vehicleType": "CAR", "from": "...", "until": "...", "availableSlots": 3, "totalSlots": 8,
  "areas": [ { "area": { "...areaRef" }, "available": 3, "total": 8 } ], "nextAvailableAt": null,
  "paidAlternativeAvailable": true }
```

### P10 rate, P11 quote

```json
{ "id": "rate_gw_vis_car_hr", "code": "VIS-CAR-HR", "name": "Visitor car · hourly", "billingUnit": "HOURLY",
  "vehicleType": "CAR", "appliesTo": "VISITOR", "amount": { "amount": "30.00", "currency": "INR" },
  "freeMinutes": 120, "gracePeriodMinutes": 15, "maxPerDay": { "amount": "300.00", "currency": "INR" },
  "description": "First 2 hours free for visitors" }
```

`billingUnit`: `HOURLY`, `DAILY`, `MONTHLY`. `appliesTo`: `VISITOR`, `RESIDENT`, `PUBLIC`, `ALL`.

P11 body: `{ "rateId", "vehicleType", "from", "until" }` (estimate) or `{ "sessionId" }` (charge to close a session
now).

```json
{ "id": "qt_5001", "rate": { "...rate" }, "sessionId": null, "from": "...", "until": "...", "billableMinutes": 120,
  "lines": [ { "label": "2 h × ₹30.00", "amount": { "amount": "60.00", "currency": "INR" } } ],
  "subtotal": { "amount": "60.00", "currency": "INR" }, "tax": { "amount": "10.80", "currency": "INR" },
  "taxLabel": "GST 18%", "total": { "amount": "70.80", "currency": "INR" },
  "calculatedAt": "...", "expiresAt": "..." }
```

### P12–P13 session

```json
{ "id": "pss_1001", "vehicleNumber": "MH12AB1234", "vehicleType": "CAR", "category": "RESIDENT",
  "vehicle": { "...vehicleRef" }, "visitorId": null, "visitorName": null, "flat": { "...flatRef" },
  "slot": { "...slotRef" }, "permit": { "...permitRef" }, "entryGate": { "id": "gate_main", "name": "Main Gate" },
  "entryAt": "...", "exitGate": null, "exitAt": null, "validUntil": null, "status": "ACTIVE",
  "charges": { "rate": null, "estimated": null, "final": null, "paymentStatus": "NOT_APPLICABLE", "paymentId": null,
               "paidUntil": null },
  "exitAllowed": true, "exitBlockedReason": null, "recordedBy": "Ramesh Yadav" }
```

- `category`: `RESIDENT`, `VISITOR`, `PAID`, `SOCIETY`, `STAFF`, `SERVICE`, `EMERGENCY`.
- `status`: `ACTIVE`, `OVERSTAY`, `COMPLETED`, `CANCELLED`.
- `charges.paymentStatus`: `NOT_APPLICABLE`, `PENDING`, `PAID`, `WAIVED`, `FAILED`.
- P12 query: `scope` = `MINE` (resident default) | `ACTIVE` | `OVERSTAY` | `HISTORY`, plus `vehicleId`, `category`,
  `q` (number, flat, slot), `paid`, `from`, `to`, `page`, `size`. Newest first.

### P14–P15 payment & receipt

```json
{ "id": "pay_1001", "status": "PAID", "amount": { "...money" }, "method": "CASH", "purpose": "SESSION",
  "sessionId": "pss_0990", "permitId": null, "vehicleNumber": "MH14XY4321", "description": "Visitor parking overstay",
  "createdAt": "...", "paidAt": "...", "recordedBy": "Ramesh Yadav",
  "receipt": { "receiptNumber": "GW-RC-2026-00031", "issuedAt": "...", "payerName": "Neha Kulkarni",
               "societyName": "Greenwood Residency", "lines": [ { "label": "...", "amount": { "...money" } } ],
               "subtotal": { "...money" }, "tax": { "...money" }, "taxLabel": "GST 18%", "total": { "...money" },
               "issuedBy": "Ramesh Yadav" } }
```

`status`: `PENDING`, `PAID`, `FAILED`, `REFUNDED`, `WAIVED`. `method`: `CASH`, `UPI_AT_GATE`, `CARD_AT_GATE`, `ONLINE`,
`WAIVER`. `purpose`: `SESSION`, `PERMIT`.

### G1 guard dashboard

```json
{ "vehiclesInside": 4, "todayEntries": 6, "todayExits": 2, "visitorVehiclesWaiting": 1, "pendingRequests": 2,
  "activePaidSessions": 1, "overstayCount": 1, "areas": [ { "...area with availableSlots" } ],
  "recentSessions": [ { "...session" } ] }
```

### G2 vehicle search

Query: `q` (required, ≥ 2 chars), `by` = `VEHICLE` | `FLAT` | `SLOT` | `PERMIT` (default `VEHICLE`), optional
`category`. Returns a plain array. The server decides what is shown: no mobile numbers, owner shown as a role
label.

```json
{ "vehicleNumber": "MH12AB1234", "vehicleType": "CAR", "category": "RESIDENT", "make": "Hyundai", "model": "Creta",
  "color": "White", "ownerLabel": "Resident · A-1204", "flat": { "...flatRef" }, "slot": { "...slotRef" },
  "permit": { "...permitRef" }, "registrationStatus": "APPROVED", "insideNow": true, "activeSessionId": "pss_1001" }
```

### G3 slots

`GET /parking/slots?areaId=pa_gw_v1` →
`[ { "id", "number", "area": {..}, "vehicleTypes": ["CAR"], "usage": "VISITOR", "status": "OCCUPIED", "occupiedBy": "MH14XY4321" } ]`.
Slot `status`: `AVAILABLE`, `OCCUPIED`, `RESERVED`, `BLOCKED`.

### G4 verification

Body: `{ "vehicleNumber": "MH 12 AB 1234", "purpose": "ENTRY" }`.

```json
{ "verificationId": "vrf_7001", "vehicleNumber": "MH12AB1234", "vehicleType": "CAR", "decision": "ALLOWED",
  "category": "RESIDENT", "summary": "Registered resident vehicle · A-1204", "vehicle": { "...vehicleRef" },
  "flat": { "...flatRef" }, "permit": { "...permitRef" }, "slot": { "...slotRef" }, "validUntil": null,
  "visitor": null, "parkingRequestId": null, "activeSession": null, "paidParkingOffered": false, "rates": [],
  "reasons": [], "warnings": [], "expiresAt": "..." }
```

`decision`: `ALLOWED` (guard may confirm entry), `ALREADY_INSIDE` (`activeSession` set; offer exit),
`NEEDS_VISITOR_APPROVAL` (visitor known but not approved: use the visitor approval flow), `NOT_REGISTERED` (unknown
number), `DENIED` (`reasons[]` say why: registration pending/rejected/suspended, permit expired/revoked, no capacity,
reserved area, wrong gate). `paidParkingOffered` + `rates[]` let the guard start a paid session instead.
`visitor`: `{ "visitorId", "name", "status", "flat" }` when the number matches a visitor record.

### G5 entry

Body: `{ "verificationId", "vehicleNumber", "entryType": "<category>", "visitorId", "parkingRequestId", "rateId",
"slotId" }` + `Idempotency-Key`. Returns `201` session. Errors: `409 SESSION_ALREADY_ACTIVE`,
`409 VERIFICATION_EXPIRED` (expired or already used), `403 ENTRY_NOT_AUTHORIZED`, `409 PARKING_UNAVAILABLE`,
`403 GUARD_OFF_DUTY`, `403 PERMISSION_DENIED`. When the session links an approved visitor who is not yet inside, the
server also records the visitor's check-in (one gate event, no duplicate visitor).

### G6 payment, G7 exit

G6 body: `{ "quoteId", "method": "CASH" | "UPI_AT_GATE" | "CARD_AT_GATE", "reference" }` + `Idempotency-Key` →
`201` payment with receipt. The server checks the quote belongs to the session, is unexpired and matches the
outstanding amount (`409 QUOTE_EXPIRED`). After payment the vehicle may exit until `charges.paidUntil`.

G7 body: `{}` + `Idempotency-Key` → completed session with server `exitAt`. Errors: `409 SESSION_ALREADY_CLOSED`,
`409 PAYMENT_PENDING` (charges outstanding). Closing a visitor session also records the linked visitor's exit when
they are still inside.

## 4. Error codes used by the app

| Code | HTTP | Shown as |
| --- | --- | --- |
| `SOCIETY_ACCESS_DENIED` (exists) | 403 | Access denied screen |
| `GUARD_OFF_DUTY` (exists) | 403 | "Start your shift…" |
| `PERMISSION_DENIED` | 403 | Permission-denied screen |
| `VEHICLE_ALREADY_REGISTERED` | 409 | Field error on the registration number |
| `VEHICLE_LIMIT_REACHED` | 422 | Form error |
| `REQUEST_ALREADY_PENDING` | 409 | Snackbar |
| `PARKING_UNAVAILABLE` | 409 | Availability failure card on the visitor parking form |
| `SESSION_ALREADY_ACTIVE` | 409 | "Already inside" result; entry button disabled |
| `VERIFICATION_EXPIRED` | 409 | "Verify again" banner |
| `ENTRY_NOT_AUTHORIZED` | 403 | Denied result |
| `PAYMENT_PENDING` | 409 | Charges card on the exit screen |
| `QUOTE_EXPIRED` | 409 | "Refresh charge" |
| `SESSION_ALREADY_CLOSED` | 409 | Session reloaded as completed |

## 5. Security requirements for the backend implementation

1. Never trust client amounts: quotes, totals and payment amounts are computed and validated server-side.
2. Never mark a payment `PAID` without a server-side record (guard cash/UPI at gate) or a verified provider callback.
   The app collects no card data and has no online checkout.
3. A vehicle number alone never authorises entry: `POST /parking/sessions` requires a fresh verification id from the
   same guard and society.
4. Residents cannot read other flats' vehicles, sessions or payments; guards' search results hide personal contact
   data.
5. All parking data is filtered by the society context; reject cross-society ids.
6. Audit every entry, exit, payment, approval and permit change (the existing `audit` module).
