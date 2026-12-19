# 04_recursive_ctes

## Q1: Org chart with level and full reporting path.
```sql
-- Topic: Recursive CTEs (hierarchies, generated series)

-- Q1: Org chart with level and full reporting path.
WITH RECURSIVE org AS (
  SELECT id, name, 0 AS lvl, name AS path FROM employees WHERE manager_id IS NULL
  UNION ALL
  SELECT e.id, e.name, o.lvl + 1, o.path || ' > ' || e.name
  FROM employees e JOIN org o ON e.manager_id = o.id
)
SELECT lvl, path FROM org ORDER BY path;
```
|   lvl | path                  |
|------:|:----------------------|
|     0 | Asha                  |
|     1 | Asha > Ben            |
|     2 | Asha > Ben > Dev      |
|     1 | Asha > Chitra         |
|     2 | Asha > Chitra > Jay   |
|     0 | Esha                  |
|     1 | Esha > Farhan         |
|     2 | Esha > Farhan > Kavya |
|     1 | Esha > Gita           |
|     0 | Hari                  |
|     1 | Hari > Isha           |

## Q2: Daily active users for 7 days including days with zero activity (generate the calendar, then LEFT JOIN).
```sql
-- Q2: Daily active users for 7 days including days with zero activity (generate the calendar, then LEFT JOIN).
WITH RECURSIVE days(d) AS (
  SELECT '2024-05-01' UNION ALL SELECT date(d, '+1 day') FROM days WHERE d < '2024-05-07'
)
SELECT days.d AS day, COUNT(DISTINCT l.user_id) AS dau
FROM days LEFT JOIN logins l ON l.login_date = days.d
GROUP BY days.d;
```
| day        |   dau |
|:-----------|------:|
| 2024-05-01 |     2 |
| 2024-05-02 |     2 |
| 2024-05-03 |     2 |
| 2024-05-04 |     2 |
| 2024-05-05 |     1 |
| 2024-05-06 |     1 |
| 2024-05-07 |     1 |

## Q3: Total reports (direct and indirect) under every manager.
```sql
-- Q3: Total reports (direct and indirect) under every manager.
WITH RECURSIVE tree AS (
  SELECT manager_id AS root, id FROM employees WHERE manager_id IS NOT NULL
  UNION ALL
  SELECT t.root, e.id FROM tree t JOIN employees e ON e.manager_id = t.id
)
SELECT m.name AS manager, COUNT(*) AS total_reports
FROM tree t JOIN employees m ON m.id = t.root
GROUP BY t.root ORDER BY total_reports DESC, manager;
```
| manager   |   total_reports |
|:----------|----------------:|
| Asha      |               4 |
| Esha      |               3 |
| Ben       |               1 |
| Chitra    |               1 |
| Farhan    |               1 |
| Hari      |               1 |

## Q4: Which days in the week did each user NOT log in? (calendar CROSS JOIN users, then anti-join)
```sql
-- Q4: Which days in the week did each user NOT log in? (calendar CROSS JOIN users, then anti-join)
WITH RECURSIVE days(d) AS (
  SELECT '2024-05-01' UNION ALL SELECT date(d, '+1 day') FROM days WHERE d < '2024-05-07'
),
u AS (SELECT DISTINCT user_id FROM logins)
SELECT u.user_id, days.d AS missed_day
FROM u CROSS JOIN days
WHERE NOT EXISTS (SELECT 1 FROM logins l WHERE l.user_id = u.user_id AND l.login_date = days.d)
ORDER BY u.user_id, days.d;
```
|   user_id | missed_day   |
|----------:|:-------------|
|         1 | 2024-05-05   |
|         2 | 2024-05-02   |
|         2 | 2024-05-06   |
|         2 | 2024-05-07   |
|         3 | 2024-05-01   |
|         3 | 2024-05-03   |
|         3 | 2024-05-04   |
|         3 | 2024-05-05   |
|         3 | 2024-05-06   |
|         3 | 2024-05-07   |
