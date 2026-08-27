-- =====================================================================
-- SQL ASSIGNMENT — Rudrashis Chowdhury
-- Covers: Step 1 Basics | Step 2 Built-in Functions | Step 3 Operators
--         Step 4 Constraints | Step 5 Statements | Step 6 Joins
--         Step 7 Index
-- Submitted: 19-08-2026
-- Tested against: MySQL 8.x syntax
-- =====================================================================


-- #########################################################################
-- STEP 1: BASICS  (Employee Management System)
-- #########################################################################

-- 1.1 Create a database
CREATE DATABASE IF NOT EXISTS assignment_19_08_2026_part_1;
USE assignment_19_08_2026_part_1;

-- 1.2 Create a table with a comment
CREATE TABLE employees (
    id INT PRIMARY KEY AUTO_INCREMENT COMMENT 'Unique employee ID',
    name VARCHAR(50) NOT NULL,
    department VARCHAR(50) NOT NULL,
    salary DECIMAL(10, 2) NOT NULL,
    join_date DATE NOT NULL
) COMMENT='Stores employee details';

-- 1.3 Insert records
INSERT INTO employees (name, department, salary, join_date)
VALUES
('John Doe', 'HR', 50000.00, '2024-01-15'),
('Jane Smith', 'IT', 60000.00, '2024-03-22'),
('Alice Johnson', 'Finance', 55000.00, '2024-07-30'),
('Bob Brown', 'IT', 62000.00, '2025-02-10'),
('Charlie Davis', 'HR', 48000.00, '2025-05-05');

-- 1.4 Add a comment to a column
ALTER TABLE employees MODIFY salary DECIMAL(10, 2) COMMENT "Employee's monthly salary";

-- 1.5 SELECT statement
SELECT * FROM employees;

-- 1.6 SELECT DISTINCT
SELECT DISTINCT department FROM employees;

-- 1.7 WHERE clause
SELECT * FROM employees WHERE department = 'IT';

-- 1.8 Add a new column (data types)
ALTER TABLE employees ADD COLUMN email VARCHAR(100);

-- 1.9 LIMIT clause
SELECT * FROM employees LIMIT 3;

-- 1.10 Alias
SELECT name AS 'Employee Name', salary AS 'Monthly Salary' FROM employees;

-- 1.11 Auto increment (insert without specifying id)
INSERT INTO employees (name, department, salary, join_date)
VALUES
('Eva Green', 'Finance', 58000.00, '2025-01-10');

-- 1.12 Verify data
SELECT * FROM employees;


-- #########################################################################
-- STEP 2: CONSTRAINTS  (Enhanced Employee Management System)
-- (Built here first because Steps 2/3 below reuse this database)
-- #########################################################################

CREATE DATABASE IF NOT EXISTS assignment_19_08_2026_part_2;
USE assignment_19_08_2026_part_2;

-- 2.1 Create tables with constraints
CREATE TABLE departments (
    department_id INT PRIMARY KEY AUTO_INCREMENT COMMENT 'Unique department ID',
    department_name VARCHAR(50) NOT NULL UNIQUE COMMENT 'Name of the department'
) COMMENT='Stores department details';

CREATE TABLE employees (
    id INT PRIMARY KEY AUTO_INCREMENT COMMENT 'Unique employee ID',
    name VARCHAR(50) NOT NULL COMMENT 'Employee name',
    department_id INT NOT NULL COMMENT 'Department ID',
    salary DECIMAL(10, 2) NOT NULL CHECK (salary > 0) COMMENT 'Employee salary',
    join_date DATE NOT NULL DEFAULT (CURRENT_DATE) COMMENT 'Employee join date',
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
) COMMENT='Stores employee details';

-- 2.2 Insert records
INSERT INTO departments (department_name) VALUES
('HR'),
('IT'),
('Finance');

