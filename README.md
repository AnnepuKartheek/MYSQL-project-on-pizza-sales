# Pizza Sales Analysis | MySQL

A SQL portfolio project that turns a relational pizza-sales dataset into business-focused summaries. The scripts cover order volume, gross sales, product mix, category contribution, time trends and data-quality checks.

## Business Questions

- How many orders were placed and how many pizzas were sold?
- What is gross sales based on listed menu prices?
- Which pizza types, sizes and categories contribute most to sales?
- When are orders most frequent, and how does gross sales vary by day and month?
- What is the average gross sales value per order?
- Are there duplicate keys, missing values or unmatched relationships to investigate?

## Database Schema

| Table | Grain | Key fields |
|---|---|---|
| `orders` | One row per order | `order_id`, `order_date`, `order_time` |
| `order_details` | One row per pizza line | `order_details_id`, `order_id`, `pizza_id`, `quantity` |
| `pizzas` | One row per size/SKU | `pizza_id`, `pizza_type_id`, `size`, `price` |
| `pizza_types` | One row per pizza type | `pizza_type_id`, `name`, `category` |

### Relationships

```mermaid
erDiagram
    orders ||--o{ order_details : contains
    pizzas ||--o{ order_details : appears_in
    pizza_types ||--o{ pizzas : defines
```

## Query Guide

| Script | Purpose | Main SQL concepts |
|---|---|---|
| `Pizza sales project on MYSQL.sql` | Core sales and product questions | SELECT, JOIN, GROUP BY, aggregation |
| `advanced_queries.sql` | Daily/monthly trends, category share, rankings, average order value, weekday patterns and cumulative sales | CTEs, date functions, window functions |
| `data_quality_checks.sql` | Checks identifiers, relationships, missing values, measures and date coverage | COUNT, GROUP BY, validation filters |
| `SCHEMA_AND_METRICS.md` | Table grain, relationships and metric definitions | Data modelling and metric documentation |
| `schema.sql` | Creates the four related tables with primary and foreign keys | DDL, relational modelling and constraints |

## Detailed Query Documentation

See [SQL_QUERY_CATALOGUE.md](SQL_QUERY_CATALOGUE.md) for a business-question-by-business-question guide to the core and advanced queries, result grain, metric interpretation, data-quality checks and common SQL analysis pitfalls.

## SQL Concepts Demonstrated

- Filtering, sorting, aggregation and conditional analysis.
- INNER JOIN across related tables.
- GROUP BY and HAVING.
- Date and time functions.
- Common table expressions (CTEs).
- Window functions, including `DENSE_RANK()`, running totals and percentage-of-total calculations.
- Data validation for duplicate identifiers, missing values, invalid measures and referential integrity across the four related tables.

## Metric Definition and Interpretation

Gross sales are calculated from listed menu price multiplied by item quantity:

```sql
SUM(order_details.quantity * pizzas.price)
```

This is not net revenue: the calculation does not account for discounts, taxes, refunds or other adjustments. The dataset's currency is not assumed. Use `SUM(quantity)` for pizzas sold; counting detail rows measures line items, not individual pizzas.

## How to Run

1. Download and extract `pizza_sales.zip`.
2. Open `schema.sql` in MySQL Workbench and execute it to create the database and four related tables. Review the source CSV headers first; adjust column names or types if your files differ.
3. Import the CSV data into the tables in this order: `pizza_types`, `pizzas`, `orders`, then `order_details`. This order respects the foreign-key dependencies.
4. Confirm table and column names against `SCHEMA_AND_METRICS.md`.
5. Run `data_quality_checks.sql` and investigate any flagged records.
6. Run `Pizza sales project on MYSQL.sql` for the core business questions.
7. Run `advanced_queries.sql` for trends, rankings, category contribution, cumulative monthly gross sales, weekday average order value, hourly sales performance and sales by pizza size.

MySQL 8.0 or later is recommended for CTEs and window functions.

## Repository Contents

- `Pizza sales project on MYSQL.sql` — core business analysis queries.
- `advanced_queries.sql` — additional trend and ranking queries.
- `data_quality_checks.sql` — data validation queries.
- `SCHEMA_AND_METRICS.md` — schema and metric documentation.
- `schema.sql` — executable table definitions and relational constraints.
- `pizza_sales.zip` — source dataset archive.

## Results and Reproducibility

The README intentionally does not publish numerical business findings until the SQL scripts have been executed against the imported dataset and the results have been checked. This keeps the documented conclusions traceable to actual query outputs.

---
*Portfolio focus: SQL, relational data modelling, business analysis, data validation and reporting.*
