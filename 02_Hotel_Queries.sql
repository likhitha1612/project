-- Hotel SQL Part A: Query solutions (based ONLY on PDF text)

-- 1. For every user, get user_id and last booked room_no
SELECT user_id,
       (SELECT room_no FROM bookings b 
        WHERE b.user_id = u.user_id 
        ORDER BY booking_date DESC LIMIT 1) AS last_room
FROM users u;

-- 2. Booking_id + total billing amount for bookings created in Nov 2021
SELECT bc.booking_id,
       SUM(bc.item_quantity * i.item_rate) AS total_bill
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
JOIN bookings b ON b.booking_id = bc.booking_id
WHERE DATE_PART('year', b.booking_date)=2021
  AND DATE_PART('month', b.booking_date)=11
GROUP BY bc.booking_id;

-- 3. Bills in Oct 2021 with bill amount >1000
SELECT bc.bill_id,
       SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i ON i.item_id = bc.item_id
WHERE DATE_PART('year', bc.bill_date)=2021
  AND DATE_PART('month', bc.bill_date)=10
GROUP BY bc.bill_id
HAVING SUM(bc.item_quantity * i.item_rate)>1000;

-- 4. Most + least ordered item each month 2021
WITH c AS (
  SELECT item_id,
         DATE_TRUNC('month', bill_date) AS month,
         SUM(item_quantity) AS qty
  FROM booking_commercials
  WHERE DATE_PART('year', bill_date)=2021
  GROUP BY item_id, month
),
r AS (
  SELECT *, 
         RANK() OVER (PARTITION BY month ORDER BY qty DESC) AS most_r,
         RANK() OVER (PARTITION BY month ORDER BY qty ASC) AS least_r
  FROM c
)
SELECT * FROM r WHERE most_r=1 OR least_r=1;

-- 5. Customers with second‑highest bill each month 2021
WITH bt AS (
  SELECT bill_id, 
         DATE_TRUNC('month', bill_date) AS month,
         SUM(item_quantity * item_rate) AS bill_total,
         b.user_id
  FROM booking_commercials bc
  JOIN items i ON bc.item_id=i.item_id
  JOIN bookings b ON b.booking_id=bc.booking_id
  WHERE DATE_PART('year', bill_date)=2021
  GROUP BY bill_id, month, b.user_id
),
r AS (
  SELECT *, 
         DENSE_RANK() OVER (PARTITION BY month ORDER BY bill_total DESC) AS rk
  FROM bt
)
SELECT * FROM r WHERE rk=2;
