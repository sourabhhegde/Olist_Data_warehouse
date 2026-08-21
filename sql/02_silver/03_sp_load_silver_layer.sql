USE olist_silver;

DROP PROCEDURE IF EXISTS sp_load_silver_layer;

CREATE PROCEDURE sp_load_silver_layer(IN p_batch_id VARCHAR(50))
BEGIN

    DECLARE v_curr_table VARCHAR(100);
    DECLARE v_start_time DATETIME(3);
    DECLARE v_end_time DATETIME(3);
    DECLARE v_rows INT DEFAULT 0;
    DECLARE v_error_msg TEXT;


    -- Shared variables for logging step state -- Global Error Handler: Logs failure for active table and terminates procedure execution
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_error_msg = MESSAGE_TEXT;
        SET v_end_time = NOW(3);
        
        -- Update the running log record to FAILED status
        UPDATE olist_silver.etl_pipeline_log 
        SET end_time = v_end_time,
            duration_seconds = TIMESTAMPDIFF(MICROSECOND, start_time, v_end_time) / 1000000.0,
            status = 'FAILED'
        WHERE batch_id = p_batch_id 
          AND table_name = v_curr_table 
          AND status = 'RUNNING';
          
        RESIGNAL;
    END;

    IF p_batch_id IS NULL THEN
    SET p_batch_id = CONCAT('batch_', DATE_FORMAT(NOW(), '%Y%m%d_%H%i%s'));
    END IF;

    /* 1. silver_customers */
    SET v_curr_table = 'silver_customers';
    SET v_start_time = NOW(3);

    INSERT INTO olist_silver.etl_pipeline_log (batch_id, layer_name, table_name, start_time, status) 
    VALUES (p_batch_id, 'SILVER', v_curr_table, v_start_time, 'RUNNING');

    TRUNCATE TABLE olist_silver.silver_customers;

    INSERT INTO olist_silver.silver_customers (
        customer_id, customer_unique_id, customer_zip_code_prefix, customer_city, customer_state, dwh_created_at
    )
    WITH deduplicated_customers AS (
        SELECT 
            TRIM(customer_id) AS customer_id,
            TRIM(customer_unique_id) AS customer_unique_id,
            LPAD(TRIM(customer_zip_code_prefix), 5, '0') AS customer_zip_code_prefix,
            LOWER(TRIM(customer_city)) AS customer_city,
            UPPER(TRIM(customer_state)) AS customer_state,
            ROW_NUMBER() OVER (
                PARTITION BY TRIM(customer_id) 
                ORDER BY (CASE WHEN customer_zip_code_prefix IS NOT NULL AND customer_city IS NOT NULL THEN 1 ELSE 2 END)
            ) AS row_num
        FROM olist_bronze.olist_customers
        WHERE customer_id IS NOT NULL AND TRIM(customer_id) != ''
          AND customer_unique_id IS NOT NULL AND TRIM(customer_unique_id) != ''
    )
    SELECT customer_id, customer_unique_id, customer_zip_code_prefix, customer_city, customer_state, NOW()
    FROM deduplicated_customers
    WHERE row_num = 1;

    SET v_rows = ROW_COUNT();
    SET v_end_time = NOW(3);

    UPDATE olist_silver.etl_pipeline_log 
    SET end_time = v_end_time, duration_seconds = TIMESTAMPDIFF(MICROSECOND, start_time, v_end_time) / 1000000.0, rows_loaded = v_rows, status = 'SUCCESS'
    WHERE batch_id = p_batch_id AND table_name = v_curr_table AND status = 'RUNNING';

    /* 2. silver_orders */
    SET v_curr_table = 'silver_orders';
    SET v_start_time = NOW(3);

    INSERT INTO olist_silver.etl_pipeline_log (batch_id, layer_name, table_name, start_time, status) 
    VALUES (p_batch_id, 'SILVER', v_curr_table, v_start_time, 'RUNNING');

    TRUNCATE TABLE olist_silver.silver_orders;

    INSERT INTO olist_silver.silver_orders (
        order_id, customer_id, order_status, order_purchase_timestamp, order_approved_at, 
        order_delivered_carrier_date, order_delivered_customer_date, order_estimated_delivery_date, dwh_created_at
    )
    WITH deduplicated_orders AS (
        SELECT 
            TRIM(order_id) AS order_id,
            TRIM(customer_id) AS customer_id,
            LOWER(TRIM(order_status)) AS order_status,
            STR_TO_DATE(NULLIF(TRIM(order_purchase_timestamp), ''), '%Y-%m-%d %H:%i:%s') AS order_purchase_timestamp,
            STR_TO_DATE(NULLIF(TRIM(order_approved_at), ''), '%Y-%m-%d %H:%i:%s') AS order_approved_at,
            STR_TO_DATE(NULLIF(TRIM(order_delivered_carrier_date), ''), '%Y-%m-%d %H:%i:%s') AS order_delivered_carrier_date,
            STR_TO_DATE(NULLIF(TRIM(order_delivered_customer_date), ''), '%Y-%m-%d %H:%i:%s') AS order_delivered_customer_date,
            STR_TO_DATE(NULLIF(TRIM(order_estimated_delivery_date), ''), '%Y-%m-%d %H:%i:%s') AS order_estimated_delivery_date,
            ROW_NUMBER() OVER (
                PARTITION BY TRIM(order_id)
                ORDER BY STR_TO_DATE(NULLIF(TRIM(order_purchase_timestamp), ''), '%Y-%m-%d %H:%i:%s') DESC
            ) AS row_num
        FROM olist_bronze.olist_orders
        WHERE order_id IS NOT NULL AND TRIM(order_id) != ''
          AND customer_id IS NOT NULL AND TRIM(customer_id) != ''
    )
    SELECT order_id, customer_id, order_status, order_purchase_timestamp, order_approved_at, order_delivered_carrier_date, order_delivered_customer_date, order_estimated_delivery_date, NOW()
    FROM deduplicated_orders
    WHERE row_num = 1;

    SET v_rows = ROW_COUNT();
    SET v_end_time = NOW(3);

    UPDATE olist_silver.etl_pipeline_log 
    SET end_time = v_end_time, duration_seconds = TIMESTAMPDIFF(MICROSECOND, start_time, v_end_time) / 1000000.0, rows_loaded = v_rows, status = 'SUCCESS'
    WHERE batch_id = p_batch_id AND table_name = v_curr_table AND status = 'RUNNING';

    /* 3. silver_order_items */
    SET v_curr_table = 'silver_order_items';
    SET v_start_time = NOW(3);

    INSERT INTO olist_silver.etl_pipeline_log (batch_id, layer_name, table_name, start_time, status) 
    VALUES (p_batch_id, 'SILVER', v_curr_table, v_start_time, 'RUNNING');

    TRUNCATE TABLE olist_silver.silver_order_items;

    INSERT INTO olist_silver.silver_order_items (
        order_id, order_item_id, product_id, seller_id, shipping_limit_date, price, freight_value, dwh_created_at
    )
    WITH deduplicated_order_items AS (
        SELECT 
            TRIM(order_id) AS order_id,
            CAST(TRIM(order_item_id) AS UNSIGNED) AS order_item_id,
            TRIM(product_id) AS product_id,
            TRIM(seller_id) AS seller_id,
            STR_TO_DATE(NULLIF(TRIM(shipping_limit_date), ''), '%Y-%m-%d %H:%i:%s') AS shipping_limit_date,
            CAST(TRIM(price) AS DECIMAL(10, 2)) AS price,
            CAST(TRIM(freight_value) AS DECIMAL(10, 2)) AS freight_value,
            ROW_NUMBER() OVER (
                PARTITION BY TRIM(order_id), CAST(TRIM(order_item_id) AS UNSIGNED)
                ORDER BY STR_TO_DATE(NULLIF(TRIM(shipping_limit_date), ''), '%Y-%m-%d %H:%i:%s') DESC
            ) AS row_num
        FROM olist_bronze.olist_order_items
        WHERE order_id IS NOT NULL AND TRIM(order_id) != ''
          AND order_item_id IS NOT NULL AND TRIM(order_item_id) != ''
          AND product_id IS NOT NULL AND TRIM(product_id) != ''
          AND seller_id IS NOT NULL AND TRIM(seller_id) != ''
    )
    SELECT order_id, order_item_id, product_id, seller_id, shipping_limit_date, price, freight_value, NOW()
    FROM deduplicated_order_items
    WHERE row_num = 1;

    SET v_rows = ROW_COUNT();
    SET v_end_time = NOW(3);

    UPDATE olist_silver.etl_pipeline_log 
    SET end_time = v_end_time, duration_seconds = TIMESTAMPDIFF(MICROSECOND, start_time, v_end_time) / 1000000.0, rows_loaded = v_rows, status = 'SUCCESS'
    WHERE batch_id = p_batch_id AND table_name = v_curr_table AND status = 'RUNNING';

    /* 4. silver_products */
    SET v_curr_table = 'silver_products';
    SET v_start_time = NOW(3);

    INSERT INTO olist_silver.etl_pipeline_log (batch_id, layer_name, table_name, start_time, status) 
    VALUES (p_batch_id, 'SILVER', v_curr_table, v_start_time, 'RUNNING');

    TRUNCATE TABLE olist_silver.silver_products;

    INSERT INTO olist_silver.silver_products (
        product_id, product_category_name, product_name_lenght, product_description_lenght, 
        product_photos_qty, product_weight_g, product_length_cm, product_height_cm, product_width_cm, dwh_created_at
    )
    WITH deduplicated_products AS (
        SELECT 
            TRIM(product_id) AS product_id,
            LOWER(NULLIF(TRIM(product_category_name), '')) AS product_category_name,
            CAST(NULLIF(TRIM(product_name_lenght), '') AS UNSIGNED) AS product_name_lenght,
            CAST(NULLIF(TRIM(product_description_lenght), '') AS UNSIGNED) AS product_description_lenght,
            CAST(NULLIF(TRIM(product_photos_qty), '') AS UNSIGNED) AS product_photos_qty,
            CAST(NULLIF(TRIM(product_weight_g), '') AS UNSIGNED) AS product_weight_g,
            CAST(NULLIF(TRIM(product_length_cm), '') AS UNSIGNED) AS product_length_cm,
            CAST(NULLIF(TRIM(product_height_cm), '') AS UNSIGNED) AS product_height_cm,
            CAST(NULLIF(TRIM(product_width_cm), '') AS UNSIGNED) AS product_width_cm,
            ROW_NUMBER() OVER (
                PARTITION BY TRIM(product_id)
                ORDER BY (CASE WHEN product_category_name IS NOT NULL AND TRIM(product_category_name) != '' THEN 1 ELSE 2 END)
            ) AS row_num
        FROM olist_bronze.olist_products
        WHERE product_id IS NOT NULL AND TRIM(product_id) != ''
    )
    SELECT product_id, product_category_name, product_name_lenght, product_description_lenght, product_photos_qty, product_weight_g, product_length_cm, product_height_cm, product_width_cm, NOW()
    FROM deduplicated_products
    WHERE row_num = 1;

    SET v_rows = ROW_COUNT();
    SET v_end_time = NOW(3);

    UPDATE olist_silver.etl_pipeline_log 
    SET end_time = v_end_time, duration_seconds = TIMESTAMPDIFF(MICROSECOND, start_time, v_end_time) / 1000000.0, rows_loaded = v_rows, status = 'SUCCESS'
    WHERE batch_id = p_batch_id AND table_name = v_curr_table AND status = 'RUNNING';

    /* 5. silver_sellers */
    SET v_curr_table = 'silver_sellers';
    SET v_start_time = NOW(3);

    INSERT INTO olist_silver.etl_pipeline_log (batch_id, layer_name, table_name, start_time, status) 
    VALUES (p_batch_id, 'SILVER', v_curr_table, v_start_time, 'RUNNING');

    TRUNCATE TABLE olist_silver.silver_sellers;

    INSERT INTO olist_silver.silver_sellers (
        seller_id, seller_zip_code_prefix, seller_city, seller_state, dwh_created_at
    )
    WITH deduplicated_sellers AS (
        SELECT 
            TRIM(seller_id) AS seller_id,
            LPAD(TRIM(seller_zip_code_prefix), 5, '0') AS seller_zip_code_prefix,
            LOWER(TRIM(seller_city)) AS seller_city,
            UPPER(TRIM(seller_state)) AS seller_state,
            ROW_NUMBER() OVER (
                PARTITION BY TRIM(seller_id)
                ORDER BY (CASE WHEN seller_zip_code_prefix IS NOT NULL AND seller_city IS NOT NULL THEN 1 ELSE 2 END)
            ) AS row_num
        FROM olist_bronze.olist_sellers
        WHERE seller_id IS NOT NULL AND TRIM(seller_id) != ''
    )
    SELECT seller_id, seller_zip_code_prefix, seller_city, seller_state, NOW()
    FROM deduplicated_sellers
    WHERE row_num = 1;

    SET v_rows = ROW_COUNT();
    SET v_end_time = NOW(3);

    UPDATE olist_silver.etl_pipeline_log 
    SET end_time = v_end_time, duration_seconds = TIMESTAMPDIFF(MICROSECOND, start_time, v_end_time) / 1000000.0, rows_loaded = v_rows, status = 'SUCCESS'
    WHERE batch_id = p_batch_id AND table_name = v_curr_table AND status = 'RUNNING';

    /* 6. silver_geolocation */
    SET v_curr_table = 'silver_geolocation';
    SET v_start_time = NOW(3);

    INSERT INTO olist_silver.etl_pipeline_log (batch_id, layer_name, table_name, start_time, status) 
    VALUES (p_batch_id, 'SILVER', v_curr_table, v_start_time, 'RUNNING');

    TRUNCATE TABLE olist_silver.silver_geolocation;

    INSERT INTO olist_silver.silver_geolocation (
        geolocation_zip_code_prefix, geolocation_lat, geolocation_lng, geolocation_city, geolocation_state, dwh_created_at
    )
    SELECT 
        LPAD(TRIM(geolocation_zip_code_prefix), 5, '0') AS geolocation_zip_code_prefix,
        CAST(TRIM(geolocation_lat) AS DECIMAL(10, 8)) AS geolocation_lat,
        CAST(TRIM(geolocation_lng) AS DECIMAL(11, 8)) AS geolocation_lng,
        LOWER(TRIM(geolocation_city)) AS geolocation_city,
        UPPER(TRIM(geolocation_state)) AS geolocation_state,
        NOW() AS dwh_created_at
    FROM olist_bronze.olist_geolocation
    WHERE geolocation_zip_code_prefix IS NOT NULL AND TRIM(geolocation_zip_code_prefix) != '';

    SET v_rows = ROW_COUNT();
    SET v_end_time = NOW(3);

    UPDATE olist_silver.etl_pipeline_log 
    SET end_time = v_end_time, duration_seconds = TIMESTAMPDIFF(MICROSECOND, start_time, v_end_time) / 1000000.0, rows_loaded = v_rows, status = 'SUCCESS'
    WHERE batch_id = p_batch_id AND table_name = v_curr_table AND status = 'RUNNING';

    /* 7. silver_order_payments */
    SET v_curr_table = 'silver_order_payments';
    SET v_start_time = NOW(3);

    INSERT INTO olist_silver.etl_pipeline_log (batch_id, layer_name, table_name, start_time, status) 
    VALUES (p_batch_id, 'SILVER', v_curr_table, v_start_time, 'RUNNING');

    TRUNCATE TABLE olist_silver.silver_order_payments;

    INSERT INTO olist_silver.silver_order_payments (
        order_id, payment_sequential, payment_type, payment_installments, payment_value, dwh_created_at
    )
    WITH deduplicated_payments AS (
        SELECT 
            TRIM(order_id) AS order_id,
            CAST(TRIM(payment_sequential) AS UNSIGNED) AS payment_sequential,
            LOWER(TRIM(payment_type)) AS payment_type,
            CAST(TRIM(payment_installments) AS UNSIGNED) AS payment_installments,
            CAST(TRIM(payment_value) AS DECIMAL(10, 2)) AS payment_value,
            ROW_NUMBER() OVER (
                PARTITION BY TRIM(order_id), CAST(TRIM(payment_sequential) AS UNSIGNED)
                ORDER BY CAST(TRIM(payment_value) AS DECIMAL(10, 2)) DESC
            ) AS row_num
        FROM olist_bronze.olist_order_payments
        WHERE order_id IS NOT NULL AND TRIM(order_id) != ''
          AND payment_sequential IS NOT NULL AND TRIM(payment_sequential) != ''
    )
    SELECT order_id, payment_sequential, payment_type, payment_installments, payment_value, NOW()
    FROM deduplicated_payments
    WHERE row_num = 1;

    SET v_rows = ROW_COUNT();
    SET v_end_time = NOW(3);

    UPDATE olist_silver.etl_pipeline_log 
    SET end_time = v_end_time, duration_seconds = TIMESTAMPDIFF(MICROSECOND, start_time, v_end_time) / 1000000.0, rows_loaded = v_rows, status = 'SUCCESS'
    WHERE batch_id = p_batch_id AND table_name = v_curr_table AND status = 'RUNNING';

    /* 8. silver_order_reviews */
    SET v_curr_table = 'silver_order_reviews';
    SET v_start_time = NOW(3);

    INSERT INTO olist_silver.etl_pipeline_log (batch_id, layer_name, table_name, start_time, status) 
    VALUES (p_batch_id, 'SILVER', v_curr_table, v_start_time, 'RUNNING');

    TRUNCATE TABLE olist_silver.silver_order_reviews;

    INSERT INTO olist_silver.silver_order_reviews (
        review_id, order_id, review_score, review_comment_title, review_comment_message, 
        review_creation_date, review_answer_timestamp, dwh_created_at
    )
    WITH deduplicated_reviews AS (
        SELECT 
            TRIM(review_id) AS review_id,
            TRIM(order_id) AS order_id,
            CAST(TRIM(review_score) AS UNSIGNED) AS review_score,
            CASE WHEN TRIM(review_comment_title) = '' THEN NULL ELSE TRIM(review_comment_title) END AS review_comment_title,
            CASE WHEN TRIM(review_comment_message) = '' THEN NULL ELSE TRIM(review_comment_message) END AS review_comment_message,
            CASE 
                WHEN TRIM(review_creation_date) REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$'
                    THEN STR_TO_DATE(TRIM(review_creation_date), '%Y-%m-%d %H:%i:%s')
                WHEN TRIM(review_creation_date) REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
                    THEN STR_TO_DATE(TRIM(review_creation_date), '%Y-%m-%d')
                ELSE NULL 
            END AS review_creation_date,
            CASE 
                WHEN TRIM(review_answer_timestamp) REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$'
                    THEN STR_TO_DATE(TRIM(review_answer_timestamp), '%Y-%m-%d %H:%i:%s')
                WHEN TRIM(review_answer_timestamp) REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
                    THEN STR_TO_DATE(TRIM(review_answer_timestamp), '%Y-%m-%d')
                ELSE NULL 
            END AS review_answer_timestamp,
            ROW_NUMBER() OVER (
                PARTITION BY TRIM(review_id)
                ORDER BY 
                    CASE 
                        WHEN TRIM(review_answer_timestamp) REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$'
                            THEN STR_TO_DATE(TRIM(review_answer_timestamp), '%Y-%m-%d %H:%i:%s')
                        WHEN TRIM(review_answer_timestamp) REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
                            THEN STR_TO_DATE(TRIM(review_answer_timestamp), '%Y-%m-%d')
                        ELSE NULL 
                    END DESC,
                    (CASE WHEN TRIM(review_comment_message) != '' AND review_comment_message IS NOT NULL THEN 1 ELSE 2 END) ASC,
                    TRIM(order_id) ASC
            ) AS row_num
        FROM olist_bronze.olist_order_reviews
        WHERE review_id IS NOT NULL AND TRIM(review_id) != ''
          AND order_id IS NOT NULL AND TRIM(order_id) != ''
    )
    SELECT review_id, order_id, review_score, review_comment_title, review_comment_message, review_creation_date, review_answer_timestamp, NOW()
    FROM deduplicated_reviews
    WHERE row_num = 1;

    SET v_rows = ROW_COUNT();
    SET v_end_time = NOW(3);

    UPDATE olist_silver.etl_pipeline_log 
    SET end_time = v_end_time, duration_seconds = TIMESTAMPDIFF(MICROSECOND, start_time, v_end_time) / 1000000.0, rows_loaded = v_rows, status = 'SUCCESS'
    WHERE batch_id = p_batch_id AND table_name = v_curr_table AND status = 'RUNNING';

    /* 9. silver_product_category_name_translation */
    SET v_curr_table = 'silver_product_category_name_translation';
    SET v_start_time = NOW(3);

    INSERT INTO olist_silver.etl_pipeline_log (batch_id, layer_name, table_name, start_time, status) 
    VALUES (p_batch_id, 'SILVER', v_curr_table, v_start_time, 'RUNNING');

    TRUNCATE TABLE olist_silver.silver_product_category_name_translation;

    INSERT INTO olist_silver.silver_product_category_name_translation (
        product_category_name, product_category_name_english, dwh_created_at
    )
    WITH cleaned_translations AS (
        SELECT 
            LOWER(TRIM(product_category_name)) AS product_category_name,
            LOWER(TRIM(product_category_name_english)) AS product_category_name_english,
            ROW_NUMBER() OVER (
                PARTITION BY LOWER(TRIM(product_category_name))
                ORDER BY LOWER(TRIM(product_category_name_english)) ASC
            ) AS row_num
        FROM olist_bronze.olist_product_category_name_translation
        WHERE product_category_name IS NOT NULL AND TRIM(product_category_name) != ''
          AND product_category_name_english IS NOT NULL AND TRIM(product_category_name_english) != ''
    )
    SELECT product_category_name, product_category_name_english, NOW()
    FROM cleaned_translations
    WHERE row_num = 1;

    SET v_rows = ROW_COUNT();
    SET v_end_time = NOW(3);

    UPDATE olist_silver.etl_pipeline_log 
    SET end_time = v_end_time, duration_seconds = TIMESTAMPDIFF(MICROSECOND, start_time, v_end_time) / 1000000.0, rows_loaded = v_rows, status = 'SUCCESS'
    WHERE batch_id = p_batch_id AND table_name = v_curr_table AND status = 'RUNNING';

END;