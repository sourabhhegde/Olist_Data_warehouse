USE olist_gold;

INSERT INTO fact_orders (
    order_id,
    customer_key,
    purchase_date_key,
    approved_date_key,
    delivered_carrier_date_key,
    delivered_customer_date_key,
    estimated_delivery_date_key,
    order_status,
    total_order_cost,
    total_freight_cost,
    total_payment_value,
    review_score,
    delivery_delay_days
)
WITH order_items_agg AS (
    SELECT 
        order_id,
        SUM(price) AS total_order_cost,
        SUM(freight_value) AS total_freight_cost
    FROM olist_silver.silver_order_items
    GROUP BY order_id
),
payments_agg AS (
    SELECT 
        order_id,
        SUM(payment_value) AS total_payment_value
    FROM olist_silver.silver_order_payments
    GROUP BY order_id
),
reviews_agg AS (
    SELECT 
        order_id,
        AVG(review_score) AS review_score
    FROM olist_silver.silver_order_reviews
    GROUP BY order_id
)
SELECT 
    o.order_id,
    c.customer_key,
    -- Convert timestamps to integer date_keys (YYYYMMDD)
    CAST(DATE_FORMAT(o.order_purchase_timestamp, '%Y%m%d') AS UNSIGNED) AS purchase_date_key,
    CAST(DATE_FORMAT(o.order_approved_at, '%Y%m%d') AS UNSIGNED) AS approved_date_key,
    CAST(DATE_FORMAT(o.order_delivered_carrier_date, '%Y%m%d') AS UNSIGNED) AS delivered_carrier_date_key,
    CAST(DATE_FORMAT(o.order_delivered_customer_date, '%Y%m%d') AS UNSIGNED) AS delivered_customer_date_key,
    CAST(DATE_FORMAT(o.order_estimated_delivery_date, '%Y%m%d') AS UNSIGNED) AS estimated_delivery_date_key,
    o.order_status,
    COALESCE(i.total_order_cost, 0) AS total_order_cost,
    COALESCE(i.total_freight_cost, 0) AS total_freight_cost,
    COALESCE(p.total_payment_value, 0) AS total_payment_value,
    ROUND(r.review_score) AS review_score,
    -- Positive number indicates late delivery, negative/zero indicates on-time
    DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) AS delivery_delay_days
FROM olist_silver.silver_orders o
JOIN dim_customers c 
    ON o.customer_id = c.customer_id
LEFT JOIN order_items_agg i 
    ON o.order_id = i.order_id
LEFT JOIN payments_agg p 
    ON o.order_id = p.order_id
LEFT JOIN reviews_agg r 
    ON o.order_id = r.order_id;