INSERT INTO employees (name, department_id, salary, join_date) VALUES
('John Doe', 1, 50000.00, '2024-01-15'),
('Jane Smith', 2, 60000.00, '2024-03-22'),
('Alice Johnson', 3, 55000.00, '2024-07-30'),
('Bob Brown', 2, 62000.00, '2025-02-10'),
('Charlie Davis', 1, 48000.00, '2025-05-05');

-- 2.3 Test constraints (these are EXPECTED to fail — kept commented so the
--     rest of the script can run start-to-finish without interruption)
-- INSERT INTO departments (department_name) VALUES ('HR');                        -- fails: UNIQUE
-- INSERT INTO employees (name, department_id, salary, join_date)
--   VALUES ('Eva Green', 3, -1000.00, '2025-01-10');                              -- fails: CHECK (salary > 0)
-- INSERT INTO employees (department_id, salary, join_date)
--   VALUES (3, 58000.00, '2025-01-10');                                           -- fails: NOT NULL (name)

-- 2.4 Add constraints to an existing table
ALTER TABLE employees ADD COLUMN email VARCHAR(100);
ALTER TABLE employees ADD CONSTRAINT unique_email UNIQUE (email);
ALTER TABLE employees MODIFY department_id INT DEFAULT 1;

-- 2.5 Insert records to test the new constraints
INSERT INTO employees (name, department_id, salary, join_date, email) VALUES
('Eva Green', 3, 58000.00, '2025-01-10', 'eva.green@example.com');

INSERT INTO employees (name, salary, join_date, email) VALUES
('Frank White', 52000.00, '2025-02-15', 'frank.white@example.com'); -- department_id defaults to 1

-- 2.6 Drop constraints
-- Note: in MySQL, a UNIQUE constraint is implemented as an index, so it is
-- removed with DROP INDEX (DROP CONSTRAINT only works for CHECK/FOREIGN KEY):
ALTER TABLE employees DROP INDEX unique_email;
-- MySQL does not support dropping a CHECK constraint by name in versions
-- before 8.0.16, so the safest cross-version fix is to recreate the column:
ALTER TABLE employees MODIFY salary DECIMAL(10, 2) NOT NULL;

-- 2.7 Verify data
SELECT * FROM departments;
SELECT * FROM employees;


-- #########################################################################
-- STEP 3: BUILT-IN FUNCTIONS  (Analyzing Employee Data)
-- Continues on assignment_19_08_2026_part_2
-- #########################################################################

USE assignment_19_08_2026_part_2;

-- 3.1 Insert additional records for richer analysis
INSERT INTO employees (name, department_id, salary, join_date, email) VALUES
('Liam Johnson', 2, 72000.00, '2024-08-01', 'liam.johnson@example.com'),
('Mia Martinez', 3, 59000.00, '2024-09-15', 'mia.martinez@example.com'),
('Noah Garcia', 1, 54000.00, '2024-10-10', 'noah.garcia@example.com'),
('Olivia Brown', 2, 68000.00, '2024-11-20', 'olivia.brown@example.com'),
('William Davis', 1, 55000.00, '2024-12-05', 'william.davis@example.com');

-- 3.2 String functions
SELECT UPPER(name) AS uppercase_name FROM employees;
SELECT LEFT(name, 3) AS name_prefix FROM employees;
SELECT SUBSTRING(email, LOCATE('@', email) + 1) AS email_domain FROM employees;

-- 3.3 Numeric functions
SELECT ROUND(salary, -3) AS rounded_salary FROM employees;
SELECT SQRT(salary) AS salary_sqrt FROM employees;
SELECT ABS(salary - 60000) AS salary_diff FROM employees;

-- 3.4 Date functions
SELECT YEAR(join_date) AS join_year, MONTH(join_date) AS join_month FROM employees;
SELECT DATEDIFF(CURRENT_DATE, join_date) AS days_since_joining FROM employees;
SELECT DATE_FORMAT(join_date, '%d-%b-%Y') AS formatted_join_date FROM employees;

