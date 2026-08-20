/* 
=============================================================================
DATA WAREHOUSE BATCH LOAD WITH AUDIT LOGGING: BRONZE LAYER
Target Database: olist_bronze
=============================================================================
*/

USE olist_bronze;

-- Disable safety checks for high-speed bulk ingestion
SET autocommit = 0;
SET unique_checks = 0;
SET foreign_key_checks = 0;

-- 1. INITIALIZE BATCH METADATA
SET @batch_id = CONCAT('BATCH_', DATE_FORMAT(NOW(), '%Y%m%d_%H%i%s'));
SET @batch_start = NOW(3);

-- Log Overall Batch Start
INSERT INTO etl_pipeline_log (batch_id, layer_name, table_name, start_time, status)
VALUES (@batch_id, 'BRONZE', 'OVERALL_PIPELINE', @batch_start, 'RUNNING');
COMMIT;

SELECT CONCAT('🚀 STARTING BATCH: ', @batch_id) AS status;

-- -------------------------------------------------------------------------
-- 1. olist_customers
-- -------------------------------------------------------------------------
SET @t_start = NOW(3);

TRUNCATE TABLE olist_customers;
LOAD DATA LOCAL INFILE 'C:/Users/Admin/Documents/SQL_projects/Olist_warehouse_project/Datasets/olist_customers_dataset.csv'
INTO TABLE olist_customers
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(customer_id, customer_unique_id, customer_zip_code_prefix, customer_city, customer_state)
SET dwh_source_file = 'olist_customers_dataset.csv';

SET @t_end = NOW(3);
SET @t_rows = (SELECT COUNT(*) FROM olist_customers);

INSERT INTO etl_pipeline_log (batch_id, layer_name, table_name, start_time, end_time, duration_seconds, rows_loaded, status)
VALUES (@batch_id, 'BRONZE', 'olist_customers', @t_start, @t_end, TIMESTAMPDIFF(MICROSECOND, @t_start, @t_end)/1000000.0, @t_rows, 'SUCCESS');

-- -------------------------------------------------------------------------
-- 2. olist_geolocation
-- -------------------------------------------------------------------------
SET @t_start = NOW(3);

TRUNCATE TABLE olist_geolocation;
LOAD DATA LOCAL INFILE 'C:/Users/Admin/Documents/SQL_projects/Olist_warehouse_project/Datasets/olist_geolocation_dataset.csv'
INTO TABLE olist_geolocation
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(geolocation_zip_code_prefix, geolocation_lat, geolocation_lng, geolocation_city, geolocation_state)
SET dwh_source_file = 'olist_geolocation_dataset.csv';

SET @t_end = NOW(3);
SET @t_rows = (SELECT COUNT(*) FROM olist_geolocation);

INSERT INTO etl_pipeline_log (batch_id, layer_name, table_name, start_time, end_time, duration_seconds, rows_loaded, status)
VALUES (@batch_id, 'BRONZE', 'olist_geolocation', @t_start, @t_end, TIMESTAMPDIFF(MICROSECOND, @t_start, @t_end)/1000000.0, @t_rows, 'SUCCESS');

-- -------------------------------------------------------------------------
-- 3. olist_orders
-- -------------------------------------------------------------------------
SET @t_start = NOW(3);

TRUNCATE TABLE olist_orders;
LOAD DATA LOCAL INFILE 'C:/Users/Admin/Documents/SQL_projects/Olist_warehouse_project/Datasets/olist_orders_dataset.csv'
INTO TABLE olist_orders
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(order_id, customer_id, order_status, order_purchase_timestamp, order_approved_at, order_delivered_carrier_date, order_delivered_customer_date, order_estimated_delivery_date)
SET dwh_source_file = 'olist_orders_dataset.csv';

SET @t_end = NOW(3);
SET @t_rows = (SELECT COUNT(*) FROM olist_orders);

INSERT INTO etl_pipeline_log (batch_id, layer_name, table_name, start_time, end_time, duration_seconds, rows_loaded, status)
VALUES (@batch_id, 'BRONZE', 'olist_orders', @t_start, @t_end, TIMESTAMPDIFF(MICROSECOND, @t_start, @t_end)/1000000.0, @t_rows, 'SUCCESS');

-- -------------------------------------------------------------------------
-- 4. olist_order_items
-- -------------------------------------------------------------------------
SET @t_start = NOW(3);

TRUNCATE TABLE olist_order_items;
LOAD DATA LOCAL INFILE 'C:/Users/Admin/Documents/SQL_projects/Olist_warehouse_project/Datasets/olist_order_items_dataset.csv'
INTO TABLE olist_order_items
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(order_id, order_item_id, product_id, seller_id, shipping_limit_date, price, freight_value)
SET dwh_source_file = 'olist_order_items_dataset.csv';

SET @t_end = NOW(3);
SET @t_rows = (SELECT COUNT(*) FROM olist_order_items);

INSERT INTO etl_pipeline_log (batch_id, layer_name, table_name, start_time, end_time, duration_seconds, rows_loaded, status)
VALUES (@batch_id, 'BRONZE', 'olist_order_items', @t_start, @t_end, TIMESTAMPDIFF(MICROSECOND, @t_start, @t_end)/1000000.0, @t_rows, 'SUCCESS');

-- -------------------------------------------------------------------------
-- 5. olist_order_payments
-- -------------------------------------------------------------------------
SET @t_start = NOW(3);

TRUNCATE TABLE olist_order_payments;
LOAD DATA LOCAL INFILE 'C:/Users/Admin/Documents/SQL_projects/Olist_warehouse_project/Datasets/olist_order_payments_dataset.csv'
INTO TABLE olist_order_payments
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(order_id, payment_sequential, payment_type, payment_installments, payment_value)
SET dwh_source_file = 'olist_order_payments_dataset.csv';

