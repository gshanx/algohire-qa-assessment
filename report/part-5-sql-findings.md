# Part 5 - SQL data verification

## Execution

Ran the supplied schema, seed data and queries in **PostgreSQL 17.10** on `dbfiddle.uk` on 6 December 2026 IST. The reproducible queries, explanations and preventive constraints are in `sql/queries.sql`.

## Required-query results

- Confirmed booking count / value: room IDs 1-7 returned `2/17500`, `3/28000`, `1/3800`, `2/40500`, `0/0`, `1/4000`, `0/0` respectively.
- Guests with more than one booking: Rahul Verma (guest 1), Meera Nair (guest 2) and Daniel Joseph (guest 6), each with 2 bookings.
- Rooms free from 12 March to the morning of 14 March: room IDs 2, 3, 4, 5 and 7.
- March nights: room IDs 1-7 returned 7, 3, 0, 3, 0, 1 and 0 respectively. The query clips stays to March and ignores invalid/non-positive date ranges.

## Confirmed data problems

| Category | Evidence | Likely application cause | Prevention |
|---|---|---|---|
| Duplicate inventory | Rooms 1 and 6 both use room number 101 | Room-create flow lacks uniqueness validation | `UNIQUE(room_number)` |
| Invalid room prices | Room 5 is NULL; room 7 is 0 | Price is optional or accepts zero | `NOT NULL` and `CHECK(price_per_night > 0)` |
| Guest quality/duplication | Guest 5 email lacks `@`; guests 1/4 share normalised email and phone | Weak format validation and no deduplication | Email check; case-insensitive unique email/contact rule as business-approved |
| Invalid booking dates | Bookings 3 and 4 have checkout <= checkin | Date rule missing at UI/API/database layers | `CHECK(checkout > checkin)` |
| Broken booking references | Booking 6 room 9; booking 7 guest 42 | Missing foreign keys | FKs to rooms and guests |
| Status inconsistency | Booking 8 is `Confirmed`, rather than canonical `confirmed` | Free-text/case-sensitive status | Enum or status check |
| Incorrect price | Booking 8 stored 21,000; calculated 19,500 | Client or mutable total used | Calculate server-side from nights x price |
| Double-booking | Bookings 1 and 2 overlap in room 1 | Availability check non-atomic | `daterange` exclusion constraint for confirmed stays |
| Payment integrity | Payments 2/3 duplicate; payment 7 points to booking 15; payment 5 exceeds booking 8 by 4,000 | No payment idempotency, FK or amount reconciliation | FK, payment idempotency key and aggregate payment validation |
| Orphan message | Message 3 refers to guest 99 | Message flow accepts absent guest | `FOREIGN KEY (guest_id)` |

## From data to API

1. **Invalid date range:** Restful-booker accepted the equivalent inverse range (`2026-12-25` to `2026-12-20`) with HTTP 200 and generated booking 3838. This reproduces the class of SQL bookings 3/4. The test record was then deleted; DELETE returned 201 and the follow-up GET returned 404.
2. **Price integrity:** The API lets the caller supply `totalprice` independently of dates. It accepted a booking with total price 321 for two nights. The API has no room-price model, so it cannot calculate an authoritative expected price; this is a design limitation rather than a direct reproduction of booking 8’s arithmetic mismatch.

## Bug report: double-booking is permitted

**Title:** Confirmed stays overlap for room 101

**Environment:** PostgreSQL 17.10, supplied assessment dataset, dbfiddle.uk, 6 December 2026 IST.

**Severity:** Critical. **Priority:** P0. The defect can sell the same room to two guests for the same nights, leading to walk-outs, refunds and reputational damage.

**Evidence / steps:** Run Audit 9 in `sql/queries.sql`. It returns booking IDs 1 and 2 for room ID 1. Booking 1 occupies 10-14 March; booking 2 occupies 12-15 March. Their intersection is 12-14 March.

**Expected:** A confirmed booking must not overlap another confirmed booking for the same room. Checkout should remain non-inclusive so a guest may check in on another guest’s checkout date.

**Actual:** Both overlapping bookings are stored as confirmed.

**Recommendation:** Validate availability in one transaction and enforce it at database level with an exclusion constraint, for example `EXCLUDE USING gist (room_id WITH =, daterange(checkin, checkout, '[)') WITH &&) WHERE (lower(status) = 'confirmed')` after enabling `btree_gist`.
