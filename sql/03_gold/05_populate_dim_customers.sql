USE olist_gold;

INSERT INTO dim_customers (
    customer_id,
    customer_unique_id,
    zip_code_prefix,
    city,
    state,
    latitude,
    longitude
)
WITH geo_dedup AS (
    SELECT 
        geolocation_zip_code_prefix,
        AVG(geolocation_lat) AS latitude,
        AVG(geolocation_lng) AS longitude
    FROM olist_silver.silver_geolocation
    GROUP BY geolocation_zip_code_prefix
)
SELECT 
    c.customer_id,
    c.customer_unique_id,
    c.customer_zip_code_prefix,
    c.customer_city,
    c.customer_state,
    g.latitude,
    g.longitude
FROM olist_silver.silver_customers c
LEFT JOIN geo_dedup g 
    ON c.customer_zip_code_prefix = g.geolocation_zip_code_prefix;