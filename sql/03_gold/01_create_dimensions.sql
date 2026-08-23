use olist_gold;

CREATE TABLE IF NOT EXISTS dim_customers (
    customer_key INT AUTO_INCREMENT PRIMARY KEY, -- Our integer surrogate key
    customer_id VARCHAR(50) NOT NULL,            -- Original order-level customer ID
    customer_unique_id VARCHAR(50) NOT NULL,     -- Permanent person ID
    zip_code_prefix VARCHAR(10),
    city VARCHAR(100),
    state VARCHAR(10),
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8)
);

CREATE TABLE IF NOT EXISTS dim_products (
    product_key INT AUTO_INCREMENT PRIMARY KEY,
    product_id VARCHAR(50) NOT NULL,
    category_name_portuguese VARCHAR(100),
    category_name_english VARCHAR(100),
    weight_g INT,
    length_cm INT,
    height_cm INT,
    width_cm INT
);

CREATE TABLE IF NOT EXISTS dim_sellers (
    seller_key INT AUTO_INCREMENT PRIMARY KEY,
    seller_id VARCHAR(50) NOT NULL,
    zip_code_prefix VARCHAR(10),
    city VARCHAR(100),
    state VARCHAR(10)
);