SET @t_end = NOW(3);
SET @t_rows = (SELECT COUNT(*) FROM olist_order_payments);

INSERT INTO etl_pipeline_log (batch_id, layer_name, table_name, start_time, end_time, duration_seconds, rows_loaded, status)
VALUES (@batch_id, 'BRONZE', 'olist_order_payments', @t_start, @t_end, TIMESTAMPDIFF(MICROSECOND, @t_start, @t_end)/1000000.0, @t_rows, 'SUCCESS');

-- -------------------------------------------------------------------------
-- 6. olist_order_reviews
-- -------------------------------------------------------------------------
SET @t_start = NOW(3);

TRUNCATE TABLE olist_order_reviews;
LOAD DATA LOCAL INFILE 'C:/Users/Admin/Documents/SQL_projects/Olist_warehouse_project/Datasets/olist_order_reviews_dataset.csv'
INTO TABLE olist_order_reviews
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\r\n' IGNORE 1 LINES
(review_id, order_id, review_score, review_comment_title, review_comment_message, review_creation_date, review_answer_timestamp)
SET dwh_source_file = 'olist_order_reviews_dataset.csv';

SET @t_end = NOW(3);
SET @t_rows = (SELECT COUNT(*) FROM olist_order_reviews);

INSERT INTO etl_pipeline_log (batch_id, layer_name, table_name, start_time, end_time, duration_seconds, rows_loaded, status)
VALUES (@batch_id, 'BRONZE', 'olist_order_reviews', @t_start, @t_end, TIMESTAMPDIFF(MICROSECOND, @t_start, @t_end)/1000000.0, @t_rows, 'SUCCESS');

-- -------------------------------------------------------------------------
-- 7. olist_products
-- -------------------------------------------------------------------------
SET @t_start = NOW(3);

TRUNCATE TABLE olist_products;
LOAD DATA LOCAL INFILE 'C:/Users/Admin/Documents/SQL_projects/Olist_warehouse_project/Datasets/olist_products_dataset.csv'
INTO TABLE olist_products
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(product_id, product_category_name, product_name_lenght, product_description_lenght, product_photos_qty, product_weight_g, product_length_cm, product_height_cm, product_width_cm)
SET dwh_source_file = 'olist_products_dataset.csv';

SET @t_end = NOW(3);
SET @t_rows = (SELECT COUNT(*) FROM olist_products);

INSERT INTO etl_pipeline_log (batch_id, layer_name, table_name, start_time, end_time, duration_seconds, rows_loaded, status)
VALUES (@batch_id, 'BRONZE', 'olist_products', @t_start, @t_end, TIMESTAMPDIFF(MICROSECOND, @t_start, @t_end)/1000000.0, @t_rows, 'SUCCESS');

-- -------------------------------------------------------------------------
-- 8. olist_sellers
-- -------------------------------------------------------------------------
SET @t_start = NOW(3);

TRUNCATE TABLE olist_sellers;
LOAD DATA LOCAL INFILE 'C:/Users/Admin/Documents/SQL_projects/Olist_warehouse_project/Datasets/olist_sellers_dataset.csv'
INTO TABLE olist_sellers
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(seller_id, seller_zip_code_prefix, seller_city, seller_state)
SET dwh_source_file = 'olist_sellers_dataset.csv';

SET @t_end = NOW(3);
SET @t_rows = (SELECT COUNT(*) FROM olist_sellers);

INSERT INTO etl_pipeline_log (batch_id, layer_name, table_name, start_time, end_time, duration_seconds, rows_loaded, status)
VALUES (@batch_id, 'BRONZE', 'olist_sellers', @t_start, @t_end, TIMESTAMPDIFF(MICROSECOND, @t_start, @t_end)/1000000.0, @t_rows, 'SUCCESS');

-- -------------------------------------------------------------------------
-- 9. olist_product_category_name_translation
-- -------------------------------------------------------------------------
SET @t_start = NOW(3);

TRUNCATE TABLE olist_product_category_name_translation;
LOAD DATA LOCAL INFILE 'C:/Users/Admin/Documents/SQL_projects/Olist_warehouse_project/Datasets/product_category_name_translation.csv'
INTO TABLE olist_product_category_name_translation
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(product_category_name, product_category_name_english)
SET dwh_source_file = 'product_category_name_translation.csv';

SET @t_end = NOW(3);
SET @t_rows = (SELECT COUNT(*) FROM olist_product_category_name_translation);

INSERT INTO etl_pipeline_log (batch_id, layer_name, table_name, start_time, end_time, duration_seconds, rows_loaded, status)
VALUES (@batch_id, 'BRONZE', 'olist_product_category_name_translation', @t_start, @t_end, TIMESTAMPDIFF(MICROSECOND, @t_start, @t_end)/1000000.0, @t_rows, 'SUCCESS');

-- -------------------------------------------------------------------------
-- UPDATE OVERALL BATCH END LOG
-- -------------------------------------------------------------------------
SET @batch_end = NOW(3);
SET @total_rows = (SELECT SUM(rows_loaded) FROM etl_pipeline_log WHERE batch_id = @batch_id AND table_name != 'OVERALL_PIPELINE');

UPDATE etl_pipeline_log
SET end_time = @batch_end,
    duration_seconds = TIMESTAMPDIFF(MICROSECOND, @batch_start, @batch_end)/1000000.0,
    rows_loaded = @total_rows,
    status = 'SUCCESS'
WHERE batch_id = @batch_id AND table_name = 'OVERALL_PIPELINE';

COMMIT;
SET unique_checks = 1;
SET foreign_key_checks = 1;
SET autocommit = 1;

SELECT 'BRONZE LAYER INGESTION & AUDIT LOGGING COMPLETE' AS status;