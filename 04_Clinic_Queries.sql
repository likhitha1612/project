-- Clinic Part B: Query solutions (based ONLY on PDF)

-- 1. Revenue per sales channel for a given year :2021
SELECT sales_channel, SUM(amount) AS revenue
FROM clinic_sales
WHERE DATE_PART('year', datetime)=2021
GROUP BY sales_channel;

-- 2. Top 10 valuable customers
SELECT uid, SUM(amount) AS total_spent
FROM clinic_sales
WHERE DATE_PART('year', datetime)=2021
GROUP BY uid
ORDER BY total_spent DESC
LIMIT 10;

-- 3. Month‑wise revenue, expense, profit, status
WITH rev AS (
  SELECT DATE_TRUNC('month', datetime) AS month, SUM(amount) AS revenue
  FROM clinic_sales
  WHERE DATE_PART('year', datetime)=2021
  GROUP BY month
),
exp AS (
  SELECT DATE_TRUNC('month', datetime) AS month, SUM(amount) AS expense
  FROM expenses
  WHERE DATE_PART('year', datetime)=2021
  GROUP BY month
)
SELECT COALESCE(rev.month, exp.month) AS month,
       COALESCE(revenue,0) AS revenue,
       COALESCE(expense,0) AS expense,
       COALESCE(revenue,0)-COALESCE(expense,0) AS profit,
       CASE WHEN COALESCE(revenue,0)>COALESCE(expense,0) THEN 'profitable'
            ELSE 'not-profitable' END AS status
FROM rev FULL OUTER JOIN exp USING(month)
ORDER BY month;

-- 4. Most profitable clinic per city for a given month
-- (Month must be specified by user; example: 2021-05)
WITH p AS (
  SELECT c.city, c.cid,
         SUM(s.amount) -
         COALESCE((SELECT SUM(amount) FROM expenses e 
                   WHERE e.cid=c.cid 
                     AND DATE_TRUNC('month',e.datetime)=DATE_TRUNC('month',s.datetime)),0) AS profit,
         DATE_TRUNC('month', s.datetime) AS month
  FROM clinics c
  JOIN clinic_sales s ON s.cid=c.cid
  GROUP BY c.city,c.cid,month
)
SELECT * FROM (
  SELECT *, 
         ROW_NUMBER() OVER (PARTITION BY city, month ORDER BY profit DESC) AS rk
  FROM p
)t WHERE rk=1;

-- 5. Second least profitable clinic per state for a given month
WITH p AS (
  SELECT c.state, c.cid,
         SUM(s.amount) -
         COALESCE((SELECT SUM(amount) FROM expenses e 
                   WHERE e.cid=c.cid 
                     AND DATE_TRUNC('month',e.datetime)=DATE_TRUNC('month',s.datetime)),0) AS profit,
         DATE_TRUNC('month', s.datetime) AS month
  FROM clinics c
  JOIN clinic_sales s ON s.cid=c.cid
  GROUP_BY c.state,c.cid,month
)
SELECT * FROM (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY state, month ORDER BY profit ASC) AS rk
  FROM p
)t WHERE rk=2;
