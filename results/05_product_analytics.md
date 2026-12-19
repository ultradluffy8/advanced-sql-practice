# 05_product_analytics

## Q1: Day-1 retention: fraction of players who logged in the day after their first login. (Pattern: LeetCode 550)
```sql
-- Topic: Product and business analytics questions (the ones asked at Google/Microsoft/Amazon-style interviews)

-- Q1: Day-1 retention: fraction of players who logged in the day after their first login. (Pattern: LeetCode 550)
WITH first AS (SELECT player_id, MIN(event_date) AS first_date FROM activity GROUP BY player_id)
SELECT ROUND(1.0 * COUNT(a.player_id) / COUNT(f.player_id), 2) AS day1_retention
FROM first f LEFT JOIN activity a ON a.player_id = f.player_id AND a.event_date = date(f.first_date, '+1 day');
```
|   day1_retention |
|-----------------:|
|              0.5 |

## Q2: Days between each customer's first and second order (repeat-purchase speed).
```sql
-- Q2: Days between each customer's first and second order (repeat-purchase speed).
WITH o AS (SELECT customer_id, order_date, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date, id) AS rn FROM orders)
SELECT a.customer_id, a.order_date AS first_order, b.order_date AS second_order,
       CAST(julianday(b.order_date) - julianday(a.order_date) AS INT) AS days_to_second_order
FROM o a JOIN o b ON a.customer_id = b.customer_id AND a.rn = 1 AND b.rn = 2
ORDER BY days_to_second_order;
```
|   customer_id | first_order   | second_order   |   days_to_second_order |
|--------------:|:--------------|:---------------|-----------------------:|
|             4 | 2024-03-01    | 2024-03-05     |                      4 |
|             2 | 2024-01-25    | 2024-02-02     |                      8 |
|             5 | 2024-03-20    | 2024-04-10     |                     21 |
|             1 | 2024-01-10    | 2024-02-14     |                     35 |
|             3 | 2024-02-15    | 2024-04-02     |                     47 |

## Q3: New vs returning customers per month.
```sql
-- Q3: New vs returning customers per month.
WITH f AS (SELECT customer_id, MIN(strftime('%Y-%m', order_date)) AS first_month FROM orders GROUP BY 1)
SELECT strftime('%Y-%m', o.order_date) AS month,
       COUNT(DISTINCT CASE WHEN strftime('%Y-%m', o.order_date) = f.first_month THEN o.customer_id END) AS new_customers,
       COUNT(DISTINCT CASE WHEN strftime('%Y-%m', o.order_date) > f.first_month THEN o.customer_id END) AS returning_customers
FROM orders o JOIN f USING (customer_id) GROUP BY 1 ORDER BY 1;
```
| month   |   new_customers |   returning_customers |
|:--------|----------------:|----------------------:|
| 2024-01 |               2 |                     0 |
| 2024-02 |               1 |                     2 |
| 2024-03 |               2 |                     2 |
| 2024-04 |               0 |                     2 |

## Q4: Rolling 7-day active users for each login date.
```sql
-- Q4: Rolling 7-day active users for each login date.
WITH d AS (SELECT DISTINCT login_date FROM logins)
SELECT d.login_date,
       (SELECT COUNT(DISTINCT user_id) FROM logins l
        WHERE l.login_date BETWEEN date(d.login_date, '-6 days') AND d.login_date) AS active_users_7d
FROM d ORDER BY d.login_date;
```
| login_date   |   active_users_7d |
|:-------------|------------------:|
| 2024-05-01   |                 2 |
| 2024-05-02   |                 3 |
| 2024-05-03   |                 3 |
| 2024-05-04   |                 3 |
| 2024-05-05   |                 3 |
| 2024-05-06   |                 3 |
| 2024-05-07   |                 3 |

## Q5: Pareto analysis: which customers make up the first 80% of revenue?
```sql
-- Q5: Pareto analysis: which customers make up the first 80% of revenue?
WITH t AS (SELECT customer_id, SUM(amount) AS rev FROM orders GROUP BY 1),
c AS (
  SELECT customer_id, rev, SUM(rev) OVER (ORDER BY rev DESC, customer_id) AS cum_rev, SUM(rev) OVER () AS total FROM t
)
SELECT customer_id, rev, ROUND(100.0 * cum_rev / total, 1) AS cumulative_pct,
       CASE WHEN 100.0 * (cum_rev - rev) / total < 80 THEN 'drives first 80%' ELSE 'long tail' END AS bucket
FROM c ORDER BY rev DESC;
```
|   customer_id |   rev |   cumulative_pct | bucket           |
|--------------:|------:|-----------------:|:-----------------|
|             3 |  1900 |             32.2 | drives first 80% |
|             1 |  1400 |             55.9 | drives first 80% |
|             2 |  1300 |             78   | drives first 80% |
|             5 |   900 |             93.2 | drives first 80% |
|             4 |   400 |            100   | long tail        |

## Q6: Cohort retention table: customers grouped by first-order month, active in month 0, 1, 2 after.
```sql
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
```
| cohort   |   m0 |   m1 |   m2 |
|:---------|-----:|-----:|-----:|
| 2024-01  |    2 |    2 |    2 |
| 2024-02  |    1 |    0 |    1 |
| 2024-03  |    2 |    1 |    0 |
