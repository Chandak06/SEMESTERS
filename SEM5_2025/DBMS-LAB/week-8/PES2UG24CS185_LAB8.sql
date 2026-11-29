-- DBMS Lab 08: Isolation Level in Transaction Management
-- Student: Harshit Chandak
-- SRN: PES2UG24CS185

-- ============================================================
-- Question 1.1 - Session 1
-- ============================================================
SELECT @@SESSION.transaction_isolation AS session_isolation,
       @@GLOBAL.transaction_isolation AS global_isolation;

-- ============================================================
-- Question 2.1 - Session 1
-- ============================================================
CREATE DATABASE ecommerce_db;
USE ecommerce_db;

CREATE TABLE Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    city VARCHAR(50) NOT NULL
);

CREATE TABLE Product (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock_quantity INT NOT NULL,
    status ENUM('Active','Inactive') DEFAULT 'Active',
    INDEX idx_category (category)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    total_amount DECIMAL(12,2) NOT NULL,
    order_status ENUM('Pending','Confirmed','Cancelled') DEFAULT 'Pending',
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

-- ============================================================
-- Question 2.2 - Session 1
-- ============================================================
INSERT INTO Customer (full_name, email, city)
VALUES
('Ananya Rao', 'ananya.rao@example.com', 'Bengaluru'),
('Karan Mehta', 'karan.mehta@example.com', 'Mumbai'),
('Sofia Khan', 'sofia.khan@example.com', 'Delhi');

INSERT INTO Product (product_name, category, price, stock_quantity, status)
VALUES
('Laptop Pro 14', 'Electronics', 85000.00, 20, 'Active'),
('Wireless Headphones', 'Electronics', 6500.00, 35, 'Active'),
('Office Chair', 'Furniture', 12000.00, 12, 'Active'),
('Mechanical Keyboard', 'Electronics', 4500.00, 25, 'Active');

INSERT INTO Orders (customer_id, product_id, quantity, total_amount, order_status)
VALUES
(1, 1, 1, 85000.00, 'Pending'),
(2, 2, 2, 13000.00, 'Confirmed'),
(3, 3, 1, 12000.00, 'Confirmed');

-- ============================================================
-- Question 2.3 - Session 1
-- ============================================================
SELECT * FROM Customer;
SELECT * FROM Product;
SELECT * FROM Orders;

-- ============================================================
-- Question 3.1 - Session 1 (Transaction A)
-- ============================================================
SET SESSION TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
START TRANSACTION;
UPDATE Product
SET stock_quantity = 5
WHERE product_id = 1;
SELECT product_id, product_name, stock_quantity
FROM Product
WHERE product_id = 1;

-- ============================================================
-- Question 3.2 - Session 2 (Transaction B)
-- Run in a separate MySQL session while Q3.1 is still uncommitted.
-- ============================================================
USE ecommerce_db;
SET SESSION TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
START TRANSACTION;

SELECT product_id, product_name, stock_quantity
FROM Product
WHERE product_id = 1;

ROLLBACK;

-- Cleanup for Session 1 after the dirty-read demonstration:
ROLLBACK;

-- ============================================================
-- Question 4.1 - Session 1
-- ============================================================
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
SELECT stock_quantity
FROM Product
WHERE product_id = 1;

-- ============================================================
-- Question 4.2 - Session 2
-- Run while Session 1 transaction from Q4.1 is still open.
-- ============================================================
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
UPDATE Product
SET stock_quantity = 18
WHERE product_id = 1;
COMMIT;

-- ============================================================
-- Question 4.3 - Session 1
-- ============================================================
SELECT stock_quantity
FROM Product
WHERE product_id = 1;
COMMIT;

-- ============================================================
-- Question 5.1 - Session 1
-- ============================================================
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION;
SELECT product_id, product_name, price, stock_quantity
FROM Product
WHERE category = 'Electronics'
  AND status = 'Active';

-- ============================================================
-- Question 5.2 - Session 2
-- ============================================================
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION;
UPDATE Product
SET price = 7000.00
WHERE product_id = 2;
COMMIT;

-- ============================================================
-- Question 5.3 - Session 1
-- ============================================================
SELECT product_id, product_name, price, stock_quantity
FROM Product
WHERE category = 'Electronics'
  AND status = 'Active';
COMMIT;

-- ============================================================
-- Question 6.1 - Session 1
-- ============================================================
SET SESSION TRANSACTION ISOLATION LEVEL SERIALIZABLE;
START TRANSACTION;
SELECT product_id, product_name, category, status
FROM Product
WHERE category = 'Electronics'
  AND status = 'Active';

-- ============================================================
-- Question 6.2 - Session 2
-- The first INSERT was intentionally attempted while Session 1
-- remained open. In the actual execution it hit lock-wait timeout.
-- ============================================================
SET SESSION TRANSACTION ISOLATION LEVEL SERIALIZABLE;
START TRANSACTION;
INSERT INTO Product
(product_name, category, price, stock_quantity, status)
VALUES
('USB-C Dock', 'Electronics', 8000.00, 15, 'Active');

-- ============================================================
-- Question 6.3 - Session 1
-- ============================================================
COMMIT;

-- ============================================================
-- Question 6.4 - Session 2
-- After Session 1 committed, the blocked INSERT timed out in the
-- original attempt; the INSERT was retried successfully and committed.
-- ============================================================
INSERT INTO Product
(product_name, category, price, stock_quantity, status)
VALUES
('USB-C Dock', 'Electronics', 8000.00, 15, 'Active');
COMMIT;

-- ============================================================
-- Question 7.1 - Final verification - Session 1
-- ============================================================
SELECT * FROM Product;

SELECT
    o.order_id,
    c.full_name AS customer_name,
    p.product_name,
    o.quantity,
    o.total_amount,
    o.order_status
FROM Orders o
JOIN Customer c
    ON o.customer_id = c.customer_id
JOIN Product p
    ON o.product_id = p.product_id;
