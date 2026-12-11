-- Pizza Sales Analysis | MySQL 8.0+ schema
-- Review the source CSV headers before importing. This schema follows the
-- column names documented in SCHEMA_AND_METRICS.md.
-- Import order: pizza_types, pizzas, orders, order_details.

CREATE DATABASE IF NOT EXISTS pizza_sales_db;
USE pizza_sales_db;

CREATE TABLE IF NOT EXISTS pizza_types (
    pizza_type_id VARCHAR(50) NOT NULL,
    name VARCHAR(150) NOT NULL,
    category VARCHAR(50) NOT NULL,
    ingredients TEXT,
    PRIMARY KEY (pizza_type_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS pizzas (
    pizza_id VARCHAR(50) NOT NULL,
    pizza_type_id VARCHAR(50) NOT NULL,
    size VARCHAR(20) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (pizza_id),
    CONSTRAINT fk_pizzas_pizza_type
        FOREIGN KEY (pizza_type_id)
        REFERENCES pizza_types (pizza_type_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS orders (
    order_id INT NOT NULL,
    order_date DATE NOT NULL,
    order_time TIME NOT NULL,
    PRIMARY KEY (order_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS order_details (
    order_details_id INT NOT NULL,
    order_id INT NOT NULL,
    pizza_id VARCHAR(50) NOT NULL,
    quantity INT NOT NULL,
    PRIMARY KEY (order_details_id),
    CONSTRAINT fk_order_details_order
        FOREIGN KEY (order_id)
        REFERENCES orders (order_id),
    CONSTRAINT fk_order_details_pizza
        FOREIGN KEY (pizza_id)
        REFERENCES pizzas (pizza_id)
) ENGINE=InnoDB;

-- After importing, run data_quality_checks.sql.
-- The schema enforces primary/foreign keys but does not impose business
-- assumptions such as positive prices/quantities; the quality script checks
-- those values so issues can be inspected rather than silently discarded.
