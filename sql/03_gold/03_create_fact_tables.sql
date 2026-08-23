USE olist_gold;

-- 1. Fact Orders (Grain: 1 row per Order)
CREATE TABLE IF NOT EXISTS fact_orders (
    order_key INT AUTO_INCREMENT PRIMARY KEY,
    order_id VARCHAR(50) NOT NULL,
    customer_key INT NOT NULL,
    purchase_date_key INT NOT NULL,
    approved_date_key INT,
    delivered_carrier_date_key INT,
    delivered_customer_date_key INT,
    estimated_delivery_date_key INT,
    order_status VARCHAR(20),
    total_order_cost DECIMAL(10, 2),
    total_freight_cost DECIMAL(10, 2),
    total_payment_value DECIMAL(10, 2),
    review_score INT,
    delivery_delay_days INT,
    FOREIGN KEY (customer_key) REFERENCES dim_customers(customer_key),
    FOREIGN KEY (purchase_date_key) REFERENCES dim_date(date_key)
);

-- 2. Fact Order Items (Grain: 1 row per Order Item)
CREATE TABLE IF NOT EXISTS fact_order_items (
    order_item_key INT AUTO_INCREMENT PRIMARY KEY,
    order_id VARCHAR(50) NOT NULL,
    order_item_id INT NOT NULL,
    customer_key INT NOT NULL,
    product_key INT NOT NULL,
    seller_key INT NOT NULL,
    purchase_date_key INT NOT NULL,
    shipping_limit_date_key INT,
    price DECIMAL(10, 2),
    freight_value DECIMAL(10, 2),
    total_item_cost DECIMAL(10, 2),
    FOREIGN KEY (customer_key) REFERENCES dim_customers(customer_key),
    FOREIGN KEY (product_key) REFERENCES dim_products(product_key),
    FOREIGN KEY (seller_key) REFERENCES dim_sellers(seller_key),
    FOREIGN KEY (purchase_date_key) REFERENCES dim_date(date_key)
);