USE olist_gold;
INSERT INTO fact_order_items (
    order_id,
    order_item_id,
    customer_key,
    product_key,
    seller_key,
    purchase_date_key,
    shipping_limit_date_key,
    price,
    freight_value,
    total_item_cost
)
SELECT 
    oi.order_id,
    oi.order_item_id,
    dc.customer_key,
    dp.product_key,
    ds.seller_key,
    CAST(DATE_FORMAT(o.order_purchase_timestamp, '%Y%m%d') AS UNSIGNED) AS purchase_date_key,
    CAST(DATE_FORMAT(oi.shipping_limit_date, '%Y%m%d') AS UNSIGNED) AS shipping_limit_date_key,
    oi.price,
    oi.freight_value,
    (oi.price + oi.freight_value) AS total_item_cost
FROM olist_silver.silver_order_items oi
JOIN olist_silver.silver_orders o 
    ON oi.order_id = o.order_id
JOIN dim_customers dc 
    ON o.customer_id = dc.customer_id
JOIN dim_products dp 
    ON oi.product_id = dp.product_id
JOIN dim_sellers ds 
    ON oi.seller_id = ds.seller_id;