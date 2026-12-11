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


-- 11. Duplicate pizza SKU identifiers
SELECT pizza_id, COUNT(*) AS occurrences
FROM pizzas
GROUP BY pizza_id
HAVING COUNT(*) > 1;

-- 12. Duplicate pizza type identifiers
SELECT pizza_type_id, COUNT(*) AS occurrences
FROM pizza_types
GROUP BY pizza_type_id
HAVING COUNT(*) > 1;

-- 13. Missing or blank order-header fields
SELECT *
FROM orders
WHERE order_id IS NULL
   OR order_date IS NULL
   OR order_time IS NULL;

-- 14. Missing or blank pizza attributes
SELECT *
FROM pizzas
WHERE pizza_id IS NULL
   OR pizza_type_id IS NULL
   OR size IS NULL
   OR TRIM(size) = '';

-- 15. Missing or blank pizza type descriptions
SELECT *
FROM pizza_types
WHERE pizza_type_id IS NULL
   OR name IS NULL
   OR TRIM(name) = ''
   OR category IS NULL
   OR TRIM(category) = '';

-- 16. Negative or zero menu prices (also covered by check 9; retained as a
-- focused result set for investigating invalid price values).
SELECT pizza_id, size, price
FROM pizzas
WHERE price <= 0;

-- 17. Order details with missing or invalid identifiers
SELECT *
FROM order_details
WHERE order_details_id IS NULL
   OR order_id IS NULL
   OR pizza_id IS NULL;

-- 18. Referential-integrity summary: counts of orphan rows by relationship
SELECT
    'order_details -> orders' AS relationship_name,
    COUNT(*) AS orphan_rows
FROM order_details AS od
LEFT JOIN orders AS o ON o.order_id = od.order_id
WHERE o.order_id IS NULL
UNION ALL
SELECT
    'order_details -> pizzas',
    COUNT(*)
FROM order_details AS od
LEFT JOIN pizzas AS p ON p.pizza_id = od.pizza_id
WHERE p.pizza_id IS NULL
UNION ALL
SELECT
    'pizzas -> pizza_types',
    COUNT(*)
FROM pizzas AS p
LEFT JOIN pizza_types AS pt ON pt.pizza_type_id = p.pizza_type_id
WHERE pt.pizza_type_id IS NULL;


-- 19. Whitespace-only values in order headers
SELECT *
FROM orders
WHERE CAST(order_id AS CHAR) = ''
   OR order_date IS NULL
   OR order_time IS NULL;

-- 20. Missing and blank pizza attributes (including ingredients where present)
SELECT *
FROM pizza_types
WHERE pizza_type_id IS NULL
   OR TRIM(pizza_type_id) = ''
   OR name IS NULL
   OR TRIM(name) = ''
   OR category IS NULL
   OR TRIM(category) = ''
   OR (ingredients IS NOT NULL AND TRIM(ingredients) = '');

-- 21. Quantity values that are not whole positive numbers
-- Quantity is expected to represent a count of pizzas.
SELECT *
FROM order_details
WHERE quantity IS NULL
   OR quantity <= 0
   OR quantity <> FLOOR(quantity);

-- 22. Explicit null/blank/invalid price audit
SELECT *
FROM pizzas
WHERE price IS NULL
   OR price <= 0
   OR size IS NULL
   OR TRIM(size) = '';

-- 23. Order-detail records with null or blank identifiers
SELECT *
FROM order_details
WHERE order_details_id IS NULL
   OR order_id IS NULL
   OR pizza_id IS NULL
   OR TRIM(pizza_id) = '';

-- Note: These queries are diagnostic only. Review flagged rows before making
-- corrections; do not delete records solely because a check returns them.
