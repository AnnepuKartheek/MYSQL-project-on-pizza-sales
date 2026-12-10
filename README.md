# Pizza Sales Analysis | MySQL

A SQL portfolio project that explores pizza sales data through relational queries. It covers order volume, product performance, category contribution, sales trends and data quality checks.

## Business Questions

- How many orders were placed and how many pizzas were sold?
- What is the gross sales value based on listed menu prices?
- Which pizza types and sizes are most popular?
- Which categories contribute most to sales?
- At what times are orders most frequent?
- What is the average number of pizzas sold per day?
- How do sales change by day, month and weekday?

## Database Schema

The project uses four related tables.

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

## SQL Concepts Demonstrated

- SELECT, filtering, sorting and aggregation.
- INNER JOIN across related tables.
- GROUP BY and HAVING.
- Date and time functions.
- Common table expressions (CTEs).
- Window functions, including `DENSE_RANK()` and window aggregates.
- Data validation queries for keys, missing values and invalid measures.

## Revenue Definition

Gross sales are calculated using the listed menu price multiplied by item quantity:

```sql
SUM(order_details.quantity * pizzas.price)
```

This is not net revenue: the available calculation does not account for discounts, taxes, refunds or other adjustments. The dataset's currency is not assumed.

## Repository Contents

- `Pizza sales project on MYSQL.sql` — core business analysis queries.
- `advanced_queries.sql` — daily/monthly trends, category contribution, ranking, average order value and weekday analysis.
- `data_quality_checks.sql` — checks for row counts, duplicate identifiers, unmatched keys, missing values, quantities, prices and date coverage.
- `SCHEMA_AND_METRICS.md` — table grain, relationships and metric definitions.
- `pizza_sales.zip` — dataset archive.

## How to Run

1. Download and extract `pizza_sales.zip`.
2. Create or select a MySQL database.
3. Import the four source tables and confirm their column names.
4. Open `Pizza sales project on MYSQL.sql` in MySQL Workbench and execute the core queries.
5. Run `data_quality_checks.sql` and investigate any flagged records.
6. Run `advanced_queries.sql` for additional analysis.

The scripts are written for MySQL; CTEs and window functions require MySQL 8.0 or later.

## Data Quality and Interpretation

The quality-check script is designed to flag duplicate identifiers, unmatched foreign keys, missing values, non-positive quantities/prices and date coverage. Review its outputs on the imported dataset before relying on analysis results.

No numerical business findings are included here until the queries have been executed against the supplied data and the outputs have been checked.

---
*Portfolio focus: SQL querying, relational data, business questions, data validation and analytical reasoning.*
