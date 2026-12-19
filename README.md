# Advanced SQL Practice: 41 interview-style questions with verified solutions

A topic-wise SQL revision repo for Business/Product/Data Analyst interviews. Every question has a worked query, and **a runner executes all of them and saves the real output** in `results/`, so nothing here is untested.

The questions are original (own data and wording) and follow classic patterns from LeetCode (problem numbers noted per question) and from product-analytics interviews.

## Topics
| File | Concepts | Sample questions |
|------|----------|------------------|
| `01_window_functions.sql` | `RANK/DENSE_RANK/ROW_NUMBER`, `LAG`, running totals, frames, `FIRST/LAST_VALUE` | 2nd highest salary, top-3 per dept, MoM growth, median, moving average, % of total |
| `02_joins_and_subqueries.sql` | self-join, anti-join, `NOT EXISTS`, correlated subquery, relational division | never ordered, earns more than manager, duplicates, ordered in every month |
| `03_gaps_and_islands.sql` | date − `ROW_NUMBER` trick, streaks, sessionization | consecutive logins, longest streak, missing days, session numbering |
| `04_recursive_ctes.sql` | recursive hierarchy, generated calendars | org chart paths, total reports, DAU with zero-days |
| `05_product_analytics.sql` | retention, cohorts, Pareto, rolling windows | Day-1 retention, new vs returning, cohort table, rolling 7-day actives |
| `06_data_cleaning_and_reshaping.sql` | pivot with `CASE`, string functions, `CROSS JOIN` grid, de-dup | monthly pivot, email domains, delete duplicates |
| `07_performance_and_indexes.sql` | `EXPLAIN`, indexes, sargability | scan vs index search, why `strftime(col)` kills an index |

## Run it
```bash
pip install -r requirements.txt
python run_all.py          # runs all queries, writes results/*.md
```
Each file gets a fresh in-memory SQLite DB built from `schema.sql`, so the destructive `DELETE` example can't affect anything else. Browse `results/` on GitHub to read queries with their outputs.

## Sample data (`schema.sql`)
`employees`, `departments`, `customers`, `orders`, `subscribers`, `logins`, `activity`. The data is small on purpose, so you can check every answer by hand.

## Dialect notes (SQLite vs the engine in your interview)
| Task | SQLite (used here) | MySQL 8 / PostgreSQL / SQL Server |
|------|--------------------|-----------------------------------|
| Month of a date | `strftime('%Y-%m', d)` | `DATE_FORMAT(d,'%Y-%m')` / `TO_CHAR(d,'YYYY-MM')` / `FORMAT(d,'yyyy-MM')` |
| Add a day | `date(d,'+1 day')` | `DATE_ADD(d, INTERVAL 1 DAY)` / `d + INTERVAL '1 day'` / `DATEADD(day,1,d)` |
| Day difference | `julianday(a)-julianday(b)` | `DATEDIFF(a,b)` / `a - b` / `DATEDIFF(day,b,a)` |
| Recursive CTE | `WITH RECURSIVE` | same (SQL Server omits `RECURSIVE`) |
| Median | window trick (Q5 in 01) | `PERCENTILE_CONT(0.5)` in Postgres |

Window functions, CTEs, `NOT EXISTS`, `CASE` and the gaps-and-islands technique carry over unchanged.

## Checklist: what an interviewer is testing
- Can you pick `DENSE_RANK` vs `RANK` vs `ROW_NUMBER` and explain ties?
- Do you know `NOT IN` breaks with NULLs and `NOT EXISTS` doesn't?
- Do you notice `LAST_VALUE`'s default frame trap?
- Can you filter on aggregates (`HAVING`) vs rows (`WHERE`)?
- Can you explain *why* a query is slow (scan vs index, non-sargable filters)?
