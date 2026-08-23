INSERT INTO dim_products (
    product_id,
    category_name_portuguese,
    category_name_english,
    weight_g,
    length_cm,
    height_cm,
    width_cm
)
SELECT 
    p.product_id,
    p.product_category_name AS category_name_portuguese,
    COALESCE(t.product_category_name_english, p.product_category_name, 'Unknown') AS category_name_english,
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm
FROM olist_silver.silver_products p
LEFT JOIN olist_silver.silver_product_category_name_translation t
    ON p.product_category_name = t.product_category_name;