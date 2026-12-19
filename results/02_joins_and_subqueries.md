# 02_joins_and_subqueries

## Q1: Customers who never ordered. NOT EXISTS is NULL-safe, unlike NOT IN. (Pattern: LeetCode 183)
```sql
-- Topic: Joins, anti-joins, correlated subqueries, relational division

-- Q1: Customers who never ordered. NOT EXISTS is NULL-safe, unlike NOT IN. (Pattern: LeetCode 183)
SELECT c.id, c.name FROM customers c
WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.id);
```
|   id | name   |
|-----:|:-------|
|    6 | Wen    |
|    7 | Xavi   |

## Q2: Employees who earn more than their manager (self-join). (Pattern: LeetCode 181)
```sql
-- Q2: Employees who earn more than their manager (self-join). (Pattern: LeetCode 181)
SELECT e.name AS employee, e.salary, m.name AS manager, m.salary AS manager_salary
FROM employees e JOIN employees m ON e.manager_id = m.id
WHERE e.salary > m.salary;
```
| employee   |   salary | manager   |   manager_salary |
|:-----------|---------:|:----------|-----------------:|
| Gita       |    98000 | Esha      |            95000 |
| Isha       |    65000 | Hari      |            60000 |

## Q3: Duplicate emails. (Pattern: LeetCode 182)
```sql
-- Q3: Duplicate emails. (Pattern: LeetCode 182)
SELECT email, COUNT(*) AS occurrences FROM subscribers GROUP BY email HAVING COUNT(*) > 1;
```
| email   |   occurrences |
|:--------|--------------:|
| a@x.com |             3 |
| b@y.com |             2 |

## Q4: Highest-paid employee(s) in each department, ties included. (Pattern: LeetCode 184)
```sql
-- Q4: Highest-paid employee(s) in each department, ties included. (Pattern: LeetCode 184)
SELECT d.name AS department, e.name, e.salary
FROM employees e JOIN departments d ON d.id = e.dept_id
WHERE e.salary = (SELECT MAX(salary) FROM employees WHERE dept_id = e.dept_id)
ORDER BY department;
```
| department   | name   |   salary |
|:-------------|:-------|---------:|
| Engineering  | Asha   |   150000 |
| HR           | Isha   |    65000 |
| Sales        | Gita   |    98000 |

## Q5: Departments with no employees (LEFT JOIN anti-join).
```sql
-- Q5: Departments with no employees (LEFT JOIN anti-join).
SELECT d.name FROM departments d LEFT JOIN employees e ON e.dept_id = d.id WHERE e.id IS NULL;
```
| name      |
|:----------|
| Marketing |

## Q6: Customers whose total spend is above the average customer spend.
```sql
-- Q6: Customers whose total spend is above the average customer spend.
SELECT customer_id, SUM(amount) AS total_spend
FROM orders GROUP BY customer_id
HAVING SUM(amount) > (SELECT AVG(t) FROM (SELECT SUM(amount) AS t FROM orders GROUP BY customer_id))
ORDER BY total_spend DESC;
```
|   customer_id |   total_spend |
|--------------:|--------------:|
|             3 |          1900 |
|             1 |          1400 |
|             2 |          1300 |

## Q7: Customers who ordered in EVERY month of Q1 2024 (relational division with COUNT DISTINCT).
```sql
-- Q7: Customers who ordered in EVERY month of Q1 2024 (relational division with COUNT DISTINCT).
SELECT customer_id FROM orders
WHERE order_date BETWEEN '2024-01-01' AND '2024-03-31'
GROUP BY customer_id
HAVING COUNT(DISTINCT strftime('%m', order_date)) = 3;
```
|   customer_id |
|--------------:|
|             1 |
|             2 |

## Q8: Employees paid above their own department's average (window instead of correlated subquery).
```sql
-- Q8: Employees paid above their own department's average (window instead of correlated subquery).
SELECT name, dept_id, salary, ROUND(dept_avg) AS dept_avg FROM (
  SELECT name, dept_id, salary, AVG(salary) OVER (PARTITION BY dept_id) AS dept_avg FROM employees
) WHERE salary > dept_avg ORDER BY dept_id, salary DESC;
```
| name   |   dept_id |   salary |   dept_avg |
|:-------|----------:|---------:|-----------:|
| Asha   |         1 |   150000 |     113000 |
| Ben    |         1 |   120000 |     113000 |
| Chitra |         1 |   120000 |     113000 |
| Gita   |         2 |    98000 |      83250 |
| Esha   |         2 |    95000 |      83250 |
| Isha   |         3 |    65000 |      62500 |
