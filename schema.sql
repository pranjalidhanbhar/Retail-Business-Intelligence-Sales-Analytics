-- Retail Business Intelligence & Sales Performance Analytics

CREATE DATABASE IF NOT EXISTS retail_analytics;
USE retail_analytics;

CREATE TABLE customers (
  customer_id VARCHAR(10) PRIMARY KEY,
  customer_name VARCHAR(100) NOT NULL,
  email VARCHAR(150) UNIQUE,
  city VARCHAR(80), state VARCHAR(80), region VARCHAR(30),
  customer_segment VARCHAR(30),
  signup_date DATE
);

SHOW DATABASES;
USE retail_analytics;

CREATE TABLE products (
  product_id VARCHAR(10) PRIMARY KEY,
  product_name VARCHAR(100) NOT NULL,
  category VARCHAR(60) NOT NULL,
  unit_price DECIMAL(12,2) NOT NULL,
  unit_cost DECIMAL(12,2) NOT NULL,
  product_status VARCHAR(20)
);

CREATE TABLE stores (
  store_id VARCHAR(10) PRIMARY KEY,
  store_name VARCHAR(100) NOT NULL,
  city VARCHAR(80), state VARCHAR(80), region VARCHAR(30)
);

CREATE TABLE employees (
  employee_id VARCHAR(10) PRIMARY KEY,
  employee_name VARCHAR(100) NOT NULL,
  store_id VARCHAR(10) NOT NULL,
  job_title VARCHAR(60),
  CONSTRAINT fk_employee_store FOREIGN KEY (store_id) REFERENCES stores(store_id)
);

