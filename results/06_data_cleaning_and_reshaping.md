# 06_data_cleaning_and_reshaping

## Q1: Pivot: monthly spend as columns per customer (conditional aggregation).
```sql
-- Topic: Pivoting, calendar-filling, string functions, CASE bucketing, de-duplication

-- Q1: Pivot: monthly spend as columns per customer (conditional aggregation).
SELECT customer_id,
       SUM(CASE WHEN strftime('%m', order_date) = '01' THEN amount ELSE 0 END) AS jan,
       SUM(CASE WHEN strftime('%m', order_date) = '02' THEN amount ELSE 0 END) AS feb,
       SUM(CASE WHEN strftime('%m', order_date) = '03' THEN amount ELSE 0 END) AS mar,
       SUM(CASE WHEN strftime('%m', order_date) = '04' THEN amount ELSE 0 END) AS apr
FROM orders GROUP BY customer_id ORDER BY customer_id;
```
|   customer_id |   jan |   feb |   mar |   apr |
|--------------:|------:|------:|------:|------:|
|             1 |   500 |   300 |   600 |     0 |
|             2 |   700 |   200 |   400 |     0 |
|             3 |     0 |  1000 |     0 |   900 |
|             4 |     0 |     0 |   400 |     0 |
|             5 |     0 |     0 |   800 |   100 |

## Q2: Subscribers per email domain (string functions SUBSTR and INSTR).
```sql
-- Q2: Subscribers per email domain (string functions SUBSTR and INSTR).
SELECT substr(email, instr(email, '@') + 1) AS domain, COUNT(*) AS subscribers
FROM subscribers GROUP BY domain ORDER BY subscribers DESC;
```
| domain   |   subscribers |
|:---------|--------------:|
| x.com    |             4 |
| y.com    |             2 |

## Q3: Salary band distribution with CASE.
```sql
-- Q3: Salary band distribution with CASE.
SELECT CASE WHEN salary < 70000 THEN '1) under 70k'
            WHEN salary < 100000 THEN '2) 70k-100k'
            ELSE '3) 100k+' END AS band,
       COUNT(*) AS employees
FROM employees GROUP BY band ORDER BY band;
```
| band         |   employees |
|:-------------|------------:|
| 1) under 70k |           2 |
| 2) 70k-100k  |           6 |
| 3) 100k+     |           3 |

## Q4: Every customer x every month, with 0 where there was no spend (CROSS JOIN fills the grid).
```sql
-- Q4: Every customer x every month, with 0 where there was no spend (CROSS JOIN fills the grid).
WITH months(m) AS (VALUES ('2024-01'), ('2024-02'), ('2024-03'), ('2024-04'))
SELECT c.name, months.m AS month, COALESCE(SUM(o.amount), 0) AS spend
FROM customers c CROSS JOIN months
LEFT JOIN orders o ON o.customer_id = c.id AND strftime('%Y-%m', o.order_date) = months.m
GROUP BY c.id, months.m ORDER BY c.id, months.m;
```
| name   | month   |   spend |
|:-------|:--------|--------:|
| Ravi   | 2024-01 |     500 |
| Ravi   | 2024-02 |     300 |
| Ravi   | 2024-03 |     600 |
| Ravi   | 2024-04 |       0 |
| Sana   | 2024-01 |     700 |
| Sana   | 2024-02 |     200 |
| Sana   | 2024-03 |     400 |
| Sana   | 2024-04 |       0 |
| Tom    | 2024-01 |       0 |
| Tom    | 2024-02 |    1000 |
| Tom    | 2024-03 |       0 |
| Tom    | 2024-04 |     900 |
| Uma    | 2024-01 |       0 |
| Uma    | 2024-02 |       0 |
| Uma    | 2024-03 |     400 |
| Uma    | 2024-04 |       0 |
| Vik    | 2024-01 |       0 |
| Vik    | 2024-02 |       0 |
| Vik    | 2024-03 |     800 |
| Vik    | 2024-04 |     100 |
| Wen    | 2024-01 |       0 |
| Wen    | 2024-02 |       0 |
| Wen    | 2024-03 |       0 |
| Wen    | 2024-04 |       0 |
| Xavi   | 2024-01 |       0 |
| Xavi   | 2024-02 |       0 |
| Xavi   | 2024-03 |       0 |
| Xavi   | 2024-04 |       0 |

## Q5: Delete duplicate emails, keeping the lowest id. (Pattern: LeetCode 196)
```sql
-- Q5: Delete duplicate emails, keeping the lowest id. (Pattern: LeetCode 196)
DELETE FROM subscribers WHERE id NOT IN (SELECT MIN(id) FROM subscribers GROUP BY email);
```
_Statement executed (0 rows affected)._

## Q6: Verify the de-duplication worked.
```sql
-- Q6: Verify the de-duplication worked.
SELECT * FROM subscribers ORDER BY id;
```
|   id | email   |
|-----:|:--------|
|    1 | a@x.com |
|    2 | b@y.com |
|    4 | c@x.com |
