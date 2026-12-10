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
