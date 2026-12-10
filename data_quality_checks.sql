-- Data quality checks for the pizza sales project.
-- Run after importing the four CSV tables into MySQL.
-- These checks return records/counts to investigate; they do not modify data.

-- 1. Row counts for the imported tables
SELECT 'orders' AS table_name, COUNT(*) AS row_count FROM orders
UNION ALL
SELECT 'order_details', COUNT(*) FROM order_details
UNION ALL
SELECT 'pizzas', COUNT(*) FROM pizzas
UNION ALL
SELECT 'pizza_types', COUNT(*) FROM pizza_types;

-- 2. Duplicate order IDs in the order header table
SELECT order_id, COUNT(*) AS occurrences
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- 3. Duplicate order-detail IDs
SELECT order_details_id, COUNT(*) AS occurrences
FROM order_details
GROUP BY order_details_id
HAVING COUNT(*) > 1;

-- 4. Order details without a matching order header
SELECT od.order_id, COUNT(*) AS unmatched_detail_rows
FROM order_details AS od
LEFT JOIN orders AS o ON o.order_id = od.order_id
WHERE o.order_id IS NULL
GROUP BY od.order_id;

-- 5. Order details without a matching pizza
SELECT od.pizza_id, COUNT(*) AS unmatched_detail_rows
FROM order_details AS od
LEFT JOIN pizzas AS p ON p.pizza_id = od.pizza_id
WHERE p.pizza_id IS NULL
GROUP BY od.pizza_id;

-- 6. Pizzas without a matching pizza type
SELECT p.pizza_type_id, COUNT(*) AS unmatched_pizzas
FROM pizzas AS p
LEFT JOIN pizza_types AS pt ON pt.pizza_type_id = p.pizza_type_id
WHERE pt.pizza_type_id IS NULL
GROUP BY p.pizza_type_id;

-- 7. Missing required values in order details
SELECT
    SUM(order_id IS NULL) AS null_order_ids,
    SUM(pizza_id IS NULL) AS null_pizza_ids,
    SUM(quantity IS NULL) AS null_quantities
FROM order_details;

-- 8. Invalid quantities (zero or negative)
SELECT *
FROM order_details
WHERE quantity <= 0;

-- 9. Invalid or missing pizza prices
SELECT *
FROM pizzas
WHERE price IS NULL OR price <= 0;

-- 10. Date coverage of the order dataset
SELECT
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,
    COUNT(DISTINCT order_date) AS distinct_order_dates
FROM orders;
