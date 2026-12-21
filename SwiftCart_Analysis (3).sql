/*
PROJECT: SwiftCart Nigeria — E-Commerce Customer Retention & Churn Analysis
DIALECT: MySQL 8.0
PURPOSE: Customer purchasing behaviour, repeat purchasing and retention analysis.

CORE BUSINESS QUESTION
What customer behaviours and characteristics are associated with customer
retention, and what actions can improve repeat purchasing?

The analysis uses the SwiftCart customer, order, product and support data.
*/

USE swiftcart;

-- =========================================================
-- 1. DATA QUALITY AND DATABASE EXPLORATION
-- =========================================================

-- Inspect the available tables
SHOW TABLES;

-- Review customer records
SELECT *
FROM customers
LIMIT 10;

-- Review order records
SELECT *
FROM orders
LIMIT 10;

-- Review product records
SELECT *
FROM products
LIMIT 10;

-- Review support records
SELECT *
FROM support_tickets
LIMIT 10;

-- Check customer identifiers and missing customer attributes
SELECT
    COUNT(*) AS total_customer_records,
    COUNT(DISTINCT customer_id) AS unique_customers,
    SUM(customer_id IS NULL) AS missing_customer_ids
FROM customers;

-- Check order status distribution
SELECT
    order_status,
    COUNT(*) AS order_count
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;

-- =========================================================
-- 2. ORDER AND CUSTOMER BASE
-- =========================================================

-- Count customers with at least one delivered order
SELECT
    COUNT(DISTINCT customer_id) AS delivered_order_customers
FROM orders
WHERE order_status = 'Delivered';

-- Count delivered orders
SELECT
    COUNT(*) AS delivered_orders
FROM orders
WHERE order_status = 'Delivered';

-- Customer purchase frequency
SELECT
    customer_id,
    COUNT(*) AS delivered_purchase_count
FROM orders
WHERE order_status = 'Delivered'
GROUP BY customer_id
ORDER BY delivered_purchase_count DESC;

-- =========================================================
-- 3. REPEAT CUSTOMER AND ONE-TIME CUSTOMER SEGMENTATION
-- =========================================================

WITH customer_purchase_frequency AS (
    SELECT
        customer_id,
        COUNT(*) AS delivered_purchase_count
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
)
SELECT
    CASE
        WHEN delivered_purchase_count > 1 THEN 'Repeat Customer'
        ELSE 'One-Time Customer'
    END AS customer_segment,
    COUNT(*) AS customer_count,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        1
    ) AS customer_percentage
FROM customer_purchase_frequency
GROUP BY customer_segment
ORDER BY customer_count DESC;

-- Customer-level repeat purchase classification
WITH customer_purchase_frequency AS (
    SELECT
        customer_id,
        COUNT(*) AS delivered_purchase_count
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
)
SELECT
    customer_id,
    delivered_purchase_count,
    CASE
        WHEN delivered_purchase_count > 1 THEN 'Repeat Customer'
        ELSE 'One-Time Customer'
    END AS customer_segment
FROM customer_purchase_frequency
ORDER BY delivered_purchase_count DESC, customer_id;

-- =========================================================
-- 4. REVENUE AND PURCHASE BEHAVIOUR
-- =========================================================

-- Total delivered-order revenue
SELECT
    SUM(total_amount) AS total_delivered_revenue
FROM orders
WHERE order_status = 'Delivered';

-- Revenue and order volume by customer
SELECT
    customer_id,
    COUNT(*) AS delivered_orders,
    SUM(total_amount) AS total_customer_revenue,
    AVG(total_amount) AS average_order_value
FROM orders
WHERE order_status = 'Delivered'
GROUP BY customer_id
ORDER BY total_customer_revenue DESC;

-- Highest-value customer
SELECT
    customer_id,
    SUM(total_amount) AS total_customer_revenue
FROM orders
WHERE order_status = 'Delivered'
GROUP BY customer_id
ORDER BY total_customer_revenue DESC
LIMIT 1;

-- =========================================================
-- 5. PRODUCT CATEGORY PERFORMANCE
-- =========================================================

