# Part 1 - Product understanding

## Product brief

Shady Meadows B&B is a small accommodation website. Public visitors can see rooms, select check-in and check-out dates, begin a reservation, and send an enquiry. The owner uses a protected admin area to maintain the room catalogue and handle guest messages; the available navigation also advertises reporting and branding functions. The product is a booking funnel: misleading availability or a failed booking path has a direct revenue and guest-trust impact.

### Users and goals

| User | Main goals | Relevant journeys |
|---|---|---|
| Prospective guest | Discover a suitable room, understand price/features/accessibility, check dates, and make a booking | Homepage -> choose dates -> view available rooms -> book a room -> supply guest details -> receive confirmation |
| Guest with a question | Find contact details and send a pre-stay or post-stay enquiry | Homepage -> contact section -> submit name, email, phone, subject and message -> owner reads/replies |
| B&B owner / administrator | Keep sellable inventory accurate and respond to guests | Admin login -> rooms: create/delete room and set type, accessibility, price and features -> messages: view/delete enquiries; reporting and branding are exposed through the admin navigation |
| Operations / support staff (assumed delegated admin) | Monitor occupancy and resolve an enquiry quickly | Admin login -> report/messages -> inspect booking or message context -> take the appropriate follow-up action |

### Core flows

1. **Browse and book** - A visitor lands on the B&B page, reviews room cards (type, image, description, features and nightly price), chooses dates, checks availability, follows a room-specific booking link, enters reservation details and expects a confirmation.
2. **Contact the owner** - A visitor locates address/phone/email or completes the contact form. The message should be validated, acknowledged to the guest and become visible in the admin message queue.
3. **Manage rooms** - An owner authenticates, views rooms and adds/removes room inventory. A change should correctly propagate to the public inventory and future availability calculations.
4. **Manage bookings and messages** - The intended admin navigation includes a report and messages. The owner should be able to see booking demand/occupancy and process each message without losing context or accidentally deleting it.

### Top risks (ranked)

| Rank | Risk | Why it matters |
|---:|---|---|
| 1 | Invalid or overlapping booking dates lead to a reservation | A guest may pay for an impossible stay; this creates refunds, overbooking and immediate loss of trust. |
| 2 | Availability differs from actual room inventory or booking state | Hiding sellable rooms loses revenue; showing unavailable rooms creates an operational incident. |
| 3 | Admin inventory changes are wrong, unauthorised or not reflected publicly | The owner cannot reliably sell rooms or price them correctly. |
| 4 | Reservation completion or confirmation fails/duplicates | This is the conversion point; a duplicate or missing confirmation can cause charge/support disputes. |
| 5 | Guest messages are lost, inaccessible or accidentally deleted | Enquiries and special requirements (e.g., accessibility) can be missed, harming service and conversion. |

### Assumptions

- Prices shown are per night in GBP, and dates are property-local calendar dates.
- A room becomes available on its checkout date; a stay requires checkout to be strictly after check-in.
- Only authenticated staff use the admin functions; roles/permissions are not visible in the tested UI.
- The public room list should represent all currently bookable inventory, not merely a stale or filtered subset.
- The report is intended to support booking/occupancy management, although its exact scope was not reached because the admin navigation did not expand in the tested viewport.

### Questions for the product owner

1. What are the precise availability and same-day checkout rules, including timezone and minimum/maximum stay?
2. Which fields are mandatory in a reservation and contact message, and what confirmation should the guest receive?
3. Is payment taken online? If so, when is a booking considered confirmed versus held/pending?
4. Should all active rooms returned by the room service appear publicly, or are there publication/availability states not exposed to guests?
5. Who can create, edit or delete rooms and messages, and is deletion reversible/audited?
6. What data must reporting show (occupancy, revenue, arrivals, cancellations), and what is its refresh expectation?
7. What accessibility standard and supported browsers/devices are required?

## Test environment and scope

- Date tested: 6 December 2026 (IST)
- OS: Windows 10 x64; browser: ChatGPT in-app Chromium browser
- Product build shown in footer: `restful-booker-platform v2.2`
- Used: public homepage, room/availability UI and authenticated admin rooms/messages surfaces. The provided administrator account was used only for inspection; no rooms, bookings or messages were created, changed or deleted.
