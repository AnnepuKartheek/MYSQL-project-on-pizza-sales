# Pizza Sales Analysis | MySQL

## Project Overview

A SQL portfolio project that analyses pizza sales data to answer practical business questions about order volume, revenue, product performance, category contribution and customer ordering patterns.

## Business Questions

- How many orders were placed and how many pizzas were sold?
- What is the total revenue?
- Which pizza types and sizes perform best?
- Which categories contribute most to sales?
- At what times are orders most frequent?
- What is the average number of pizzas sold per day?
- How does revenue change over time?

## Database Schema

The analysis queries use four related tables:

| Table | Role | Key fields used |
|---|---|---|
| `orders` | Order header | `order_id`, `order_date`, `order_time` |
| `order_details` | Items in each order | `order_details_id`, `order_id`, `pizza_id`, `quantity` |
| `pizzas` | Pizza size and price | `pizza_id`, `pizza_type_id`, `size`, `price` |
| `pizza_types` | Pizza names and categories | `pizza_type_id`, `name`, `category` |

## Tools and SQL Concepts

- MySQL and MySQL Workbench
- SELECT, filtering, sorting and aggregation
- INNER JOIN across related tables
- GROUP BY and HAVING
- Date and time functions
- Common table expressions (CTEs)
- Window functions for ranking and contribution analysis

## Revenue Calculation

Revenue is calculated from item quantity multiplied by the listed pizza price:

```sql
SUM(order_details.quantity * pizzas.price)
```

## How to Run

1. Download and extract `pizza_sales.zip`.
2. Create or select a MySQL database.
3. Import the four dataset tables.
4. Open `Pizza sales project on MYSQL.sql` in MySQL Workbench.
5. Run the queries after confirming the table and column names.
6. Run `data_quality_checks.sql` to inspect the imported data before interpreting results.
7. Review `advanced_queries.sql` for additional analysis patterns.

## Repository Contents

- `Pizza sales project on MYSQL.sql` — core analysis queries
- `advanced_queries.sql` — additional trend, contribution and ranking queries
- `data_quality_checks.sql` — checks for duplicate keys, orphan records, missing values and invalid quantities/prices
- `pizza_sales.zip` — dataset archive
- `README.md` — project documentation

## Data Validation

The `data_quality_checks.sql` script provides read-only checks for table row counts, duplicate identifiers, unmatched foreign keys, missing values, non-positive quantities/prices and date coverage. Empty result sets in the exception queries indicate that no rows were flagged by those checks. Run the checks on your imported copy before using the analysis outputs.

## Portfolio Improvements

- Add screenshots or exported result tables for key queries.
- Include an ER diagram showing primary and foreign keys.
- Summarise three to five findings using actual query outputs.
- Add query comments explaining the business purpose of each analysis.

---
*The README describes the query logic and schema. Numerical business findings should be added only after executing the queries against the supplied dataset.*