CREATE TABLE orders (
  order_id VARCHAR(10) PRIMARY KEY,
  order_date DATE NOT NULL,
  customer_id VARCHAR(10) NOT NULL,
  store_id VARCHAR(10) NOT NULL,
  employee_id VARCHAR(10) NOT NULL,
  order_status VARCHAR(20) NOT NULL,
  CONSTRAINT fk_order_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  CONSTRAINT fk_order_store FOREIGN KEY (store_id) REFERENCES stores(store_id),
  CONSTRAINT fk_order_employee FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

CREATE TABLE order_items (
  order_id VARCHAR(10) NOT NULL,
  line_number INT NOT NULL,
  product_id VARCHAR(10) NOT NULL,
  quantity INT NOT NULL,
  unit_price DECIMAL(12,2) NOT NULL,
  discount_rate DECIMAL(5,2) NOT NULL,
  gross_sales DECIMAL(14,2) NOT NULL,
  net_sales DECIMAL(14,2) NOT NULL,
  gross_profit DECIMAL(14,2) NOT NULL,
  PRIMARY KEY (order_id, line_number),
  CONSTRAINT fk_item_order FOREIGN KEY (order_id) REFERENCES orders(order_id),
  CONSTRAINT fk_item_product FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE payments (
  payment_id VARCHAR(12) PRIMARY KEY,
  order_id VARCHAR(10) NOT NULL UNIQUE,
  payment_amount DECIMAL(14,2) NOT NULL,
  payment_method VARCHAR(30),
  payment_status VARCHAR(20),
  payment_date DATE,
  CONSTRAINT fk_payment_order FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- Recommended indexes for common analytics filters and joins
CREATE INDEX idx_orders_date ON orders(order_date);
CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_orders_store ON orders(store_id);
CREATE INDEX idx_items_product ON order_items(product_id);
CREATE INDEX idx_products_category ON products(category);

SHOW TABLES FROM retail_analytics;

USE retail_analytics;

SELECT COUNT(*)
FROM customers;

SELECT COUNT(*)
FROM products;

SELECT *
FROM products
LIMIT 10;

SELECT COUNT(*)
FROM stores;

SELECT COUNT(*)
FROM orders;

USE retail_analytics;

SELECT * FROM employees;

SELECT COUNT(*)
FROM employees;

SELECT COUNT(*) FROM employees;

SELECT DISTINCT o.employee_id
FROM orders o
LEFT JOIN employees e
ON o.employee_id = e.employee_id
WHERE e.employee_id IS NULL;

SELECT *
FROM employees
WHERE employee_id = '1452';

SELECT employee_id
FROM employees;

SELECT employee_id
FROM employees
WHERE employee_id IN (
'E001','E014','E021','E020',
'E013','E005','E018','E017',
'E024','E022','E019','E016'
);

SELECT employee_id
FROM employees
ORDER BY employee_id;

SELECT COUNT(*) 
FROM orders;

SELECT COUNT(*) FROM customers;

SELECT COUNT(*) FROM stores;

SELECT COUNT(*) FROM employees;

USE retail_analytics;

SELECT COUNT(*)
FROM orders;

SELECT *
FROM orders
LIMIT 10;

SELECT COUNT(*)
FROM orders;

SELECT order_status,
       COUNT(*) AS total_orders
FROM orders
GROUP BY order_status;

SELECT COUNT(*) FROM payments;
SELECT COUNT(*) FROM order_items;
SELECT COUNT(*) FROM stores;
SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM employees;
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM products;


-- Project: Retail Business Intelligence
-- Analysis: Total Revenue Analysis

SELECT SUM(oi.net_sales) AS total_revenue   # -- Calculate total revenue from completed orders
FROM orders o JOIN order_items oi    # -- Join Orders and Order Items tables
    ON o.order_id = oi.order_id
WHERE o.order_status = 'Completed';    # -- Consider only completed orders


-- Monthly Sales Analysis

SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS month,  -- Extract year and month from order date
    SUM(oi.net_sales) AS monthly_revenue   -- Calculate total monthly revenue
FROM orders o
JOIN order_items oi                       -- Join Orders and Order Items tables
    ON o.order_id = oi.order_id           -- Match records using order_id    
WHERE o.order_status = 'Completed'        -- Consider only completed orders
GROUP BY month                            -- Group sales by each month
ORDER BY month;                           -- Sort results chronologically

--  Analysis: Product Performance Analysis
SELECT p.product_name,                            -- Display product name
SUM(oi.quantity) AS total_quantity_sold,          -- Calculate total quantity sold
SUM(oi.net_sales) AS total_revenue                -- Calculate total revenue
FROM order_items oi
JOIN products p                                    -- Join Order Items and Products tables
    ON oi.product_id = p.product_id                -- Match records using product_id
JOIN orders o                                      -- Join Orders table
    ON oi.order_id = o.order_id                    -- Match records using order_id
WHERE o.order_status = 'Completed'                 -- Consider only completed orders
GROUP BY p.product_name                            -- Group sales by product
ORDER BY total_revenue DESC;                       -- Show highest revenue products first


-- Analysis: Customer Performance Analysis
SELECT c.customer_id,                              -- Display customer ID
       c.customer_name,                            -- Display customer name
COUNT(DISTINCT o.order_id) AS total_orders,        -- Count unique orders
SUM(oi.net_sales) AS total_revenue                 -- Calculate total customer revenue
FROM customers c
JOIN orders o                                      -- Join Customers and Orders tables
ON c.customer_id = o.customer_id                   -- Match records using customer_id
JOIN order_items oi                                -- Join Order Items table
ON o.order_id = oi.order_id                        -- Match records using order_id
WHERE o.order_status = 'Completed'                 -- Consider only completed orders
GROUP BY c.customer_id, c.customer_name            -- Group sales customer-wise
ORDER BY total_revenue DESC                        -- Highest revenue customers first
LIMIT 10;                                          -- Display top 10 customers


-- Analysis: Store Performance Analysis
SELECT s.store_id,                                        -- Display store ID
s.store_name,                                             -- Display store name
s.city,                                                   -- Display store city
COUNT(DISTINCT o.order_id) AS total_orders,                -- Count unique orders
SUM(oi.net_sales) AS total_revenue                           -- Calculate total store revenue
FROM stores s
JOIN orders o                                             -- Join Stores and Orders tables
ON s.store_id = o.store_id                                -- Match records using store_id
JOIN order_items oi                                       -- Join Order Items table
ON o.order_id = oi.order_id                               -- Match records using order_id
WHERE o.order_status = 'Completed'                        -- Consider only completed orders
GROUP BY s.store_id, s.store_name, s.city                 -- Group sales store-wise
ORDER BY total_revenue DESC;                              -- Show highest revenue stores first


-- Analysis: Order Status Analysis
SELECT order_status,                                                              -- Display order status
COUNT(*) AS total_orders,                                                         -- Count total orders for each status
ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders), 2)   AS order_percentage  -- Calculate percentage of each order status
FROM orders
GROUP BY order_status                                                              -- Group orders by status
ORDER BY total_orders DESC;                                                         -- Sort by highest order count


-- Analysis: Payment Analysis
SELECT payment_method,                                                    -- Display payment method
payment_status,                                                           -- Display payment status
COUNT(*) AS total_payments,                                               -- Count total payment records
SUM(payment_amount) AS total_payment_amount                               -- Calculate total payment amount
FROM payments GROUP BY
payment_method, payment_status                                             -- Group payments by method and status
ORDER BY total_payment_amount DESC;                                         -- Show highest payment amount first


-- Analysis: Regional Sales Analysis
SELECT s.region,                                              -- Display region name
COUNT(DISTINCT o.order_id) AS total_orders,                   -- Count unique orders
SUM(oi.net_sales) AS total_revenue                            -- Calculate regional revenue
FROM stores s JOIN orders o                                   -- Join Stores and Orders tables
ON s.store_id = o.store_id                                    -- Match records using store_id
JOIN order_items oi                                           -- Join Order Items table
ON o.order_id = oi.order_id                                   -- Match records using order_id
WHERE o.order_status = 'Completed'                            -- Consider only completed orders
GROUP BY s.region                                             -- Group sales by region
ORDER BY total_revenue DESC;                                  -- Show highest revenue region first


-- Analysis: Employee Performance Analysis
SELECT e.employee_id, e.employee_name,                                       -- Display employee ID
COUNT(DISTINCT o.order_id) AS total_orders,                                  -- Count unique orders handled
SUM(oi.net_sales) AS total_revenue                                           -- Calculate employee-wise revenue
FROM employees e
JOIN orders o                                                                 -- Join Employees and Orders tables
ON e.employee_id = o.employee_id                                              -- Match records using employee_id
JOIN order_items oi                                                           -- Join Order Items table
ON o.order_id = oi.order_id                                                   -- Match records using order_id
WHERE o.order_status = 'Completed'                                            -- Consider only completed orders
GROUP BY e.employee_id, e.employee_name                                        -- Group results employee-wise
ORDER BY total_revenue DESC;                                                  -- Show highest revenue first


-- Analysis: Top 5 Best-Selling Products
SELECT p.product_id,                                                             -- Display product ID
p.product_name,                                                                  -- Display product name
SUM(oi.quantity) AS total_quantity_sold                                          -- Calculate total quantity sold
FROM order_items oi
JOIN products p
ON oi.product_id = p.product_id                                                  -- Join Order Items and Products tables
JOIN orders o
ON oi.order_id = o.order_id                                                      -- Join Orders table
WHERE o.order_status = 'Completed'                                               -- Consider only completed orders
GROUP BY p.product_id, p.product_name                                            -- Group sales product-wise
ORDER BY total_quantity_sold DESC                                                -- Show highest-selling products first
LIMIT 5;                                                                         -- Display only top 5 products