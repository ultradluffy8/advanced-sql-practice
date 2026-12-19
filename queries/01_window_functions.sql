-- Topic: Window functions (RANK family, LAG/LEAD, running totals, frames)

-- Q1: Second highest distinct salary, NULL if it does not exist. (Pattern: LeetCode 176)
SELECT MAX(salary) AS second_highest_salary
FROM employees
WHERE salary < (SELECT MAX(salary) FROM employees);

-- Q2: Top 3 distinct salaries in each department. Why DENSE_RANK? Ties must share a rank. (Pattern: LeetCode 185)
WITH ranked AS (
  SELECT d.name AS department, e.name, e.salary,
         DENSE_RANK() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS rnk
  FROM employees e JOIN departments d ON d.id = e.dept_id
)
SELECT department, name, salary, rnk FROM ranked WHERE rnk <= 3 ORDER BY department, rnk, name;

-- Q3: Running total of spend per customer in order-date order.
SELECT customer_id, order_date, amount,
       SUM(amount) OVER (PARTITION BY customer_id ORDER BY order_date, id) AS running_total
FROM orders ORDER BY customer_id, order_date;

-- Q4: Month-over-month revenue growth % using LAG.
WITH m AS (
  SELECT strftime('%Y-%m', order_date) AS month, SUM(amount) AS revenue FROM orders GROUP BY 1
)
SELECT month, revenue,
       LAG(revenue) OVER (ORDER BY month) AS prev_revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month)) / LAG(revenue) OVER (ORDER BY month), 1) AS mom_growth_pct
FROM m;

-- Q5: Median salary per department (works in any engine without a MEDIAN function).
WITH r AS (
  SELECT dept_id, salary,
         ROW_NUMBER() OVER (PARTITION BY dept_id ORDER BY salary) AS rn,
         COUNT(*) OVER (PARTITION BY dept_id) AS cnt
  FROM employees
)
SELECT dept_id, AVG(salary) AS median_salary FROM r
WHERE rn IN ((cnt + 1) / 2, (cnt + 2) / 2) GROUP BY dept_id;

-- Q6: 3-order moving average of order amount across the whole store. (Pattern: LeetCode 1321, frame clause)
SELECT id, order_date, amount,
       ROUND(AVG(amount) OVER (ORDER BY order_date, id ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 1) AS moving_avg_3
FROM orders ORDER BY order_date, id;

-- Q7: Each customer's share of total revenue (window over an aggregate).
SELECT customer_id, SUM(amount) AS revenue,
       ROUND(100.0 * SUM(amount) / SUM(SUM(amount)) OVER (), 1) AS pct_of_total
FROM orders GROUP BY customer_id ORDER BY revenue DESC;

-- Q8: First and latest order amount per customer. Trap: LAST_VALUE needs an explicit full frame.
SELECT DISTINCT customer_id,
       FIRST_VALUE(amount) OVER w AS first_order_amount,
       LAST_VALUE(amount)  OVER w AS latest_order_amount
FROM orders
WINDOW w AS (PARTITION BY customer_id ORDER BY order_date, id ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)
ORDER BY customer_id;