-- 3.5 Aggregate functions
SELECT SUM(salary) AS total_salary_expenditure FROM employees;
SELECT AVG(salary) AS avg_salary_it FROM employees WHERE department_id = 2;
SELECT MAX(salary) AS max_salary_hr, MIN(salary) AS min_salary_hr
FROM employees WHERE department_id = 1;
SELECT department_id, COUNT(*) AS employee_count
FROM employees
GROUP BY department_id;

-- 3.6 Combining functions
SELECT AVG(salary) AS avg_salary_last_6_months
FROM employees
WHERE join_date >= DATE_SUB(CURRENT_DATE, INTERVAL 6 MONTH);

SELECT SUM(salary) AS total_salary_j_names
FROM employees
WHERE name LIKE 'J%';

-- 3.7 Verify data
SELECT * FROM employees;


-- #########################################################################
-- STEP 4: OPERATORS  (Querying Employee Data)
-- Continues on assignment_19_08_2026_part_2
-- #########################################################################

USE assignment_19_08_2026_part_2;

-- 4.1 More records for meaningful filtering
INSERT INTO employees (name, department_id, salary, join_date, email) VALUES
('Grace Lee', 2, 65000.00, '2024-03-01', 'grace.lee@example.com'),
('Henry Brown', 1, 52000.00, '2024-04-15', 'henry.brown@example.com'),
('Ivy Davis', 3, 58000.00, '2024-05-10', 'ivy.davis@example.com'),
('Jack Wilson', 2, 70000.00, '2024-06-20', 'jack.wilson@example.com'),
('Karen White', 1, 53000.00, '2024-07-05', 'karen.white@example.com');

-- 4.2 AND operator
SELECT * FROM employees WHERE department_id = 2 AND salary > 60000;

-- 4.3 OR operator
SELECT * FROM employees WHERE department_id = 1 OR department_id = 3;

-- 4.4 NOT operator
SELECT * FROM employees WHERE NOT department_id = 2;

-- 4.5 IN operator
SELECT * FROM employees WHERE department_id IN (1, 3);

-- 4.6 LIKE operator
SELECT * FROM employees WHERE name LIKE 'J%';

-- 4.7 BETWEEN operator
SELECT * FROM employees WHERE join_date BETWEEN '2024-01-01' AND '2025-01-30';

-- 4.8 Combining operators
SELECT * FROM employees
WHERE department_id = 2
  AND salary BETWEEN 60000 AND 70000
  AND join_date > '2024-01-01';

-- 4.9 Verify data
SELECT * FROM employees;


-- #########################################################################
-- STEP 5: STATEMENTS  (Managing Employee Data)
-- Continues on assignment_19_08_2026_part_2, ends by dropping it
-- #########################################################################

USE assignment_19_08_2026_part_2;

-- 5.1 ORDER BY
SELECT * FROM employees ORDER BY salary DESC;
SELECT * FROM employees ORDER BY join_date ASC;

-- 5.2 CASE statement
SELECT name, salary,
    CASE
        WHEN salary > 70000 THEN 'High'
        WHEN salary BETWEEN 50000 AND 70000 THEN 'Medium'
        ELSE 'Low'
    END AS salary_category
FROM employees;

-- 5.3 UPDATE statement
UPDATE employees
SET salary = salary * 1.10
WHERE department_id = 2;

UPDATE employees
SET email = 'john.doe@newdomain.com'
WHERE name = 'John Doe';

-- 5.4 DELETE statement
DELETE FROM employees
WHERE join_date < '2024-01-01';

-- 5.5 Verify data
SELECT * FROM employees;

-- 5.6 DROP TABLE (remove dependent FK first)
-- 'employees_ibfk_1' is MySQL's default auto-generated FK name here; if it
-- differs on your server, check it first with: SHOW CREATE TABLE employees;
ALTER TABLE employees DROP FOREIGN KEY employees_ibfk_1;
DROP TABLE departments;

-- 5.7 DROP DATABASE
DROP DATABASE assignment_19_08_2026_part_2;


