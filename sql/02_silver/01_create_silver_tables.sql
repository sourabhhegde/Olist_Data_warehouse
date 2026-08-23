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

USE olist_silver;
DROP TABLE IF EXISTS silver_orders;

CREATE TABLE silver_orders (
    order_id VARCHAR(32) NOT NULL,
    customer_id VARCHAR(32) NOT NULL,
    order_status VARCHAR(20),
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME,
    dwh_created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;



DROP TABLE IF EXISTS silver_order_items;

CREATE TABLE silver_order_items (
    order_id VARCHAR(32) NOT NULL,
    order_item_id INT NOT NULL,
    product_id VARCHAR(32) NOT NULL,
    seller_id VARCHAR(32) NOT NULL,
    shipping_limit_date DATETIME,
    price DECIMAL(10, 2),
    freight_value DECIMAL(10, 2),
    dwh_created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (order_id, order_item_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;



USE olist_silver;

DROP TABLE IF EXISTS silver_products;

CREATE TABLE silver_products (
    product_id VARCHAR(32) NOT NULL,
    product_category_name VARCHAR(100),
    product_name_lenght INT,
    product_description_lenght INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT,
    dwh_created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


USE olist_silver;

DROP TABLE IF EXISTS silver_sellers;

CREATE TABLE silver_sellers (
    seller_id VARCHAR(32) NOT NULL,
    seller_zip_code_prefix CHAR(5),
    seller_city VARCHAR(100),
    seller_state CHAR(2),
    dwh_created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (seller_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


USE olist_silver;

DROP TABLE IF EXISTS silver_geolocation;

CREATE TABLE silver_geolocation (
    geolocation_id INT AUTO_INCREMENT,
    geolocation_zip_code_prefix CHAR(5) NOT NULL,
    geolocation_lat DECIMAL(10, 8),
    geolocation_lng DECIMAL(11, 8),
    geolocation_city VARCHAR(100),
    geolocation_state CHAR(2),
    dwh_created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (geolocation_id),
    INDEX idx_zip_prefix (geolocation_zip_code_prefix)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


USE olist_silver;

DROP TABLE IF EXISTS silver_order_payments;

CREATE TABLE silver_order_payments (
    order_id VARCHAR(32) NOT NULL,
    payment_sequential INT NOT NULL,
    payment_type VARCHAR(20),
    payment_installments INT,
    payment_value DECIMAL(10, 2),
    dwh_created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (order_id, payment_sequential)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


USE olist_silver;

DROP TABLE IF EXISTS silver_order_reviews;

CREATE TABLE silver_order_reviews (
    review_id VARCHAR(32) NOT NULL,
    order_id VARCHAR(32) NOT NULL,
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date DATETIME,
    review_answer_timestamp DATETIME,
    dwh_created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (review_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

USE olist_silver;

DROP TABLE IF EXISTS silver_product_category_name_translation;

CREATE TABLE silver_product_category_name_translation (
    product_category_name VARCHAR(100) NOT NULL,
    product_category_name_english VARCHAR(100) NOT NULL,
    dwh_created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (product_category_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


USE olist_silver;

DROP TABLE IF EXISTS etl_pipeline_log;

CREATE TABLE etl_pipeline_log (
  log_id INT NOT NULL AUTO_INCREMENT,
  batch_id VARCHAR(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  layer_name VARCHAR(20) COLLATE utf8mb4_unicode_ci DEFAULT 'BRONZE',
  table_name VARCHAR(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  start_time DATETIME(3) NOT NULL,
  end_time DATETIME(3) DEFAULT NULL,
  duration_seconds DECIMAL(10,3) DEFAULT NULL,
  rows_loaded INT DEFAULT 0,
  status VARCHAR(20) COLLATE utf8mb4_unicode_ci DEFAULT 'RUNNING',
  PRIMARY KEY (log_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;