-- Revenue and units by product category
SELECT
    p.category,
    SUM(o.quantity) AS units_sold,
    SUM(o.total_amount) AS category_revenue
FROM orders AS o
INNER JOIN products AS p
    ON o.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY p.category
ORDER BY category_revenue DESC;

-- =========================================================
-- 6. CUSTOMER ACQUISITION CHANNEL
-- =========================================================

SELECT
    c.acquisition_channel,
    COUNT(DISTINCT c.customer_id) AS customers,
    COUNT(DISTINCT CASE
        WHEN o.order_status = 'Delivered' THEN o.customer_id
    END) AS customers_with_delivered_orders
FROM customers AS c
LEFT JOIN orders AS o
    ON c.customer_id = o.customer_id
GROUP BY c.acquisition_channel
ORDER BY customers DESC;

-- =========================================================
-- 7. CUSTOMER AGE-GROUP ANALYSIS
-- =========================================================

WITH customer_segments AS (
    SELECT
        customer_id,
        age,
        CASE
            WHEN age < 25 THEN 'Under 25'
            WHEN age BETWEEN 25 AND 34 THEN '25–34'
            WHEN age BETWEEN 35 AND 44 THEN '35–44'
            WHEN age BETWEEN 45 AND 54 THEN '45–54'
            ELSE '55 and above'
        END AS age_group
    FROM customers
),
purchase_frequency AS (
    SELECT
        customer_id,
        COUNT(*) AS delivered_purchase_count
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
)
SELECT
    c.age_group,
    COUNT(*) AS customers,
    SUM(CASE WHEN COALESCE(p.delivered_purchase_count, 0) > 1
        THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(
        SUM(CASE WHEN COALESCE(p.delivered_purchase_count, 0) > 1
            THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        1
    ) AS repeat_customer_rate
FROM customer_segments AS c
LEFT JOIN purchase_frequency AS p
    ON c.customer_id = p.customer_id
GROUP BY c.age_group
ORDER BY c.age_group;

-- =========================================================
-- 8. CUSTOMERS WITHOUT DELIVERED ORDERS
-- =========================================================

SELECT
    c.customer_id,
    c.customer_name
FROM customers AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders AS o
    WHERE o.customer_id = c.customer_id
      AND o.order_status = 'Delivered'
)
ORDER BY c.customer_id;

-- =========================================================
-- 9. SUPPORT TICKET ANALYSIS
-- =========================================================

SELECT
    c.customer_id,
    COUNT(st.ticket_id) AS support_ticket_count
FROM customers AS c
LEFT JOIN support_tickets AS st
    ON c.customer_id = st.customer_id
GROUP BY c.customer_id
ORDER BY support_ticket_count DESC;

-- =========================================================
-- 10. CUSTOMER RETENTION SUMMARY
-- =========================================================

WITH customer_purchase_frequency AS (
    SELECT
        customer_id,
        COUNT(*) AS delivered_purchase_count
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
)
SELECT
    COUNT(*) AS customers_with_delivered_purchases,
    SUM(CASE WHEN delivered_purchase_count > 1 THEN 1 ELSE 0 END)
        AS repeat_customers,
    SUM(CASE WHEN delivered_purchase_count = 1 THEN 1 ELSE 0 END)
        AS one_time_customers,
    ROUND(
        SUM(CASE WHEN delivered_purchase_count > 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        1
    ) AS repeat_customer_rate,
    ROUND(
        SUM(CASE WHEN delivered_purchase_count = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        1
    ) AS one_time_customer_rate
FROM customer_purchase_frequency;

/*
KEY PROJECT RESULTS
- Customers with at least one delivered purchase: 961
- Repeat customers: 714 (74.3%)
- One-time customers: 247 (25.7%)
- Revenue: ₦220,689,540
- Leading category: Fashion
- Fashion revenue: ₦75,873,150
- Fashion units sold: 931
- Customer purchase frequency: 1–12 purchases
- Highest-spending customer ID: 271
- Highest customer spend: ₦139,439
*/
