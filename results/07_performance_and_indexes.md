# 07_performance_and_indexes

## Q1: Plan BEFORE an index: full table scan on orders.
```sql
-- Topic: Reading query plans, indexes, and sargability (SQLite EXPLAIN QUERY PLAN; Postgres/MySQL use EXPLAIN)

-- Q1: Plan BEFORE an index: full table scan on orders.
EXPLAIN QUERY PLAN SELECT * FROM orders WHERE customer_id = 2;
```
|   id |   parent |   notused | detail      |
|-----:|---------:|----------:|:------------|
|    2 |        0 |         0 | SCAN orders |

## Q2: Add an index on the filter column.
```sql
-- Q2: Add an index on the filter column.
CREATE INDEX idx_orders_customer ON orders(customer_id);
```
_Statement executed (0 rows affected)._

## Q3: Plan AFTER: the engine now searches the index instead of scanning.
```sql
-- Q3: Plan AFTER: the engine now searches the index instead of scanning.
EXPLAIN QUERY PLAN SELECT * FROM orders WHERE customer_id = 2;
```
|   id |   parent |   notused | detail                                                        |
|-----:|---------:|----------:|:--------------------------------------------------------------|
|    3 |        0 |         0 | SEARCH orders USING INDEX idx_orders_customer (customer_id=?) |

## Q4: Non-sargable filter: wrapping the column in a function prevents index use.
```sql
-- Q4: Non-sargable filter: wrapping the column in a function prevents index use.
CREATE INDEX idx_orders_date ON orders(order_date);
```
_Statement executed (0 rows affected)._

## query
```sql
EXPLAIN QUERY PLAN SELECT * FROM orders WHERE strftime('%Y', order_date) = '2024';
```
|   id |   parent |   notused | detail      |
|-----:|---------:|----------:|:------------|
|    2 |        0 |         0 | SCAN orders |

## Q5: Sargable rewrite: compare the raw column to a range so the index can be used.
```sql
-- Q5: Sargable rewrite: compare the raw column to a range so the index can be used.
EXPLAIN QUERY PLAN SELECT * FROM orders WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01';
```
|   id |   parent |   notused | detail                                                                    |
|-----:|---------:|----------:|:--------------------------------------------------------------------------|
|    3 |        0 |         0 | SEARCH orders USING INDEX idx_orders_date (order_date>? AND order_date<?) |
