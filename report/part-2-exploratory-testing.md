# Part 2 - Exploratory testing

## Scope and evidence note

The three charters below are structured as 45-minute sessions for the assessment. This first pass recorded the confirmed outcomes below, without submitting a booking, contact message, room change or deletion to the shared environment. Therefore, a later full run should extend each session to the full timebox and attach screenshots/HAR exports before final submission. Evidence captured so far is retained under `evidence/`.

Environment: Windows 10 x64, ChatGPT in-app Chromium browser, 6 December 2026 IST. The public site footer displayed `restful-booker-platform v2.2`.

## Session P2-S1 - Guest booking and availability

**Charter (45 min):** Explore the guest date-selection and room-selection journey to determine whether the site prevents impossible stays and gives a trustworthy path into booking.

**Heuristics:** state-based and boundary-value thinking; SFDPOT (Structure, Function, Data, Platform, Operations, Time).

### What I tried

- Reviewed the default availability state and the room-card content.
- Entered check-in `12/12/2026` and an earlier checkout `11/12/2026`.
- Activated **Check Availability** and inspected the generated room booking links.
- Reviewed card headings, image alternative text, features and prices.

### Observed results and surprises

- The page retained the inverted range and produced booking links such as `/reservation/1?checkin=2026-12-12&checkout=2026-12-11` and `/reservation/2?...`. No error message or disabled booking action appeared. This is a confirmed functional defect: the invalid state is allowed to advance into the reservation journey.
- The page showed two room cards: Single (room 101) and Double (room 102). The Double card's image alternative text was also **“Single Room”**, so a screen-reader user receives incorrect room information.
- Opening/typing in the date fields left the calendar dialog visible while the invalid booking links remained available. The interaction does not make the invalid-date state obvious or recoverable.

### Questions and bugs raised

| ID | Finding/question | Impact | Status |
|---|---|---|---|
| P2-B01 | Checkout before check-in is accepted and propagated into booking URLs. | High: invalid stays can enter the booking flow, risking failed/incorrect reservations. | Confirmed |
| P2-B02 | Double-room image has alternative text “Single Room”. | Medium accessibility/content defect; users of assistive technology may choose the wrong room. | Confirmed |
| P2-Q01 | Does the reservation endpoint independently reject inverse, same-day, past and excessively long date ranges? | Server-side validation is required even after a UI fix. | Open |

### Coverage and deliberate omissions

Covered: public homepage, room metadata, date controls and pre-reservation links. Skipped: completing a booking/payment-like action, duplicate-submit handling, confirmation email, all date boundaries and responsive layouts. These were deliberately avoided because the environment is shared and a submitted reservation would create external state.

## Session P2-S2 - Admin inventory and message workflow

**Charter (45 min):** Explore authentication, discoverability and safe management of rooms and messages from the owner perspective.

**Heuristics:** CRUD tour, claims tour and accessibility-focused exploration.

### What I tried

- Logged in with the supplied administrator credentials and inspected the rooms and messages surfaces.
- Reviewed the add-room form: room number, type, accessibility, price and selectable features.
- Inspected existing room rows and the delete affordance without activating it.
- Activated **Toggle navigation** on the admin view and observed whether hidden navigation links became available.

### Observed results and surprises

- Admin rooms displayed rooms 101, 102 and 103; room creation controls and a deletion icon appeared for each row.
- The deletion affordance is exposed as an unnamed icon (``), not a button with an accessible name. A keyboard/screen-reader user cannot determine which action it performs or which room it applies to.
- In the tested viewport, activating **Toggle navigation** did not expose the Rooms, Report, Branding, Messages, Front Page or Logout links. The DOM contained these links but they remained non-visible after activation. This blocks navigation to booking report/message management on small/narrow layouts.
- The messages screen contained two message rows, but the displayed rows expose only sender/subject plus an unnamed delete icon; no visible preview, date or confirm/recovery mechanism was observed.

### Questions and bugs raised

| ID | Finding/question | Impact | Status |
|---|---|---|---|
| P2-B03 | Admin navigation toggle does not reveal the hidden nav links in the tested viewport. | High for admin usability: reporting, messages and logout may be unreachable on narrow screens. | Confirmed in tested environment |
| P2-B04 | Room/message deletion controls are unnamed icon-only controls. | Medium accessibility and safety risk; accidental destructive action is harder to avoid. | Confirmed |
| P2-Q02 | Is delete immediate, confirmed, soft-deleted and/or auditable? | Determines data-loss severity and needed regression coverage. | Open |
| P2-Q03 | Are room number, price and feature combinations validated server-side and does a room change immediately update public availability? | Critical public/admin integration rule. | Open |

### Coverage and deliberate omissions

Covered: admin login, existing room list, room-form fields, message list, navigation behaviour and accessible names. Skipped: create/edit/delete mutation, report content and branding updates. No destructive or externally visible mutation was made in the shared environment.

## Session P2-S3 - UI/API consistency for room inventory

**Charter (45 min):** Compare public room content with the website's room API and identify discrepancies that could mislead guests.

**Heuristics:** consistency/oracle-based testing, data tour and state comparison.

### What I tried

- Captured the public UI room cards after the page loaded.
- Captured the room-service response: `GET https://automationintesting.online/api/room` returned HTTP 200.
- Compared room count and fields visible to a guest with the API payload.
- Reviewed the separate Restful-booker API documentation to understand the assessment's API surface; it documents auth, booking CRUD and health-check endpoints. That API is a different service from the B&B room endpoint above.

### Observed results and surprises

- The room API returned three rooms: 101 Single (£100), 102 Double (£150) and 103 Suite (£225). The public UI rendered only the first two cards in the tested state. The raw response is in `evidence/P2-API-ROOM-001-response.json`.
- The admin list also displayed all three rooms, reinforcing that room 103 exists in the product inventory.
- No visible explanation identified room 103 as unpublished, unavailable or excluded. The UI/API comparison therefore raises a confirmed presentation discrepancy; the business rule behind it still needs product-owner confirmation.

### Questions and bugs raised

| ID | Finding/question | Impact | Status |
|---|---|---|---|
| P2-B05 | Public room list omits API/admin room 103 (Suite) without explanation. | High revenue/discovery risk if a sellable room cannot be found or booked. | Confirmed discrepancy; publication rule pending |
| P2-Q04 | Is the room endpoint intended to return only public, bookable rooms? If yes, why is Suite omitted by the UI? | Needed to decide whether this is a defect or an undocumented eligibility rule. | Open |
| P2-Q05 | Which endpoint calculates availability, and does it receive the invalid inverse date range accepted by the UI? | Needed for root cause and API-level regression tests. | Open |

### Coverage and deliberate omissions

Covered: public room cards, admin room inventory and a low-volume read-only API comparison. Skipped: browser-network HAR export, authenticated write endpoints and API mutation/replay. The browser environment did not expose a HAR/Network panel; the documented GET response is retained as reproducible request/response evidence. A final assessment run should capture the browser request in DevTools Network and compare its headers/response directly.

## Initial prioritisation

1. **P2-B01** - fix server and UI validation for date order before reservation.
2. **P2-B05** - establish the public-inventory rule and correct the missing Suite if it is sellable.
3. **P2-B03** - repair narrow-view admin navigation so key workflows remain reachable.
4. **P2-B04** - replace destructive icons with labelled buttons and a confirmation/recovery design.
5. **P2-B02** - correct image alternative text and add an accessibility check to room-card regression coverage.
