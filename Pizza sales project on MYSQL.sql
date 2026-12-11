-- Pizza Sales Analysis | Core Business Questions
-- Database: MySQL
-- Revenue is calculated using listed menu price multiplied by quantity.
-- This represents gross sales before discounts, taxes, refunds or adjustments.

-- 1. Total number of orders
SELECT
    COUNT(*) AS total_orders
FROM orders;

-- 2. Total gross sales
SELECT
    ROUND(SUM(od.quantity * p.price), 2) AS gross_sales
FROM order_details AS od
JOIN pizzas AS p
    ON p.pizza_id = od.pizza_id;

-- 3. Highest-priced pizza
SELECT
    pt.name AS pizza_name,
    p.size,
    p.price
FROM pizza_types AS pt
JOIN pizzas AS p
    ON p.pizza_type_id = pt.pizza_type_id
ORDER BY p.price DESC, pt.name ASC, p.size ASC
LIMIT 1;

-- 4. Most popular pizza size by quantity sold
-- The size name provides a deterministic tie-breaker.
SELECT
    p.size,
    SUM(od.quantity) AS pizzas_sold
FROM pizzas AS p
JOIN order_details AS od
    ON od.pizza_id = p.pizza_id
GROUP BY p.size
ORDER BY pizzas_sold DESC, p.size ASC
LIMIT 1;

-- 5. Top five pizza types by quantity sold
SELECT
    pt.name AS pizza_name,
    SUM(od.quantity) AS total_quantity
FROM pizza_types AS pt
JOIN pizzas AS p
    ON p.pizza_type_id = pt.pizza_type_id
JOIN order_details AS od
    ON od.pizza_id = p.pizza_id
GROUP BY pt.name
ORDER BY total_quantity DESC, pt.name ASC
LIMIT 5;

-- 6. Total quantity sold by pizza category
SELECT
    pt.category,
    SUM(od.quantity) AS total_quantity
FROM pizza_types AS pt
JOIN pizzas AS p
    ON p.pizza_type_id = pt.pizza_type_id
JOIN order_details AS od
    ON od.pizza_id = p.pizza_id
GROUP BY pt.category
ORDER BY total_quantity DESC, pt.category ASC;

-- 7. Distribution of orders by hour
SELECT
    HOUR(o.order_time) AS order_hour,
    COUNT(*) AS order_count
FROM orders AS o
GROUP BY HOUR(o.order_time)
ORDER BY order_hour;

-- 8. Number of distinct pizza varieties in each category
SELECT
    pt.category,
    COUNT(*) AS pizza_variety_count
FROM pizza_types AS pt
GROUP BY pt.category
ORDER BY pizza_variety_count DESC, pt.category ASC;

-- 9. Average number of pizzas ordered per day
-- First calculate the total quantity for each date, then average those totals.
SELECT
    ROUND(AVG(daily_orders.daily_quantity), 2) AS average_pizzas_per_day
FROM (
    SELECT
        o.order_date,
        SUM(od.quantity) AS daily_quantity
    FROM orders AS o
    JOIN order_details AS od
        ON od.order_id = o.order_id
    GROUP BY o.order_date
) AS daily_orders;

-- 10. Top three pizza types by gross sales
SELECT
    pt.name AS pizza_name,
    ROUND(SUM(od.quantity * p.price), 2) AS gross_sales
FROM pizza_types AS pt
JOIN pizzas AS p
    ON p.pizza_type_id = pt.pizza_type_id
JOIN order_details AS od
    ON od.pizza_id = p.pizza_id
GROUP BY pt.name
ORDER BY gross_sales DESC, pt.name ASC
LIMIT 3;
