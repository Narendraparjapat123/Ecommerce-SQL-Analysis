-- Choose Database
USE sales;

--  Data Exploration:
-- 1. How many total customers are in the dataset?
SELECT 
    COUNT(*) AS Total_Customers
FROM
    customers;

-- 2. How many orders have been placed in total?
SELECT 
    COUNT(*) AS Total_Orders
FROM
    orders;

-- 3. How many products are available in the dataset?
SELECT 
    COUNT(*) AS Total_Products
FROM
    products;
 
-- 4. List all unique cities where customers live.
SELECT DISTINCT
    city
FROM
    customers;

-- Customer Analysis
-- 1. What is the average age of customers? 
SELECT 
    ROUND(AVG(age), 2) AS Average_Age
FROM
    customers;

-- 2. How many customers are loyalty members vs non-members?
SELECT 
    loyalty_member, COUNT(*) AS Total_Customers
FROM
    customers
GROUP BY loyalty_member;

-- 3. Which cities have the highest number of customers?
SELECT 
    city, COUNT(*) AS Total_Customers
FROM
    customers
GROUP BY city
ORDER BY Total_Customers DESC;

-- 4. Find customers who signed up but never placed an order. 
SELECT 
    c.customer_id
FROM
    customers AS c
        LEFT JOIN
    orders AS o ON o.customer_id = c.customer_id
WHERE
    o.order_id IS NULL;

-- 5. Identify repeat customers who placed more than one order.
SELECT 
    customer_id, COUNT(order_id) AS Total_Orders
FROM
    orders
GROUP BY customer_id
HAVING Total_Orders > 1
ORDER BY customer_id;

-- Product Performance
-- 1. Which products have been ordered the most (by quantity)?
SELECT 
    p.product_name, COUNT(o.quantity) AS Total_Quantity
FROM
    orders AS o
        INNER JOIN
    products AS p ON p.product_id = o.product_id
GROUP BY p.product_name
ORDER BY Total_Quantity DESC;

-- 2. What are the top 5 best-selling products?
SELECT 
    p.product_name, SUM(o.quantity) AS Total_Quantity
FROM
    orders AS o
        INNER JOIN
    products AS p ON p.product_id = o.product_id
GROUP BY p.product_name
ORDER BY Total_Quantity DESC
LIMIT 5;

-- 3. Which products have never been ordered?
SELECT 
    p.product_name
FROM
    products AS p
        LEFT JOIN
    orders AS o ON p.product_id = o.product_id
WHERE
    o.product_id IS NULL;

-- 4. Which product generates the highest revenue?
SELECT 
    p.product_name,
    ROUND(SUM(o.quantity * p.price), 2) AS Total_Revenue
FROM
    orders AS o
        INNER JOIN
    products AS p ON p.product_id = o.product_id
GROUP BY p.product_name
ORDER BY Total_Revenue DESC
LIMIT 1;
 
-- Sales & Revenue Analysis
-- 1. What is the total revenue generated from all orders?
SELECT 
    ROUND(SUM(o.quantity * p.price), 2) AS Total_Revenue
FROM
    orders AS o
        INNER JOIN
    products AS p ON p.product_id = o.product_id;

-- 2. What is the average quantity?
SELECT 
    AVG(quantity) AS Average_Order
FROM
    orders;

-- 3. Which city generates the highest revenue?
SELECT 
    c.city, ROUND(SUM(o.quantity * p.price), 2) AS Total_Revenue
FROM
    orders AS o
        INNER JOIN
    products AS p ON p.product_id = o.product_id
        INNER JOIN
    customers AS c ON c.customer_id = o.customer_id
GROUP BY c.city
ORDER BY Total_Revenue DESC;

-- 4. What are the top 5 customers generating the highest revenue?
SELECT 
    c.customer_id,
    ROUND(SUM(o.quantity * p.price), 2) AS Total_Revenue
FROM
    orders AS o
        INNER JOIN
    products AS p ON p.product_id = o.product_id
        INNER JOIN
    customers AS c ON c.customer_id = o.customer_id
GROUP BY c.customer_id
ORDER BY Total_Revenue DESC
LIMIT 5;

