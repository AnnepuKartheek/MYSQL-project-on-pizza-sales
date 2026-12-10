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
