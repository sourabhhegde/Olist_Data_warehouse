CREATE DATABASE IF NOT EXISTS olist_silver;
USE olist_silver;

-- 1. Customers Table DDL
DROP TABLE IF EXISTS silver_customers;

CREATE TABLE silver_customers (
    customer_id VARCHAR(32) NOT NULL,
    customer_unique_id VARCHAR(32) NOT NULL,
    customer_zip_code_prefix CHAR(5),
    customer_city VARCHAR(100),
    customer_state CHAR(2),
    dwh_created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (customer_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;