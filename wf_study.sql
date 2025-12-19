-- =============================================
-- WINDOW FUNCTIONS STUDY DATABASE (POSTGRESQL)
-- SCHEMA SETUP
-- =============================================

-- =============================
-- CREATE DEDICATED SCHEMA
-- =============================
CREATE SCHEMA IF NOT EXISTS wf_study;

-- Set schema context
SET search_path TO wf_study;

-- Drop tables if they already exist
DROP TABLE IF EXISTS sales;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS products;

-- =============================
-- CUSTOMERS TABLE
-- =============================
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    customer_name VARCHAR(100),
    country VARCHAR(50),
    created_at DATE
);

INSERT INTO customers (customer_name, country, created_at) VALUES
('Alice', 'Brazil', '2023-01-10'),
('Bob', 'Brazil', '2023-02-05'),
('Charlie', 'USA', '2023-01-20'),
('Diana', 'USA', '2023-03-01'),
('Eve', 'Canada', '2023-02-15');

-- =============================
-- PRODUCTS TABLE
-- =============================
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price NUMERIC(10,2)
);

INSERT INTO products (product_name, category, price) VALUES
('Laptop', 'Electronics', 4500.00),
('Phone', 'Electronics', 2500.00),
('Tablet', 'Electronics', 1800.00),
('Desk', 'Furniture', 1200.00),
('Chair', 'Furniture', 600.00);

-- =============================
-- SALES TABLE (PERFECT FOR WINDOW FUNCTIONS)
-- =============================
CREATE TABLE sales (
    sale_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    product_id INT REFERENCES products(product_id),
    sale_date DATE,
    quantity INT,
    total_amount NUMERIC(10,2)
);

INSERT INTO sales (customer_id, product_id, sale_date, quantity, total_amount) VALUES
(1, 1, '2023-04-01', 1, 4500.00),
(1, 2, '2023-04-03', 1, 2500.00),
(2, 2, '2023-04-01', 2, 5000.00),
(2, 5, '2023-04-05', 4, 2400.00),
(3, 3, '2023-04-02', 1, 1800.00),
(3, 1, '2023-04-10', 1, 4500.00),
(4, 4, '2023-04-07', 1, 1200.00),
(4, 5, '2023-04-08', 2, 1200.00),
(5, 3, '2023-04-02', 2, 3600.00),
(5, 2, '2023-04-09', 1, 2500.00);

-- =============================================
-- INDEXES (BEST PRACTICE FOR WINDOW FUNCTIONS)
-- =============================================
CREATE INDEX idx_sales_date ON sales(sale_date);
CREATE INDEX idx_sales_customer ON sales(customer_id);
CREATE INDEX idx_sales_product ON sales(product_id);

-- =============================================
-- SAMPLE WINDOW FUNCTION QUERIES
-- =============================================

-- 1. Rank customers by total sales per country
SELECT
    c.customer_name,
    c.country,
    SUM(s.total_amount) AS total_sales,
    RANK() OVER (PARTITION BY c.country ORDER BY SUM(s.total_amount) DESC) AS country_rank
FROM sales s
JOIN customers c ON s.customer_id = c.customer_id
GROUP BY c.customer_name, c.country;

-- 2. Running total of sales by date
SELECT
    sale_date,
    total_amount,
    SUM(total_amount) OVER (ORDER BY sale_date) AS running_total
FROM sales
ORDER BY sale_date;

-- 3. Previous sale comparison (LAG)
SELECT
    sale_date,
    total_amount,
    total_amount - LAG(total_amount) OVER (ORDER BY sale_date) AS diff_from_previous
FROM sales
ORDER BY sale_date;

-- 4. Top 2 products by revenue per category
SELECT *
FROM (
    SELECT
        p.product_name,
        p.category,
        SUM(s.total_amount) AS revenue,
        ROW_NUMBER() OVER (PARTITION BY p.category ORDER BY SUM(s.total_amount) DESC) AS rn
    FROM sales s
    JOIN products p ON s.product_id = p.product_id
    GROUP BY p.product_name, p.category
) t
WHERE rn <= 2;

-- 5. 3-row moving average of sales
SELECT
    sale_date,
    total_amount,
    AVG(total_amount) OVER (
        ORDER BY sale_date
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS moving_avg_3
FROM sales
ORDER BY sale_date;

	