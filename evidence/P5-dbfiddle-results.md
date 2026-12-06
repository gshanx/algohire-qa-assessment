# Part 5 dbfiddle.uk evidence

Executed in PostgreSQL 17.10 on dbfiddle.uk on 6 December 2026 IST.

- Q1 returned 7 rooms. Rooms 5 and 7 correctly displayed zero confirmed bookings and zero confirmed booked value.
- Q2 returned guest IDs 1, 2 and 6, each with two bookings.
- Q3 returned room IDs 2, 3, 4, 5 and 7 as free for the complete requested interval.
- Q4 returned March-night totals by room ID: 1=7, 2=3, 3=0, 4=3, 5=0, 6=1, 7=0.
- The combined audit returned 18 rows. It identified: duplicate room number (2), invalid room price (2), duplicate guest contact (2), invalid email (1), invalid booking date range (2), orphan booking room/guest references (2), invalid status (1), price mismatch (1), overlap (1), duplicate captured payment (1), overpayment (1), orphan payment (1), and orphan message (1).
