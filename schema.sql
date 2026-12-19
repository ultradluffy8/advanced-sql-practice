CREATE TABLE departments (id INTEGER PRIMARY KEY, name TEXT);
CREATE TABLE employees (id INTEGER PRIMARY KEY, name TEXT, salary INT, dept_id INT, manager_id INT, hire_date TEXT);
CREATE TABLE customers (id INTEGER PRIMARY KEY, name TEXT, city TEXT, signup_date TEXT);
CREATE TABLE orders (id INTEGER PRIMARY KEY, customer_id INT, order_date TEXT, amount INT);
CREATE TABLE subscribers (id INTEGER PRIMARY KEY, email TEXT);
CREATE TABLE logins (user_id INT, login_date TEXT);
CREATE TABLE activity (player_id INT, event_date TEXT, games_played INT);

INSERT INTO departments VALUES (1,'Engineering'),(2,'Sales'),(3,'HR'),(4,'Marketing');
INSERT INTO employees VALUES
 (1,'Asha',150000,1,NULL,'2019-03-01'),(2,'Ben',120000,1,1,'2020-06-15'),
 (3,'Chitra',120000,1,1,'2021-01-10'),(4,'Dev',90000,1,2,'2022-04-20'),
 (5,'Esha',95000,2,NULL,'2018-11-05'),(6,'Farhan',70000,2,5,'2021-07-01'),
 (7,'Gita',98000,2,5,'2022-02-14'),(8,'Hari',60000,3,NULL,'2020-09-09'),
 (9,'Isha',65000,3,8,'2023-01-03'),(10,'Jay',85000,1,3,'2023-05-22'),
 (11,'Kavya',70000,2,6,'2023-08-30');
INSERT INTO customers VALUES
 (1,'Ravi','Pune','2024-01-05'),(2,'Sana','Delhi','2024-01-20'),(3,'Tom','Delhi','2024-02-11'),
 (4,'Uma','Mumbai','2024-02-25'),(5,'Vik','Pune','2024-03-03'),(6,'Wen','Mumbai','2024-03-15'),
 (7,'Xavi','Delhi','2024-03-28');
INSERT INTO orders VALUES
 (1,1,'2024-01-10',500),(2,1,'2024-02-14',300),(3,2,'2024-01-25',700),(4,2,'2024-02-02',200),
 (5,2,'2024-03-09',400),(6,3,'2024-02-15',1000),(7,4,'2024-03-01',150),(8,4,'2024-03-05',250),
 (9,5,'2024-03-20',800),(10,1,'2024-03-22',600),(11,3,'2024-04-02',900),(12,5,'2024-04-10',100);
INSERT INTO subscribers VALUES
 (1,'a@x.com'),(2,'b@y.com'),(3,'a@x.com'),(4,'c@x.com'),(5,'b@y.com'),(6,'a@x.com');
INSERT INTO logins VALUES
 (1,'2024-05-01'),(1,'2024-05-02'),(1,'2024-05-02'),(1,'2024-05-03'),(1,'2024-05-04'),(1,'2024-05-06'),(1,'2024-05-07'),
 (2,'2024-05-01'),(2,'2024-05-03'),(2,'2024-05-04'),(2,'2024-05-05'),
 (3,'2024-05-02');
INSERT INTO activity VALUES
 (1,'2024-03-01',3),(1,'2024-03-02',2),(1,'2024-03-05',1),
 (2,'2024-03-01',4),(2,'2024-03-03',2),
 (3,'2024-03-02',5),(3,'2024-03-03',1),(3,'2024-03-04',2),
 (4,'2024-03-04',3);
