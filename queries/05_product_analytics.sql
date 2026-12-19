-- Topic: Product and business analytics questions (the ones asked at Google/Microsoft/Amazon-style interviews)

-- Q1: Day-1 retention: fraction of players who logged in the day after their first login. (Pattern: LeetCode 550)
WITH first AS (SELECT player_id, MIN(event_date) AS first_date FROM activity GROUP BY player_id)
SELECT ROUND(1.0 * COUNT(a.player_id) / COUNT(f.player_id), 2) AS day1_retention
FROM first f LEFT JOIN activity a ON a.player_id = f.player_id AND a.event_date = date(f.first_date, '+1 day');

-- Q2: Days between each customer's first and second order (repeat-purchase speed).
WITH o AS (SELECT customer_id, order_date, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date, id) AS rn FROM orders)
SELECT a.customer_id, a.order_date AS first_order, b.order_date AS second_order,
       CAST(julianday(b.order_date) - julianday(a.order_date) AS INT) AS days_to_second_order
FROM o a JOIN o b ON a.customer_id = b.customer_id AND a.rn = 1 AND b.rn = 2
ORDER BY days_to_second_order;

-- Q3: New vs returning customers per month.
WITH f AS (SELECT customer_id, MIN(strftime('%Y-%m', order_date)) AS first_month FROM orders GROUP BY 1)
SELECT strftime('%Y-%m', o.order_date) AS month,
       COUNT(DISTINCT CASE WHEN strftime('%Y-%m', o.order_date) = f.first_month THEN o.customer_id END) AS new_customers,
       COUNT(DISTINCT CASE WHEN strftime('%Y-%m', o.order_date) > f.first_month THEN o.customer_id END) AS returning_customers
FROM orders o JOIN f USING (customer_id) GROUP BY 1 ORDER BY 1;

-- Q4: Rolling 7-day active users for each login date.
WITH d AS (SELECT DISTINCT login_date FROM logins)
SELECT d.login_date,
       (SELECT COUNT(DISTINCT user_id) FROM logins l
        WHERE l.login_date BETWEEN date(d.login_date, '-6 days') AND d.login_date) AS active_users_7d
FROM d ORDER BY d.login_date;

-- Q5: Pareto analysis: which customers make up the first 80% of revenue?
WITH t AS (SELECT customer_id, SUM(amount) AS rev FROM orders GROUP BY 1),
c AS (
  SELECT customer_id, rev, SUM(rev) OVER (ORDER BY rev DESC, customer_id) AS cum_rev, SUM(rev) OVER () AS total FROM t
)
SELECT customer_id, rev, ROUND(100.0 * cum_rev / total, 1) AS cumulative_pct,
       CASE WHEN 100.0 * (cum_rev - rev) / total < 80 THEN 'drives first 80%' ELSE 'long tail' END AS bucket
FROM c ORDER BY rev DESC;

-- Q6: Cohort retention table: customers grouped by first-order month, active in month 0, 1, 2 after.
WITH f AS (SELECT customer_id, strftime('%Y-%m', MIN(order_date)) AS cohort FROM orders GROUP BY 1),
a AS (
  SELECT DISTINCT o.customer_id, f.cohort,
         (CAST(strftime('%Y', o.order_date) AS INT) - CAST(substr(f.cohort, 1, 4) AS INT)) * 12
         + CAST(strftime('%m', o.order_date) AS INT) - CAST(substr(f.cohort, 6, 2) AS INT) AS month_n
  FROM orders o JOIN f USING (customer_id)
)
SELECT cohort,
       COUNT(DISTINCT CASE WHEN month_n = 0 THEN customer_id END) AS m0,
       COUNT(DISTINCT CASE WHEN month_n = 1 THEN customer_id END) AS m1,
       COUNT(DISTINCT CASE WHEN month_n = 2 THEN customer_id END) AS m2
FROM a GROUP BY cohort ORDER BY cohort;
