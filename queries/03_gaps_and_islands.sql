-- Topic: Gaps and islands, streaks, sessionization
-- Core trick: date minus ROW_NUMBER is constant within a run of consecutive days.

-- Q1: Users with a streak of 3 or more consecutive login days. (Pattern: LeetCode 180 / 1454)
WITH d AS (SELECT DISTINCT user_id, login_date FROM logins),
g AS (
  SELECT user_id, login_date,
         julianday(login_date) - ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) AS grp
  FROM d
)
SELECT user_id, MIN(login_date) AS streak_start, MAX(login_date) AS streak_end, COUNT(*) AS streak_days
FROM g GROUP BY user_id, grp HAVING COUNT(*) >= 3 ORDER BY user_id;

-- Q2: Longest login streak per user.
WITH d AS (SELECT DISTINCT user_id, login_date FROM logins),
g AS (
  SELECT user_id, login_date,
         julianday(login_date) - ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) AS grp
  FROM d
),
streaks AS (SELECT user_id, COUNT(*) AS streak_days FROM g GROUP BY user_id, grp)
SELECT user_id, MAX(streak_days) AS longest_streak FROM streaks GROUP BY user_id ORDER BY user_id;

-- Q3: Find the gaps: when did each user go missing and for how many days?
WITH d AS (SELECT DISTINCT user_id, login_date FROM logins),
x AS (
  SELECT user_id, login_date,
         LAG(login_date) OVER (PARTITION BY user_id ORDER BY login_date) AS prev_login
  FROM d
)
SELECT user_id, prev_login AS last_seen, login_date AS returned_on,
       CAST(julianday(login_date) - julianday(prev_login) AS INT) - 1 AS days_missed
FROM x WHERE julianday(login_date) - julianday(prev_login) > 1;

-- Q4: Sessionization: a new "session" starts when the user was absent for more than 1 day.
WITH d AS (SELECT DISTINCT user_id, login_date FROM logins),
x AS (
  SELECT user_id, login_date,
         CASE WHEN julianday(login_date) - julianday(LAG(login_date) OVER (PARTITION BY user_id ORDER BY login_date)) > 1
              THEN 1 ELSE 0 END AS new_session
  FROM d
)
SELECT user_id, login_date,
       1 + SUM(new_session) OVER (PARTITION BY user_id ORDER BY login_date) AS session_no
FROM x ORDER BY user_id, login_date;