-- #########################################################################
-- STEP 6: JOINS  (Joining Employee and Department Data)
-- New database, since the previous one was dropped in Step 5
-- #########################################################################

CREATE DATABASE IF NOT EXISTS assignments_19_08_2026_part_3;
USE assignments_19_08_2026_part_3;

-- 6.1 Create tables
CREATE TABLE departments (
    department_id INT PRIMARY KEY AUTO_INCREMENT,
    department_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE employees (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL,
    department_id INT,
    salary DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

-- 6.2 Insert records
INSERT INTO departments (department_name) VALUES
('HR'),
('IT'),
('Finance'),
('Marketing');

INSERT INTO employees (name, department_id, salary) VALUES
('John Doe', 1, 50000.00),
('Jane Smith', 2, 60000.00),
('Alice Johnson', 3, 55000.00),
('Bob Brown', 2, 62000.00),
('Charlie Davis', 1, 48000.00),
('Eva Green', NULL, 58000.00); -- employee without a department

-- 6.3 INNER JOIN — only employees with a valid department
SELECT e.id, e.name, e.salary, d.department_name
FROM employees e
INNER JOIN departments d ON e.department_id = d.department_id;

-- 6.4 LEFT JOIN — all employees, department NULL if none
SELECT e.id, e.name, e.salary, d.department_name
FROM employees e
LEFT JOIN departments d ON e.department_id = d.department_id;

-- 6.5 RIGHT JOIN — all departments, even ones with no employees
SELECT e.id, e.name, e.salary, d.department_name
FROM employees e
RIGHT JOIN departments d ON e.department_id = d.department_id;

-- 6.6 CROSS JOIN — every employee x every department
SELECT e.id, e.name, e.salary, d.department_name
FROM employees e
CROSS JOIN departments d;

-- 6.7 FULL JOIN (MySQL has no FULL JOIN — simulate with LEFT + RIGHT + UNION)
SELECT e.id, e.name, e.salary, d.department_name
FROM employees e
LEFT JOIN departments d ON e.department_id = d.department_id
UNION
SELECT e.id, e.name, e.salary, d.department_name
FROM employees e
RIGHT JOIN departments d ON e.department_id = d.department_id;

-- 6.8 Verify data
SELECT * FROM departments;
SELECT * FROM employees;


-- #########################################################################
-- STEP 7: INDEX  (Working with Indexes in MySQL)
-- Continues on employee_management_joins
-- #########################################################################

USE assignments_19_08_2026_part_3;

-- 7.1 Add an email column, then index it
ALTER TABLE employees ADD COLUMN email VARCHAR(100);

-- 7.2 Non-clustered index on name
CREATE INDEX idx_employee_name ON employees(name);

-- 7.3 Unique index on email
CREATE UNIQUE INDEX idx_unique_email ON employees(email);

-- 7.4 Clustered index note: in MySQL, the PRIMARY KEY is automatically the
--     clustered index — department_id in `departments` already has one.
--     No extra statement is needed.

-- 7.5 Show indexes
SHOW INDEX FROM employees;
SHOW INDEX FROM departments;

-- 7.6 Insert records to test the unique index
INSERT INTO employees (name, department_id, salary, email) VALUES
('Grace Lee', 2, 65000.00, 'grace.lee@example.com'),
('Henry Brown', 1, 52000.00, 'henry.brown@example.com');

-- Expected to fail — duplicate email violates the unique index:
-- INSERT INTO employees (name, department_id, salary, email) VALUES
--   ('Ivy Davis', 3, 58000.00, 'grace.lee@example.com');

-- 7.7 Drop indexes
DROP INDEX idx_employee_name ON employees;
DROP INDEX idx_unique_email ON employees;

-- 7.8 Verify indexes were dropped
SHOW INDEX FROM employees;

-- 7.9 View the clustered (primary key) index on departments
SHOW CREATE TABLE departments;

-- =====================================================================
-- END OF ASSIGNMENT
-- =====================================================================
