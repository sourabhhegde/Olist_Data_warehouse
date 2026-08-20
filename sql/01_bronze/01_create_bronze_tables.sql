-- =============================================================================
-- DATA WAREHOUSE SETUP: BRONZE LAYER (RAW INGESTION)
-- Target Database: olist_bronze
-- 
-- PRINCIPLES APPLIED:
-- 1. Permissive Types: All raw business fields use VARCHAR/TEXT to prevent
--    ingestion failure due to source schema or formatting errors.
-- 2. Zero Constraints: No Primary Keys, Foreign Keys, or Indexes exist here 
--    to maximize bulk insert performance (LOAD DATA INFILE).
-- 3. Technical Metadata: Every table includes `dwh_` columns for lineage/audit.
-- 4. Multi-Source Naming: Tables are prefixed with source system `olist_`.
-- =============================================================================

USE olist_bronze;

-- -----------------------------------------------------------------------------
-- 1. Table: olist_customers
-- Raw customer location and identity mapping.
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS olist_customers;
CREATE TABLE olist_customers (
    -- Business Fields (Raw Text)
    customer_id                 VARCHAR(255),
    customer_unique_id          VARCHAR(255),
    customer_zip_code_prefix    VARCHAR(50),
    customer_city               VARCHAR(255),
    customer_state              VARCHAR(50),
    dwh_load_date               DATETIME DEFAULT CURRENT_TIMESTAMP,
    dwh_source_file             VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 2. Table: olist_geolocation
-- Raw geographic coordinates for Brazilian zip codes.
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS olist_geolocation;
CREATE TABLE olist_geolocation (
    -- Business Fields (Raw Text)
    geolocation_zip_code_prefix VARCHAR(50),
    geolocation_lat             VARCHAR(100),
    geolocation_lng             VARCHAR(100),
    geolocation_city            VARCHAR(255),
    geolocation_state           VARCHAR(50),
    dwh_load_date               DATETIME DEFAULT CURRENT_TIMESTAMP,
    dwh_source_file             VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 3. Table: olist_orders
-- Core transaction header tracking order status and lifecycle timestamps.
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS olist_orders;
CREATE TABLE olist_orders (
    -- Business Fields (Raw Text)
    order_id                    VARCHAR(255),
    customer_id                 VARCHAR(255),
    order_status                VARCHAR(100),
    order_purchase_timestamp    VARCHAR(100),
    order_approved_at           VARCHAR(100),
    order_delivered_carrier_date VARCHAR(100),
    order_delivered_customer_date VARCHAR(100),
    order_estimated_delivery_date VARCHAR(100),
    dwh_load_date               DATETIME DEFAULT CURRENT_TIMESTAMP,
    dwh_source_file             VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 4. Table: olist_order_items
-- Order line item details linking orders, products, and sellers.
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS olist_order_items;
CREATE TABLE olist_order_items (
    -- Business Fields (Raw Text)
    order_id                    VARCHAR(255),
    order_item_id               VARCHAR(50),
    product_id                  VARCHAR(255),
    seller_id                   VARCHAR(255),
    shipping_limit_date         VARCHAR(100),
    price                       VARCHAR(100),
    freight_value               VARCHAR(100),
    dwh_load_date               DATETIME DEFAULT CURRENT_TIMESTAMP,
    dwh_source_file             VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 5. Table: olist_order_payments
-- Transaction payment options, installments, and amounts.
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS olist_order_payments;
CREATE TABLE olist_order_payments (
    -- Business Fields (Raw Text)
    order_id                    VARCHAR(255),
    payment_sequential          VARCHAR(50),
    payment_type                VARCHAR(100),
    payment_installments        VARCHAR(50),
    payment_value               VARCHAR(100),
    dwh_load_date               DATETIME DEFAULT CURRENT_TIMESTAMP,
    dwh_source_file             VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 6. Table: olist_order_reviews
-- Customer ratings, comment titles, and review body messages.
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS olist_order_reviews;
CREATE TABLE olist_order_reviews (
    -- Business Fields (Raw Text)
    review_id                   VARCHAR(255),
    order_id                    VARCHAR(255),
    review_score                VARCHAR(50),
    review_comment_title        TEXT,
    review_comment_message      TEXT,
    review_creation_date        VARCHAR(100),
    review_answer_timestamp     VARCHAR(100),
    dwh_load_date               DATETIME DEFAULT CURRENT_TIMESTAMP,
    dwh_source_file             VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 7. Table: olist_products
-- Product catalog parameters (category, physical dimensions, photo count).
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS olist_products;
CREATE TABLE olist_products (
    -- Business Fields (Raw Text)
    product_id                  VARCHAR(255),
    product_category_name       VARCHAR(255),
    product_name_lenght         VARCHAR(50),
    product_description_lenght  VARCHAR(50),
    product_photos_qty          VARCHAR(50),
    product_weight_g            VARCHAR(50),
    product_length_cm           VARCHAR(50),
    product_height_cm           VARCHAR(50),
    product_width_cm            VARCHAR(50),
    dwh_load_date               DATETIME DEFAULT CURRENT_TIMESTAMP,
    dwh_source_file             VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 8. Table: olist_sellers
-- Merchant location details.
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS olist_sellers;
CREATE TABLE olist_sellers (
    -- Business Fields (Raw Text)
    seller_id                   VARCHAR(255),
    seller_zip_code_prefix      VARCHAR(50),
    seller_city                 VARCHAR(255),
    seller_state                VARCHAR(50),
    dwh_load_date               DATETIME DEFAULT CURRENT_TIMESTAMP,
    dwh_source_file             VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- -----------------------------------------------------------------------------
-- 9. Table: olist_product_category_name_translation
-- Lookup table translating Portuguese category names to English.
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS olist_product_category_name_translation;
CREATE TABLE olist_product_category_name_translation (
    -- Business Fields (Raw Text)
    product_category_name         VARCHAR(255),
    product_category_name_english VARCHAR(255),
    dwh_load_date                 DATETIME DEFAULT CURRENT_TIMESTAMP,
    dwh_source_file               VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


/* =============================================================================
SYSTEM TABLE: ETL PIPELINE AUDIT LOG
Tracks execution metrics, batch execution times, and row counts.
============================================================================= */
DROP TABLE IF EXISTS etl_pipeline_log;
CREATE TABLE etl_pipeline_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    batch_id VARCHAR(50) NOT NULL,
    layer_name VARCHAR(20) DEFAULT 'BRONZE',
    table_name VARCHAR(100) NOT NULL,
    start_time DATETIME(3) NOT NULL,
    end_time DATETIME(3),
    duration_seconds DECIMAL(10,3),
    rows_loaded INT DEFAULT 0,
    status VARCHAR(20) DEFAULT 'RUNNING'
);