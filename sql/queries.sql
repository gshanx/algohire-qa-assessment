-- Part 5 - PostgreSQL 17 queries, run on dbfiddle.uk on 2026-12-06.
-- The assessment's CREATE TABLE and INSERT statements must be run first.

-- Q1. Every room, its confirmed-booking count and confirmed booked value; COALESCE preserves rooms with no bookings.
SELECT r.id, r.room_number, r.room_type,
       COUNT(b.id) FILTER (WHERE lower(b.status) = 'confirmed') AS confirmed_bookings,
       COALESCE(SUM(b.totalprice) FILTER (WHERE lower(b.status) = 'confirmed'), 0) AS confirmed_booked_value
FROM rooms r
LEFT JOIN bookings b ON b.room_id = r.id
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;

-- Q2. Guests with more than one booking, using GROUP BY and HAVING as required.
SELECT g.id, g.firstname, g.lastname, COUNT(b.id) AS booking_count
FROM guests g JOIN bookings b ON b.guest_id = g.id
GROUP BY g.id, g.firstname, g.lastname
HAVING COUNT(b.id) > 1
ORDER BY g.id;

-- Q3. Rooms free for every night [2026-03-12, 2026-03-14); checkout on 14th frees the room that morning.
SELECT r.id, r.room_number, r.room_type
FROM rooms r
WHERE NOT EXISTS (
  SELECT 1 FROM bookings b
  WHERE b.room_id = r.id
    AND lower(b.status) = 'confirmed'
    AND b.checkin < DATE '2026-03-14'
    AND b.checkout > DATE '2026-03-12'
)
ORDER BY r.id;

-- Q4. Nights in March 2026, clipped to month boundaries; invalid/non-positive stays contribute zero nights.
SELECT r.id, r.room_number,
       COALESCE(SUM(GREATEST(0, LEAST(b.checkout, DATE '2026-04-01') - GREATEST(b.checkin, DATE '2026-03-01')))
                FILTER (WHERE lower(b.status) = 'confirmed'), 0) AS march_nights
FROM rooms r LEFT JOIN bookings b ON b.room_id = r.id
GROUP BY r.id, r.room_number
ORDER BY r.id;

-- Audit 1. Duplicate room number: output rooms 1 and 6. Prevent with UNIQUE(room_number).
SELECT id, room_number FROM rooms WHERE room_number IN (SELECT room_number FROM rooms GROUP BY room_number HAVING COUNT(*) > 1);
-- Audit 2. Missing/non-positive price: output rooms 5 and 7. Prevent with CHECK(price_per_night > 0) and NOT NULL.
SELECT id, price_per_night FROM rooms WHERE price_per_night IS NULL OR price_per_night <= 0;
-- Audit 3. Invalid email: output guest 5. Prevent with CHECK(email ~ '^[^@[:space:]]+@[^@[:space:]]+\\.[^@[:space:]]+$').
SELECT id, email FROM guests WHERE email !~ '^[^@[:space:]]+@[^@[:space:]]+\\.[^@[:space:]]+$';
-- Audit 4. Duplicate guest contact: output guests 1 and 4. Prevent with UNIQUE INDEX on lower(email) (or a deduplication workflow).
SELECT id, lower(email) AS normalized_email, phone FROM guests WHERE (lower(email), phone) IN (SELECT lower(email), phone FROM guests WHERE phone IS NOT NULL GROUP BY lower(email), phone HAVING COUNT(*) > 1);
-- Audit 5. Invalid date range: output bookings 3 and 4. Prevent with CHECK(checkout > checkin).
SELECT id, checkin, checkout FROM bookings WHERE checkout <= checkin;
-- Audit 6. Orphan booking references: output booking 6 room_id 9 and booking 7 guest_id 42. Prevent with foreign keys.
SELECT b.id, b.room_id, b.guest_id FROM bookings b LEFT JOIN rooms r ON r.id=b.room_id LEFT JOIN guests g ON g.id=b.guest_id WHERE r.id IS NULL OR g.id IS NULL;
-- Audit 7. Non-canonical status: output booking 8. Prevent with CHECK(status IN ('confirmed','cancelled')) or an enum.
SELECT id, status FROM bookings WHERE status NOT IN ('confirmed','cancelled');
-- Audit 8. Price mismatch: output booking 8. Prevent with server-side total calculation, not a mutable client total.
SELECT b.id, b.totalprice AS stored_total, (b.checkout-b.checkin)*r.price_per_night AS expected_total FROM bookings b JOIN rooms r ON r.id=b.room_id WHERE b.checkout>b.checkin AND r.price_per_night IS NOT NULL AND b.totalprice <> (b.checkout-b.checkin)*r.price_per_night;
-- Audit 9. Double-booking: output bookings 1 and 2. Prevent with PostgreSQL daterange exclusion constraint per room.
SELECT b1.id AS booking_a, b2.id AS booking_b, b1.room_id FROM bookings b1 JOIN bookings b2 ON b1.room_id=b2.room_id AND b1.id<b2.id AND b1.checkin<b2.checkout AND b1.checkout>b2.checkin AND b1.checkout>b1.checkin AND b2.checkout>b2.checkin AND lower(b1.status)='confirmed' AND lower(b2.status)='confirmed';
-- Audit 10. Orphan payment and duplicate captured payment: output payment 7 and payments 2/3. Prevent with payment FK and idempotency key/unique transaction reference.
SELECT p.id, p.booking_id FROM payments p LEFT JOIN bookings b ON b.id=p.booking_id WHERE b.id IS NULL;
SELECT booking_id, amount, kind, paid_at, COUNT(*) FROM payments WHERE status='captured' GROUP BY booking_id, amount, kind, paid_at HAVING COUNT(*)>1;
-- Audit 11. Overpayment: output payment 5. Prevent with an authorised/captured-payment aggregate check in payment service.
SELECT p.id, p.amount AS paid_amount, b.totalprice FROM payments p JOIN bookings b ON b.id=p.booking_id WHERE p.status='captured' AND p.amount>b.totalprice;
-- Audit 12. Orphan message: output message 3. Prevent with FOREIGN KEY (guest_id) REFERENCES guests(id).
SELECT m.id, m.guest_id FROM messages m LEFT JOIN guests g ON g.id=m.guest_id WHERE g.id IS NULL;
