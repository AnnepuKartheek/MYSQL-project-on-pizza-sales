# SQL Query Catalogue

This guide explains what each script returns, the level of detail in its result, and how to interpret it. It documents the queries in this repository; it does not claim that the SQL has been executed or that numerical findings have been verified.

## Core business queries

| Query | Business question | Result grain | Interpretation |
|---|---|---|---|
| 1 | How many orders were placed? | One overall row | Counts order-header rows in `orders`. |
| 2 | What are total gross sales? | One overall row | Sums quantity multiplied by listed menu price. |
| 3 | Which pizza SKU has the highest listed price? | One pizza type and size | Returns the highest-priced size/SKU, not necessarily the best-selling pizza. |
| 4 | Which size sells the most units? | One size | Ranks sizes by total pizza quantity. |
| 5 | What are the top five pizza types by units? | One pizza type | Ranks pizza types by quantity sold. |
| 6 | How many pizzas are sold in each category? | One category | Compares category-level unit volume. |
| 7 | How does order volume vary by hour? | One hour | Counts order headers by hour, not pizza line items. |
| 8 | How many pizza varieties are in each category? | One category | Counts pizza-type records in the catalogue; it is not a sales measure. |
| 9 | What is the average number of pizzas sold per active order date? | One overall row | Aggregates quantity by date first, then averages those daily totals. |
| 10 | Which three pizza types generate the highest gross sales? | One pizza type | Ranks by listed-price gross sales, not by unit volume. |

## Advanced business queries

| Query | Business question | Result grain | Interpretation |
|---|---|---|---|
| 1 | What is the daily gross-sales trend? | One calendar date | Useful for identifying daily peaks and dips. |
| 2 | What share of gross sales comes from each category? | One category | Category gross sales divided by total gross sales. |
| 3 | How do pizza types rank by gross sales? | One pizza type | Uses `DENSE_RANK()`; tied values share a rank. |
| 4 | What is the monthly gross-sales trend? | One calendar month | Groups dates into year-month periods. |
| 5 | What is average order value (AOV)? | One overall row | Calculates order-level gross sales first, then averages orders. |
| 6 | How does gross sales vary by weekday? | One weekday | Shows total gross sales by weekday; it is not an average per order. |
| 7 | What is each month's share and cumulative contribution? | One calendar month | Shows monthly share of total gross sales and a running cumulative total. |
| 8 | Which weekdays have higher AOV? | One weekday | Each order contributes once to the weekday average. |
| 9 | Which hours generate orders, units and gross sales? | One hour | Builds order-level totals before aggregating by hour to avoid inflated order counts. |
| 10 | Which pizza sizes contribute most to sales? | One size | Includes units, distinct orders containing that size, gross sales and sales share. |

## Data-quality checks

Run `data_quality_checks.sql` after importing the four tables. The checks are diagnostic result sets, not automatic fixes.

- **Table completeness:** row counts and missing or blank required fields.
- **Uniqueness:** duplicate order IDs, order-detail IDs, pizza IDs and pizza-type IDs.
- **Referential integrity:** order details without an order, order details without a pizza, and pizzas without a pizza type.
- **Measure validity:** zero or negative quantities, non-whole quantities, and missing or non-positive prices.
- **Coverage:** first and last order dates and number of distinct order dates.

Review returned rows before making corrections. A check returning records indicates items to investigate; it does not by itself prove that a row should be deleted.

## Metric definitions and common pitfalls

### Gross sales

```sql
SUM(order_details.quantity * pizzas.price)
```

This uses listed menu prices. It is not net revenue because discounts, taxes, refunds and other adjustments are not represented in this calculation. The dataset currency is not specified in this project documentation.

### Average order value

Calculate one gross-sales total per distinct order, then average those order totals. Do not average pizza-line values: orders can contain multiple lines.

### Orders versus order lines versus pizzas

- **Orders:** count order headers or distinct `order_id` values.
- **Order lines:** count rows in `order_details`.
- **Pizzas sold:** sum `order_details.quantity`.

These answer different business questions and should not be used interchangeably.

### Sales share

Calculate the relevant group total first, then divide by the overall total. The window-function queries use `SUM(...) OVER ()` to obtain the overall denominator.

## Suggested execution sequence

1. Create the tables using `schema.sql`.
2. Import parent tables before dependent tables: `pizza_types`, `pizzas`, `orders`, then `order_details`.
3. Run `data_quality_checks.sql` and review any exceptions.
4. Run the core queries in `Pizza sales project on MYSQL.sql`.
5. Run `advanced_queries.sql` for deeper trend, ranking and contribution analysis.
6. Save selected result sets and write conclusions only after checking the actual outputs.

**Compatibility:** MySQL 8.0 or later is recommended for the CTE and window-function queries.
