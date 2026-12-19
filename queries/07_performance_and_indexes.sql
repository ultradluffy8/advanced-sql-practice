-- Topic: Reading query plans, indexes, and sargability (SQLite EXPLAIN QUERY PLAN; Postgres/MySQL use EXPLAIN)

-- Q1: Plan BEFORE an index: full table scan on orders.
EXPLAIN QUERY PLAN SELECT * FROM orders WHERE customer_id = 2;

-- Q2: Add an index on the filter column.
CREATE INDEX idx_orders_customer ON orders(customer_id);

-- Q3: Plan AFTER: the engine now searches the index instead of scanning.
EXPLAIN QUERY PLAN SELECT * FROM orders WHERE customer_id = 2;

-- Q4: Non-sargable filter: wrapping the column in a function prevents index use.
CREATE INDEX idx_orders_date ON orders(order_date);
EXPLAIN QUERY PLAN SELECT * FROM orders WHERE strftime('%Y', order_date) = '2024';

-- Q5: Sargable rewrite: compare the raw column to a range so the index can be used.
EXPLAIN QUERY PLAN SELECT * FROM orders WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01';
