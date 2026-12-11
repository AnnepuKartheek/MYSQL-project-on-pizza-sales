# Database Schema and Metric Definitions

## Table grain and relationships

| Table | Grain | Key fields |
|---|---|---|
| `orders` | One row per order | `order_id` (primary key), `order_date`, `order_time` |
| `order_details` | One row per pizza line in an order | `order_details_id` (primary key), `order_id`, `pizza_id`, `quantity` |
| `pizzas` | One row per pizza size/SKU | `pizza_id` (primary key), `pizza_type_id`, `size`, `price` |
| `pizza_types` | One row per pizza type | `pizza_type_id` (primary key), `name`, `category`, `ingredients` |

## Relationship map

```mermaid
erDiagram
    orders ||--o{ order_details : contains
    pizzas ||--o{ order_details : appears_in
    pizza_types ||--o{ pizzas : defines
```

## Core metric definitions

| Metric | Definition | SQL logic |
|---|---|---|
| Total orders | Number of order headers | `COUNT(*)` from `orders` |
| Pizzas sold | Total item quantity | `SUM(order_details.quantity)` |
| Revenue | Gross sales based on listed unit price | `SUM(quantity * price)` |
| Average order value | Average revenue per distinct order | Calculate order-level revenue first, then `AVG` |
| Category revenue share | Category revenue divided by total revenue | Category aggregation plus `SUM(revenue) OVER ()` |

## Important interpretation notes

- Join `orders` to `order_details` using `order_id`.
- Join `order_details` to `pizzas` using `pizza_id`.
- Join `pizzas` to `pizza_types` using `pizza_type_id`.
- Use `SUM(quantity)` when measuring units sold. Counting detail rows measures line items, not individual pizzas.
- Revenue in this project is calculated from listed menu price multiplied by quantity. It should not be described as net revenue unless discounts, taxes, refunds and other adjustments are included in the data.
- The dataset's currency is not assumed here; retain the source dataset's unit unless it is explicitly documented.

## Suggested analysis sequence

1. Import the four source tables.
2. Run `data_quality_checks.sql` and investigate flagged rows.
3. Run the core questions in `Pizza sales project on MYSQL.sql`.
4. Run the time-series, ranking and contribution queries in `advanced_queries.sql`.
5. Export selected result sets and summarise business implications in the project README.

## Additional analysis metrics

| Metric | Definition | SQL approach |
|---|---|---|
| Monthly sales share | A month's gross sales as a percentage of all months' gross sales | Monthly CTE plus `SUM(gross_sales) OVER ()` |
| Cumulative monthly gross sales | Running total of gross sales in calendar-month order | `SUM(gross_sales) OVER (ORDER BY order_month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)` |
| Weekday average order value | Average gross sales per distinct order for each weekday | Calculate order-level gross sales first, then average by weekday |
| Weekday order count | Number of distinct order headers for each weekday | Count rows in the order-level CTE grouped by weekday |

For weekday average order value, each order must contribute once to the average. Do not average individual pizza-line values, because an order may contain multiple lines.


## Additional business views

| View | Business question | Calculation notes |
|---|---|---|
| Hourly sales performance | Which hours generate the most orders, units and gross sales? | Aggregate to one row per order before counting orders or averaging order value. |
| Sales by pizza size | Which sizes contribute most to units and gross sales? | Summarise quantity and listed-price gross sales by size; order count is distinct orders containing that size. |

These are analytical queries, not precomputed findings. Run them against the imported dataset before reporting numerical conclusions.
