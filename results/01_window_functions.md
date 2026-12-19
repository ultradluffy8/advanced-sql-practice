# 01_window_functions

## Q1: Second highest distinct salary, NULL if it does not exist. (Pattern: LeetCode 176)
```sql
-- Topic: Window functions (RANK family, LAG/LEAD, running totals, frames)

-- Q1: Second highest distinct salary, NULL if it does not exist. (Pattern: LeetCode 176)
SELECT MAX(salary) AS second_highest_salary
FROM employees
WHERE salary < (SELECT MAX(salary) FROM employees);
```
|   second_highest_salary |
|------------------------:|
|                  120000 |

## Q2: Top 3 distinct salaries in each department. Why DENSE_RANK? Ties must share a rank. (Pattern: LeetCode 185)
```sql
-- Q2: Top 3 distinct salaries in each department. Why DENSE_RANK? Ties must share a rank. (Pattern: LeetCode 185)
WITH ranked AS (
  SELECT d.name AS department, e.name, e.salary,
         DENSE_RANK() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS rnk
  FROM employees e JOIN departments d ON d.id = e.dept_id
)
SELECT department, name, salary, rnk FROM ranked WHERE rnk <= 3 ORDER BY department, rnk, name;
```
| department   | name   |   salary |   rnk |
|:-------------|:-------|---------:|------:|
| Engineering  | Asha   |   150000 |     1 |
| Engineering  | Ben    |   120000 |     2 |
| Engineering  | Chitra |   120000 |     2 |
| Engineering  | Dev    |    90000 |     3 |
| HR           | Isha   |    65000 |     1 |
| HR           | Hari   |    60000 |     2 |
| Sales        | Gita   |    98000 |     1 |
| Sales        | Esha   |    95000 |     2 |
| Sales        | Farhan |    70000 |     3 |
| Sales        | Kavya  |    70000 |     3 |

## Q3: Running total of spend per customer in order-date order.
```sql
-- Q3: Running total of spend per customer in order-date order.
SELECT customer_id, order_date, amount,
       SUM(amount) OVER (PARTITION BY customer_id ORDER BY order_date, id) AS running_total
FROM orders ORDER BY customer_id, order_date;
```
|   customer_id | order_date   |   amount |   running_total |
|--------------:|:-------------|---------:|----------------:|
|             1 | 2024-01-10   |      500 |             500 |
|             1 | 2024-02-14   |      300 |             800 |
|             1 | 2024-03-22   |      600 |            1400 |
|             2 | 2024-01-25   |      700 |             700 |
|             2 | 2024-02-02   |      200 |             900 |
|             2 | 2024-03-09   |      400 |            1300 |
|             3 | 2024-02-15   |     1000 |            1000 |
|             3 | 2024-04-02   |      900 |            1900 |
|             4 | 2024-03-01   |      150 |             150 |
|             4 | 2024-03-05   |      250 |             400 |
|             5 | 2024-03-20   |      800 |             800 |
|             5 | 2024-04-10   |      100 |             900 |

## Q4: Month-over-month revenue growth % using LAG.
```sql
-- Q4: Month-over-month revenue growth % using LAG.
WITH m AS (
  SELECT strftime('%Y-%m', order_date) AS month, SUM(amount) AS revenue FROM orders GROUP BY 1
)
SELECT month, revenue,
       LAG(revenue) OVER (ORDER BY month) AS prev_revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month)) / LAG(revenue) OVER (ORDER BY month), 1) AS mom_growth_pct
FROM m;
```
| month   |   revenue |   prev_revenue |   mom_growth_pct |
|:--------|----------:|---------------:|-----------------:|
| 2024-01 |      1200 |            nan |            nan   |
| 2024-02 |      1500 |           1200 |             25   |
| 2024-03 |      2200 |           1500 |             46.7 |
| 2024-04 |      1000 |           2200 |            -54.5 |

## Q5: Median salary per department (works in any engine without a MEDIAN function).
```sql
-- Q5: Median salary per department (works in any engine without a MEDIAN function).
WITH r AS (
  SELECT dept_id, salary,
         ROW_NUMBER() OVER (PARTITION BY dept_id ORDER BY salary) AS rn,
         COUNT(*) OVER (PARTITION BY dept_id) AS cnt
  FROM employees
)
SELECT dept_id, AVG(salary) AS median_salary FROM r
WHERE rn IN ((cnt + 1) / 2, (cnt + 2) / 2) GROUP BY dept_id;
```
|   dept_id |   median_salary |
|----------:|----------------:|
|         1 |          120000 |
|         2 |           82500 |
|         3 |           62500 |

## Q6: 3-order moving average of order amount across the whole store. (Pattern: LeetCode 1321, frame clause)
```sql
-- Q6: 3-order moving average of order amount across the whole store. (Pattern: LeetCode 1321, frame clause)
SELECT id, order_date, amount,
       ROUND(AVG(amount) OVER (ORDER BY order_date, id ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 1) AS moving_avg_3
FROM orders ORDER BY order_date, id;
```
|   id | order_date   |   amount |   moving_avg_3 |
|-----:|:-------------|---------:|---------------:|
|    1 | 2024-01-10   |      500 |          500   |
|    3 | 2024-01-25   |      700 |          600   |
|    4 | 2024-02-02   |      200 |          466.7 |
|    2 | 2024-02-14   |      300 |          400   |
|    6 | 2024-02-15   |     1000 |          500   |
|    7 | 2024-03-01   |      150 |          483.3 |
|    8 | 2024-03-05   |      250 |          466.7 |
|    5 | 2024-03-09   |      400 |          266.7 |
|    9 | 2024-03-20   |      800 |          483.3 |
|   10 | 2024-03-22   |      600 |          600   |
|   11 | 2024-04-02   |      900 |          766.7 |
|   12 | 2024-04-10   |      100 |          533.3 |

## Q7: Each customer's share of total revenue (window over an aggregate).
```sql
-- Q7: Each customer's share of total revenue (window over an aggregate).
SELECT customer_id, SUM(amount) AS revenue,
       ROUND(100.0 * SUM(amount) / SUM(SUM(amount)) OVER (), 1) AS pct_of_total
FROM orders GROUP BY customer_id ORDER BY revenue DESC;
```
|   customer_id |   revenue |   pct_of_total |
|--------------:|----------:|---------------:|
|             3 |      1900 |           32.2 |
|             1 |      1400 |           23.7 |
|             2 |      1300 |           22   |
|             5 |       900 |           15.3 |
|             4 |       400 |            6.8 |

## Q8: First and latest order amount per customer. Trap: LAST_VALUE needs an explicit full frame.
```sql
-- Q8: First and latest order amount per customer. Trap: LAST_VALUE needs an explicit full frame.
SELECT DISTINCT customer_id,
       FIRST_VALUE(amount) OVER w AS first_order_amount,
       LAST_VALUE(amount)  OVER w AS latest_order_amount
FROM orders
WINDOW w AS (PARTITION BY customer_id ORDER BY order_date, id ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)
ORDER BY customer_id;
```
|   customer_id |   first_order_amount |   latest_order_amount |
|--------------:|---------------------:|----------------------:|
|             1 |                  500 |                   600 |
|             2 |                  700 |                   400 |
|             3 |                 1000 |                   900 |
|             4 |                  150 |                   250 |
|             5 |                  800 |                   100 |
