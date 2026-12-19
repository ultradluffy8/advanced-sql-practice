-- Topic: Recursive CTEs (hierarchies, generated series)

-- Q1: Org chart with level and full reporting path.
WITH RECURSIVE org AS (
  SELECT id, name, 0 AS lvl, name AS path FROM employees WHERE manager_id IS NULL
  UNION ALL
  SELECT e.id, e.name, o.lvl + 1, o.path || ' > ' || e.name
  FROM employees e JOIN org o ON e.manager_id = o.id
)
SELECT lvl, path FROM org ORDER BY path;

-- Q2: Daily active users for 7 days including days with zero activity (generate the calendar, then LEFT JOIN).
WITH RECURSIVE days(d) AS (
  SELECT '2024-05-01' UNION ALL SELECT date(d, '+1 day') FROM days WHERE d < '2024-05-07'
)
SELECT days.d AS day, COUNT(DISTINCT l.user_id) AS dau
FROM days LEFT JOIN logins l ON l.login_date = days.d
GROUP BY days.d;

-- Q3: Total reports (direct and indirect) under every manager.
WITH RECURSIVE tree AS (
  SELECT manager_id AS root, id FROM employees WHERE manager_id IS NOT NULL
  UNION ALL
  SELECT t.root, e.id FROM tree t JOIN employees e ON e.manager_id = t.id
)
SELECT m.name AS manager, COUNT(*) AS total_reports
FROM tree t JOIN employees m ON m.id = t.root
GROUP BY t.root ORDER BY total_reports DESC, manager;

-- Q4: Which days in the week did each user NOT log in? (calendar CROSS JOIN users, then anti-join)
WITH RECURSIVE days(d) AS (
  SELECT '2024-05-01' UNION ALL SELECT date(d, '+1 day') FROM days WHERE d < '2024-05-07'
),
u AS (SELECT DISTINCT user_id FROM logins)
SELECT u.user_id, days.d AS missed_day
FROM u CROSS JOIN days
WHERE NOT EXISTS (SELECT 1 FROM logins l WHERE l.user_id = u.user_id AND l.login_date = days.d)
ORDER BY u.user_id, days.d;
