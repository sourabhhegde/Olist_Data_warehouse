USE olist_gold;

-- ============================================================================
-- 1. REFERENTIAL INTEGRITY (Check for Orphaned Keys)
-- Expectation: 0 rows returned for all checks.
-- ============================================================================

-- Check 1a: Orphaned customer_key in fact_orders
SELECT 'Orphaned customer_key in fact_orders' AS test_name, COUNT(*) AS failed_records
FROM fact_orders f
LEFT JOIN dim_customers d ON f.customer_key = d.customer_key
WHERE d.customer_key IS NULL;

-- Check 1b: Orphaned product_key in fact_order_items
SELECT 'Orphaned product_key in fact_order_items' AS test_name, COUNT(*) AS failed_records
FROM fact_order_items f
LEFT JOIN dim_products d ON f.product_key = d.product_key
WHERE d.product_key IS NULL;

-- Check 1c: Orphaned purchase_date_key in fact_orders
SELECT 'Orphaned purchase_date_key in fact_orders' AS test_name, COUNT(*) AS failed_records
FROM fact_orders f
LEFT JOIN dim_date d ON f.purchase_date_key = d.date_key
WHERE d.date_key IS NULL;


-- ============================================================================
-- 2. RECONCILIATION & DATA LOSS CHECKS (Silver vs. Gold)
-- Expectation: Variance should be 0.00.
-- ============================================================================

-- Check 2a: Total Revenue Reconciliation (Silver Payments vs Gold Fact Orders)
SELECT 
    'Revenue Reconciliation' AS test_name,
    silver.total_silver_payments,
    gold.total_gold_payments,
    ROUND(silver.total_silver_payments - gold.total_gold_payments, 2) AS variance
FROM (
    SELECT SUM(payment_value) AS total_silver_payments 
    FROM olist_silver.silver_order_payments
) silver
CROSS JOIN (
    SELECT SUM(total_payment_value) AS total_gold_payments 
    FROM olist_gold.fact_orders
) gold;

-- Check 2b: Total Order Count Reconciliation
SELECT 
    'Order Count Reconciliation' AS test_name,
    silver.total_silver_orders,
    gold.total_gold_orders,
    (silver.total_silver_orders - gold.total_gold_orders) AS variance
FROM (
    SELECT COUNT(DISTINCT order_id) AS total_silver_orders 
    FROM olist_silver.silver_orders
) silver
CROSS JOIN (
    SELECT COUNT(DISTINCT order_id) AS total_gold_orders 
    FROM olist_gold.fact_orders
) gold;


-- ============================================================================
-- 3. UNIVENESS & NULL AUDITS
-- Expectation: 0 rows returned for failed conditions.
-- ============================================================================

-- Check 3a: Primary Key Duplicates in Dimensions
SELECT 'Duplicate customer_key in dim_customers' AS test_name, COUNT(*) - COUNT(DISTINCT customer_key) AS duplicates FROM dim_customers
UNION ALL
SELECT 'Duplicate product_key in dim_products', COUNT(*) - COUNT(DISTINCT product_key) FROM dim_products
UNION ALL
SELECT 'Duplicate seller_key in dim_sellers', COUNT(*) - COUNT(DISTINCT seller_key) FROM dim_sellers;

-- Check 3b: Null values in mandatory fact table columns
SELECT 'NULL Values in fact_orders key columns' AS test_name, COUNT(*) AS failed_records
FROM fact_orders
WHERE order_id IS NULL OR customer_key IS NULL OR purchase_date_key IS NULL;


-- ============================================================================
-- 4. BUSINESS LOGIC & ANOMALY CHECKS
-- Expectation: 0 rows returned.
-- ============================================================================

-- Check 4a: Negative prices or freight values
SELECT 'Negative Price/Freight Anomalies' AS test_name, COUNT(*) AS failed_records
FROM fact_order_items
WHERE price < 0 OR freight_value < 0;

-- Check 4b: Delivered date occurring before purchase date
SELECT 'Delivery Before Purchase Anomaly' AS test_name, COUNT(*) AS failed_records
FROM fact_orders
WHERE delivered_customer_date_key < purchase_date_key 
  AND delivered_customer_date_key IS NOT NULL;