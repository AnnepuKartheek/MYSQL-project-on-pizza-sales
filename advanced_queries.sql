-- Additional business analysis queries for the pizza sales dataset.
-- MySQL 8.0+ recommended for CTEs and window functions.

-- 1. Daily revenue trend
SELECT
    o.order_date,
    ROUND(SUM(od.quantity * p.price), 2) AS daily_revenue
FROM orders AS o
JOIN order_details AS od ON od.order_id = o.order_id
JOIN pizzas AS p ON p.pizza_id = od.pizza_id
GROUP BY o.order_date
ORDER BY o.order_date;

-- 2. Revenue contribution by pizza category
WITH category_revenue AS (
    SELECT
        pt.category,
        SUM(od.quantity * p.price) AS revenue
    FROM pizza_types AS pt
    JOIN pizzas AS p ON p.pizza_type_id = pt.pizza_type_id
    JOIN order_details AS od ON od.pizza_id = p.pizza_id
    GROUP BY pt.category
)
SELECT
    category,
    ROUND(revenue, 2) AS revenue,
    ROUND(100.0 * revenue / SUM(revenue) OVER (), 2) AS revenue_share_pct
FROM category_revenue
ORDER BY revenue DESC;

-- 3. Rank pizza types by revenue
WITH pizza_revenue AS (
    SELECT
        pt.name AS pizza_name,
        SUM(od.quantity * p.price) AS revenue
    FROM pizza_types AS pt
    JOIN pizzas AS p ON p.pizza_type_id = pt.pizza_type_id
    JOIN order_details AS od ON od.pizza_id = p.pizza_id
    GROUP BY pt.name
)
SELECT
    pizza_name,
    ROUND(revenue, 2) AS revenue,
    DENSE_RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM pizza_revenue
ORDER BY revenue_rank, pizza_name;

-- 4. Monthly revenue trend
SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
    ROUND(SUM(od.quantity * p.price), 2) AS monthly_revenue
FROM orders AS o
JOIN order_details AS od ON od.order_id = o.order_id
JOIN pizzas AS p ON p.pizza_id = od.pizza_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY order_month;

-- 5. Average revenue per order (average order value)
WITH order_revenue AS (
    SELECT
        o.order_id,
        SUM(od.quantity * p.price) AS revenue
    FROM orders AS o
    JOIN order_details AS od ON od.order_id = o.order_id
    JOIN pizzas AS p ON p.pizza_id = od.pizza_id
    GROUP BY o.order_id
)
SELECT
    ROUND(AVG(revenue), 2) AS average_order_value
FROM order_revenue;

-- 6. Revenue by day of week
SELECT
    DAYNAME(o.order_date) AS day_of_week,
    DAYOFWEEK(o.order_date) AS weekday_number,
    ROUND(SUM(od.quantity * p.price), 2) AS revenue
FROM orders AS o
JOIN order_details AS od ON od.order_id = o.order_id
JOIN pizzas AS p ON p.pizza_id = od.pizza_id
GROUP BY DAYNAME(o.order_date), DAYOFWEEK(o.order_date)
ORDER BY weekday_number;

-- 7. Monthly gross sales share and cumulative gross sales
-- Useful for understanding each month's contribution and year-to-date progress.
WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
        SUM(od.quantity * p.price) AS gross_sales
    FROM orders AS o
    JOIN order_details AS od ON od.order_id = o.order_id
    JOIN pizzas AS p ON p.pizza_id = od.pizza_id
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT
    order_month,
    ROUND(gross_sales, 2) AS gross_sales,
    ROUND(100.0 * gross_sales / SUM(gross_sales) OVER (), 2) AS sales_share_pct,
    ROUND(
        SUM(gross_sales) OVER (
            ORDER BY order_month
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ),
        2
    ) AS cumulative_gross_sales
FROM monthly_sales
ORDER BY order_month;


-- 8. Average order value by day of week
-- Calculate revenue per order first so each order contributes once to the average.
WITH order_revenue AS (
    SELECT
        o.order_id,
        o.order_date,
        DAYNAME(o.order_date) AS day_of_week,
        DAYOFWEEK(o.order_date) AS weekday_number,
        SUM(od.quantity * p.price) AS gross_sales
    FROM orders AS o
    JOIN order_details AS od ON od.order_id = o.order_id
    JOIN pizzas AS p ON p.pizza_id = od.pizza_id
    GROUP BY o.order_id, o.order_date
)
SELECT
    day_of_week,
    weekday_number,
    COUNT(*) AS order_count,
    ROUND(AVG(gross_sales), 2) AS average_order_value,
    ROUND(SUM(gross_sales), 2) AS total_gross_sales
FROM order_revenue
GROUP BY day_of_week, weekday_number
ORDER BY weekday_number;


-- 9. Hourly sales performance
-- Aggregate to one row per order first, so order_count is not inflated by pizza lines.
WITH order_revenue AS (
    SELECT
        o.order_id,
        HOUR(o.order_time) AS order_hour,
        SUM(od.quantity * p.price) AS gross_sales,
        SUM(od.quantity) AS pizzas_sold
    FROM orders AS o
    JOIN order_details AS od ON od.order_id = o.order_id
    JOIN pizzas AS p ON p.pizza_id = od.pizza_id
    GROUP BY o.order_id, HOUR(o.order_time)
)
SELECT
    order_hour,
    COUNT(*) AS order_count,
    SUM(pizzas_sold) AS pizzas_sold,
    ROUND(SUM(gross_sales), 2) AS gross_sales,
    ROUND(AVG(gross_sales), 2) AS average_order_value
FROM order_revenue
GROUP BY order_hour
ORDER BY order_hour;


-- 10. Sales performance by pizza size
SELECT
    p.size,
    SUM(od.quantity) AS pizzas_sold,
    COUNT(DISTINCT od.order_id) AS orders_containing_size,
    ROUND(SUM(od.quantity * p.price), 2) AS gross_sales,
    ROUND(
        100.0 * SUM(od.quantity * p.price) /
        NULLIF(SUM(SUM(od.quantity * p.price)) OVER (), 0),
        2
    ) AS gross_sales_share_pct
FROM pizzas AS p
JOIN order_details AS od ON od.pizza_id = p.pizza_id
GROUP BY p.size
ORDER BY gross_sales DESC, p.size;