-- 5. Which month generated the highest sales?
SELECT 
    MONTHNAME(o.order_date) AS Month_Name,
    ROUND(SUM(o.quantity * p.price), 2) AS Total_Revenue
FROM
    orders AS o
        INNER JOIN
    products AS p ON p.product_id = o.product_id
GROUP BY Month_Name
ORDER BY Total_Revenue DESC
LIMIT 1;  

-- Advanced SQL Analysis
-- 1. Rank customers based on total revenue generated using a window function.
SELECT customer_id, Total_Revenue, RANK() OVER (ORDER BY Total_Revenue DESC) AS rank_num FROM (SELECT c.customer_id, 
ROUND(SUM(o.quantity * p.price), 2) AS Total_Revenue FROM orders o INNER JOIN products p ON p.product_id = o.product_id 
INNER JOIN customers c ON c.customer_id = o.customer_id GROUP BY c.customer_id) t;

-- 2. Calculate the running total of sales over time.
SELECT 
    o.order_date,
    SUM(o.quantity * p.price) AS Total_Revenue,
    SUM(SUM(o.quantity * p.price)) OVER (ORDER BY o.order_date) AS Running_total
FROM orders o
JOIN products p 
    ON p.product_id = o.product_id
GROUP BY o.order_date
ORDER BY o.order_date;

-- 3. Find the time gap between customer signup and their first order.
SELECT 
    c.customer_id,
    c.signup_date,
    MIN(o.order_date) AS first_order_date,
    MIN(o.order_date) - c.signup_date AS days_gap
FROM
    customers c
        JOIN
    orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id , c.signup_date;

-- 4. Calculate customer lifetime value (CLV) based on total spending.
SELECT 
    c.customer_id,
    ROUND(SUM(o.quantity * p.price), 2) AS Total_Revenue
FROM
    orders AS o
        INNER JOIN
    products AS p ON p.product_id = o.product_id
        INNER JOIN
    customers AS c ON c.customer_id = o.customer_id
GROUP BY c.customer_id
ORDER BY Total_Revenue DESC;

-- Business Insights & Segmentation:
-- 1. Segment customers into High, Medium, and Low spenders?
SELECT 
    ROUND(SUM(o.quantity * p.price), 2) AS Total_Revenue,
    CASE
        WHEN ROUND(SUM(o.quantity * p.price), 2) > 2000 THEN 'High'
        WHEN ROUND(SUM(o.quantity * p.price), 2) BETWEEN 1000 AND 2000 THEN 'Medium'
        ELSE 'Low'
    END AS segment
FROM
    orders AS o
        INNER JOIN
    products AS p ON p.product_id = o.product_id
        INNER JOIN
    customers AS c ON c.customer_id = o.customer_id
GROUP BY c.customer_id;

-- 2. Identify loyalty members who generate the highest revenue. 
SELECT 
    c.customer_id,
    c.loyalty_member,
    ROUND(SUM(o.quantity * p.price), 2) AS Total_Revenue
FROM
    orders AS o
        INNER JOIN
    products AS p ON p.product_id = o.product_id
        INNER JOIN
    customers AS c ON c.customer_id = o.customer_id
GROUP BY c.customer_id , c.loyalty_member
HAVING c.loyalty_member = 'Yes'
ORDER BY Total_Revenue DESC
LIMIT 1; 

-- 3. Find products that contribute to the top 80% of total revenue (Pareto analysis).
WITH product_revenue AS (
    SELECT 
        p.product_id,
        p.product_name,
        SUM(o.quantity * p.price) AS revenue
    FROM orders o
    JOIN products p 
        ON p.product_id = o.product_id
    GROUP BY p.product_id, p.product_name
),
ranked AS (
    SELECT 
        *,
        SUM(revenue) OVER (ORDER BY revenue DESC) AS running_revenue,
        SUM(revenue) OVER () AS total_revenue
    FROM product_revenue
)
SELECT 
    product_id,
    product_name,
    revenue,
    running_revenue,
    total_revenue
FROM ranked
WHERE running_revenue <= 0.8 * total_revenue; 