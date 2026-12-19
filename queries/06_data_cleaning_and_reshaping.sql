-- Topic: Pivoting, calendar-filling, string functions, CASE bucketing, de-duplication

-- Q1: Pivot: monthly spend as columns per customer (conditional aggregation).
SELECT customer_id,
       SUM(CASE WHEN strftime('%m', order_date) = '01' THEN amount ELSE 0 END) AS jan,
       SUM(CASE WHEN strftime('%m', order_date) = '02' THEN amount ELSE 0 END) AS feb,
       SUM(CASE WHEN strftime('%m', order_date) = '03' THEN amount ELSE 0 END) AS mar,
       SUM(CASE WHEN strftime('%m', order_date) = '04' THEN amount ELSE 0 END) AS apr
FROM orders GROUP BY customer_id ORDER BY customer_id;

-- Q2: Subscribers per email domain (string functions SUBSTR and INSTR).
SELECT substr(email, instr(email, '@') + 1) AS domain, COUNT(*) AS subscribers
FROM subscribers GROUP BY domain ORDER BY subscribers DESC;

-- Q3: Salary band distribution with CASE.
SELECT CASE WHEN salary < 70000 THEN '1) under 70k'
            WHEN salary < 100000 THEN '2) 70k-100k'
            ELSE '3) 100k+' END AS band,
       COUNT(*) AS employees
FROM employees GROUP BY band ORDER BY band;

-- Q4: Every customer x every month, with 0 where there was no spend (CROSS JOIN fills the grid).
WITH months(m) AS (VALUES ('2024-01'), ('2024-02'), ('2024-03'), ('2024-04'))
SELECT c.name, months.m AS month, COALESCE(SUM(o.amount), 0) AS spend
FROM customers c CROSS JOIN months
LEFT JOIN orders o ON o.customer_id = c.id AND strftime('%Y-%m', o.order_date) = months.m
GROUP BY c.id, months.m ORDER BY c.id, months.m;

-- Q5: Delete duplicate emails, keeping the lowest id. (Pattern: LeetCode 196)
DELETE FROM subscribers WHERE id NOT IN (SELECT MIN(id) FROM subscribers GROUP BY email);

-- Q6: Verify the de-duplication worked.
SELECT * FROM subscribers ORDER BY id;
