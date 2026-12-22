-- DROP DATABASE IF EXISTS olist;

CREATE DATABASE IF NOT EXISTS olist;
USE olist;

CREATE TABLE IF NOT EXISTS customers (
    customer_id              VARCHAR(50)  PRIMARY KEY,
    customer_unique_id       VARCHAR(50),
    customer_zip_code_prefix VARCHAR(50),
    customer_city            VARCHAR(150),
    customer_state           CHAR(3)
);

CREATE TABLE IF NOT EXISTS orders (
    order_id                      VARCHAR(50) PRIMARY KEY,
    customer_id                   VARCHAR(50),
    order_status                  VARCHAR(20),
    order_purchase_timestamp      DATETIME,
    order_approved_at             DATETIME,
    order_delivered_carrier_date  DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME
);

CREATE TABLE IF NOT EXISTS order_items (
    order_id            VARCHAR(50),
    order_item_id       INT,
    product_id          VARCHAR(50),
    seller_id           VARCHAR(50),
    shipping_limit_date DATETIME,
    price               DECIMAL(10, 2),
    freight_value       DECIMAL(10, 2),
    PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE IF NOT EXISTS order_payments (
    order_id             VARCHAR(50),
    payment_sequential   INT,
    payment_type         VARCHAR(30),
    payment_installments INT,
    payment_value        DECIMAL(10, 2),
    PRIMARY KEY (order_id, payment_sequential)
);

CREATE TABLE IF NOT EXISTS order_reviews (
    review_id               VARCHAR(50),
    order_id                VARCHAR(50),
    review_score            TINYINT,
    review_comment_title    TEXT,
    review_comment_message  TEXT,
    review_creation_date    DATETIME,
    review_answer_timestamp DATETIME
);

CREATE TABLE IF NOT EXISTS products (
    product_id                 VARCHAR(50)  PRIMARY KEY,
    product_category_name      VARCHAR(100),
    product_name_lenght        INT,
    product_description_lenght INT,
    product_photos_qty         INT,
    product_weight_g           INT,
    product_length_cm          INT,
    product_height_cm          INT,
    product_width_cm           INT
);

CREATE TABLE IF NOT EXISTS sellers (
    seller_id              VARCHAR(50)  PRIMARY KEY,
    seller_zip_code_prefix VARCHAR(10),
    seller_city            VARCHAR(100),
    seller_state           CHAR(2)
);

CREATE TABLE IF NOT EXISTS category_translation (
    product_category_name         VARCHAR(100) PRIMARY KEY,
    product_category_name_english VARCHAR(100)
);

USE olist;


CREATE TABLE IF NOT EXISTS geolocation (
    geolocation_zip_code_prefix VARCHAR(10),
    geolocation_lat             DOUBLE,
    geolocation_lng             DOUBLE,
    geolocation_city            VARCHAR(100),
    geolocation_state           CHAR(2)
);

-- 1) customers 
LOAD DATA LOCAL INFILE 'C:/Users/aniru/Desktop/DATA ANALYST/Project/Olist_brazalian_ecommerce/DATASET/olist_customers_dataset.csv'
INTO TABLE customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 2) orders 
LOAD DATA LOCAL INFILE 'C:/Users/aniru/Desktop/DATA ANALYST/Project/Olist_brazalian_ecommerce/DATASET/olist_orders_dataset.csv'
INTO TABLE orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id, customer_id, order_status, order_purchase_timestamp,
 @approved, @carrier, @delivered, order_estimated_delivery_date)
SET order_approved_at             = NULLIF(@approved, ''),
    order_delivered_carrier_date  = NULLIF(@carrier, ''),
    order_delivered_customer_date = NULLIF(@delivered, '');

-- 3) order_items
LOAD DATA LOCAL INFILE 'C:/Users/aniru/Desktop/DATA ANALYST/Project/Olist_brazalian_ecommerce/DATASET/olist_order_items_dataset.csv'
INTO TABLE order_items
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 4) order_payments (LF)
LOAD DATA LOCAL INFILE 'C:/Users/aniru/Desktop/DATA ANALYST/Project/Olist_brazalian_ecommerce/DATASET/olist_order_payments_dataset.csv'
INTO TABLE order_payments
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 5) order_reviews (CRLF, embedded newlines + '""' + literal '\')
LOAD DATA LOCAL INFILE 'C:/Users/aniru/Desktop/DATA ANALYST/Project/Olist_brazalian_ecommerce/DATASET/olist_order_reviews_dataset.csv'
INTO TABLE order_reviews
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(review_id, order_id, review_score, @title, @msg,
 review_creation_date, review_answer_timestamp)
SET review_comment_title   = NULLIF(@title, ''),
    review_comment_message = NULLIF(@msg, '');

-- 6) products (LF, 'lenght' matches CSV header; empty strings -> NULL)
LOAD DATA LOCAL INFILE 'C:/Users/aniru/Desktop/DATA ANALYST/Project/Olist_brazalian_ecommerce/DATASET/olist_products_dataset.csv'
INTO TABLE products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(product_id, @cat, @name_len, @desc_len, @photos, @w, @l, @h, @wd)
SET product_category_name      = NULLIF(@cat, ''),
    product_name_lenght        = NULLIF(@name_len, ''),
    product_description_lenght = NULLIF(@desc_len, ''),
    product_photos_qty         = NULLIF(@photos, ''),
    product_weight_g           = NULLIF(@w, ''),
    product_length_cm          = NULLIF(@l, ''),
    product_height_cm          = NULLIF(@h, ''),
    product_width_cm           = NULLIF(@wd, '');

-- 7) sellers (LF, 1 literal '\' handled safely by ESCAPED BY '"')
LOAD DATA LOCAL INFILE 'C:/Users/aniru/Desktop/DATA ANALYST/Project/Olist_brazalian_ecommerce/DATASET/olist_sellers_dataset.csv'
INTO TABLE sellers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 8) category_translation (CRLF, IGNORE 1 LINES skips the UTF-8 BOM cleanly)
LOAD DATA LOCAL INFILE 'C:/Users/aniru/Desktop/DATA ANALYST/Project/Olist_brazalian_ecommerce/DATASET/product_category_name_translation.csv'
INTO TABLE category_translation
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

-- 9) OPTIONAL: geolocation (LF, 1,000,163 rows — skip if only mapping by state)
LOAD DATA LOCAL INFILE 'C:/Users/aniru/Desktop/DATA ANALYST/Project/Olist_brazalian_ecommerce/DATASET/olist_geolocation_dataset.csv'
INTO TABLE geolocation
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;


USE olist;

-- ============================================================================
-- 1) ROW COUNTS
-- ============================================================================
SELECT 'customers' AS tbl, COUNT(*) AS row_count FROM customers          -- Expect: 99,441
UNION ALL SELECT 'orders',               COUNT(*) FROM orders             -- Expect: 99,441
UNION ALL SELECT 'order_items',          COUNT(*) FROM order_items        -- Expect: 112,650
UNION ALL SELECT 'order_payments',       COUNT(*) FROM order_payments     -- Expect: 103,886
UNION ALL SELECT 'order_reviews',        COUNT(*) FROM order_reviews      -- Expect: 99,224
UNION ALL SELECT 'products',             COUNT(*) FROM products           -- Expect: 32,951
UNION ALL SELECT 'sellers',              COUNT(*) FROM sellers            -- Expect: 3,095
UNION ALL SELECT 'category_translation', COUNT(*) FROM category_translation; -- Expect: 71
-- If you loaded geolocation:
-- SELECT COUNT(*) AS geo_rows FROM geolocation;                          -- Expect: 1,000,163

-- ============================================================================
-- 2) INDEXES (run once after loading CSVs)
-- ============================================================================
CREATE INDEX idx_orders_cust   ON orders(customer_id);
CREATE INDEX idx_items_prod    ON order_items(product_id);
CREATE INDEX idx_items_seller  ON order_items(seller_id);
CREATE INDEX idx_reviews_order ON order_reviews(order_id);
CREATE INDEX idx_pay_order     ON order_payments(order_id);
CREATE INDEX idx_cust_unique   ON customers(customer_unique_id);
CREATE INDEX idx_geo_zip    ON geolocation(geolocation_zip_code_prefix);

-- ============================================================================
-- 3) DATA QUALITY & PROFILING CHECKS
-- ============================================================================
-- Expect: delivered 96478, shipped 1107, canceled 625, unavailable 609,
--         invoiced 314, processing 301, created 5, approved 2
SELECT order_status, COUNT(*) AS orders
FROM orders
GROUP BY order_status
ORDER BY orders DESC;

-- Expect: 2016-09-04 21:15:19  to  2018-10-17 17:30:18
SELECT MIN(order_purchase_timestamp) AS first_order,
       MAX(order_purchase_timestamp) AS last_order
FROM orders;

-- Expect: 8
SELECT COUNT(*) AS delivered_but_null_date
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NULL;

-- Expect: 0
SELECT COUNT(*) AS delivered_before_purchase
FROM orders
WHERE order_delivered_customer_date < order_purchase_timestamp;

-- Expect: 547 (note: review_id itself also has 814 cross-order duplicates)
SELECT COUNT(*) AS orders_with_multiple_reviews
FROM (
    SELECT order_id
    FROM order_reviews
    GROUP BY order_id
    HAVING COUNT(*) > 1
) x;

-- Orphan checks (Expect: 1, 1, 1, 3, 775)
SELECT 'items without order' AS chk, COUNT(*) AS n
FROM order_items oi LEFT JOIN orders o ON o.order_id = oi.order_id
WHERE o.order_id IS NULL
UNION ALL
SELECT 'orders without customer', COUNT(*)
FROM orders o LEFT JOIN customers c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL
UNION ALL
SELECT 'items without product', COUNT(*)
FROM order_items oi LEFT JOIN products p ON p.product_id = oi.product_id
WHERE p.product_id IS NULL
UNION ALL
SELECT 'items without seller', COUNT(*)
FROM order_items oi LEFT JOIN sellers s ON s.seller_id = oi.seller_id
WHERE s.seller_id IS NULL
UNION ALL
SELECT 'orders without items', COUNT(*)
FROM orders o LEFT JOIN order_items oi ON oi.order_id = o.order_id
WHERE oi.order_id IS NULL;

-- Breakdown of orders without items
-- Expect: unavailable 603, canceled 164, created 5, invoiced 2, shipped 1,delivered 1
SELECT o.order_status, COUNT(*) AS orders_without_items
FROM orders o
LEFT JOIN order_items oi ON oi.order_id = o.order_id
WHERE oi.order_id IS NULL
GROUP BY o.order_status
ORDER BY 2 DESC;

-- Expect: 610
SELECT COUNT(*) AS products_null_category
FROM products
WHERE product_category_name IS NULL;

-- Expect: pc_gamer, portateis_cozinha_e_preparadores_de_alimentos
SELECT DISTINCT p.product_category_name
FROM products p
LEFT JOIN category_translation t
       ON t.product_category_name = p.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND t.product_category_name IS NULL;

-- Raw totals across ALL statuses
-- Expect: items_plus_freight = 15843553.24 | total_payments = 16008872.12
SELECT ROUND(SUM(price + freight_value), 2) AS items_plus_freight
FROM order_items;

SELECT 
    ROUND(SUM(payment_value), 2) AS total_payments
FROM
    order_payments;

-- ============================================================================
-- 4) PATCH MISSING ENGLISH CATEGORY TRANSLATIONS (safe to re-run)
-- ============================================================================
INSERT IGNORE INTO category_translation
    (product_category_name, product_category_name_english)
VALUES
    ('pc_gamer', 'pc_gamer'),
    ('portateis_cozinha_e_preparadores_de_alimentos',
     'portable_kitchen_and_food_preparers');

-- ============================================================================
-- 5) CLEAN ANALYTICAL VIEWS FOR POWER BI
-- ============================================================================

-- 5a) Helper: One review per order (keep most recent answer)
CREATE OR REPLACE VIEW v_reviews_one AS
SELECT order_id, review_score, review_creation_date
FROM (
    SELECT order_id,
           review_score,
           review_creation_date,
           ROW_NUMBER() OVER (
               PARTITION BY order_id
               ORDER BY review_answer_timestamp DESC, review_id
           ) AS rn
    FROM order_reviews
) r
WHERE rn = 1;

-- 5b) Helper: Order-level item & freight totals
CREATE OR REPLACE VIEW v_order_value AS
SELECT order_id,
       COUNT(*)                   AS items,
       SUM(price)                 AS items_value,
       SUM(freight_value)         AS freight_value,
       SUM(price + freight_value) AS order_value
FROM order_items
GROUP BY order_id;

-- 5c) Power BI Fact (Order grain): Delivered orders + delivery metrics + 1 review
CREATE OR REPLACE VIEW v_orders_clean AS
SELECT o.order_id,
       o.customer_id,
       c.customer_unique_id,
       c.customer_zip_code_prefix,
       c.customer_city,
       c.customer_state,
       o.order_purchase_timestamp,
       DATE(o.order_purchase_timestamp)                 AS order_date,
       DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
       DATEDIFF(o.order_delivered_customer_date,
                o.order_purchase_timestamp)             AS delivery_days,
       DATEDIFF(o.order_delivered_customer_date,
                o.order_estimated_delivery_date)        AS days_vs_estimate,
       CASE WHEN o.order_delivered_customer_date
                 > o.order_estimated_delivery_date
            THEN 1 ELSE 0 END                           AS is_late,
       v.items,
       v.items_value,
       v.freight_value,
       v.order_value,
       r.review_score
FROM orders o
JOIN customers c          ON c.customer_id = o.customer_id
JOIN v_order_value v      ON v.order_id    = o.order_id
LEFT JOIN v_reviews_one r ON r.order_id    = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_delivered_customer_date >= o.order_purchase_timestamp;

-- 5d) Power BI Fact (Line-item grain): Links orders to products & sellers
CREATE OR REPLACE VIEW v_order_items_clean AS
SELECT oi.order_id,
       oi.order_item_id,
       oi.product_id,
       oi.seller_id,
       oi.price,
       oi.freight_value,
       (oi.price + oi.freight_value) AS line_total
FROM order_items oi
JOIN v_orders_clean o ON o.order_id = oi.order_id;

-- 5e) Power BI Dimension: Products with English category fallback
CREATE OR REPLACE VIEW v_dim_products AS
SELECT p.product_id,
       COALESCE(t.product_category_name_english,
                p.product_category_name,
                'uncategorized') AS category_english,
       p.product_weight_g
FROM products p
LEFT JOIN category_translation t
       ON t.product_category_name = p.product_category_name;

-- 5f) Power BI Dimension: Sellers
CREATE OR REPLACE VIEW v_dim_sellers AS
SELECT seller_id,
       seller_zip_code_prefix,
       seller_city,
       seller_state
FROM sellers;

-- 5g) Power BI Fact (Payment grain): Kept separate to avoid duplicating revenue
CREATE OR REPLACE VIEW v_payments_clean AS
SELECT op.order_id,
       op.payment_sequential,
       op.payment_type,
       op.payment_installments,
       op.payment_value
FROM order_payments op
JOIN v_orders_clean o ON o.order_id = op.order_id;

-- 5h)Power BI Dimension: Deduplicated zip centroids (19,015 rows)

CREATE OR REPLACE VIEW v_dim_zip_geo AS
SELECT geolocation_zip_code_prefix AS zip_code_prefix,
       ROUND(AVG(geolocation_lat), 6) AS lat,
       ROUND(AVG(geolocation_lng), 6) AS lng,
       MIN(geolocation_state)         AS state
FROM geolocation
GROUP BY geolocation_zip_code_prefix;

USE olist;

-- 1) Order-level vs Item-level revenue MUST match exactly
-- 15418394.83 for BOTH rows
SELECT 'v_orders_clean' AS source_view, ROUND(SUM(order_value), 2) AS total_revenue
FROM v_orders_clean
UNION ALL
SELECT 'v_order_items_clean', ROUND(SUM(line_total), 2)
FROM v_order_items_clean;

-- 2) Core headline KPIs
-- orders=96470 | revenue=15418394.83 | aov=159.83 | late_pct=8.1
--         avg_review=4.16 (646 orders have NULL review_score) | freight_pct=14.3
SELECT COUNT(*)                                               AS orders,
       ROUND(SUM(order_value), 2)                             AS revenue,
       ROUND(AVG(order_value), 2)                             AS aov,
       ROUND(AVG(is_late) * 100, 1)                           AS late_pct,
       ROUND(AVG(review_score), 2)                            AS avg_review,
       ROUND(SUM(freight_value) * 100.0 / SUM(order_value), 1) AS freight_pct
FROM v_orders_clean;

-- 3) On-time vs Late review comparison
--  is_late=0 -> 88644 orders, 4.29 avg_review
--         is_late=1 ->  7826 orders, 2.57 avg_review
SELECT is_late,
       COUNT(*)                    AS orders,
       ROUND(AVG(review_score), 2) AS avg_review
FROM v_orders_clean
GROUP BY is_late;

-- 4) Share of all 1-star reviews that were late
-- 37.9 (3,540 late out of 9,351 1-star delivered orders)
SELECT ROUND(SUM(CASE WHEN is_late = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1)
       AS late_share_of_1star_pct
FROM v_orders_clean
WHERE review_score = 1;

-- 5) Top 10% seller revenue concentration (matches Power BI ROUNDUP logic)
-- active_sellers=2970 | top_10pct_seller_count=297 | top_10pct_seller_rev_pct=66.3
WITH seller_rev AS (
    SELECT seller_id,
           SUM(line_total) AS rev,
           ROW_NUMBER() OVER (ORDER BY SUM(line_total) DESC) AS rn,
           COUNT(*) OVER () AS total_sellers
    FROM v_order_items_clean
    GROUP BY seller_id
)
SELECT MAX(total_sellers)                       AS active_sellers,
       CEIL(MAX(total_sellers) * 0.10)          AS top_10pct_seller_count,
       ROUND(SUM(CASE WHEN rn <= CEIL(total_sellers * 0.10)
                      THEN rev ELSE 0 END) * 100.0 / SUM(rev), 1)
                                                AS top_10pct_seller_rev_pct
FROM seller_rev;

-- 6) Payment view check (note: 1 delivered order has no payment row)
--  rows=100742 | total_payment_value=15420725.75 (+2,688.02 vs order_value)
SELECT COUNT(*) AS payment_rows,
       ROUND(SUM(payment_value), 2) AS total_payment_value
FROM v_payments_clean;

-- Expect: null_reviews= 647
SELECT COUNT(*) AS null_reviews FROM v_orders_clean WHERE review_score IS NULL;

-- EXPECT: names_with_cr
SELECT COUNT(*) AS names_with_cr FROM category_translation
WHERE product_category_name_english LIKE CONCAT('%', CHAR(13), '%');


-- Expect: orders: 96467 | revenue = 15418137.06 | aov = 159.83 | late_pct = 8.1 | avg_review = 4016 | fright_pct =14.3
SELECT COUNT(*)                                          AS orders,
       ROUND(SUM(order_value), 2)                        AS revenue,
       ROUND(AVG(order_value), 2)                        AS aov,
       ROUND(AVG(is_late) * 100, 1)                      AS late_pct,
       ROUND(AVG(review_score), 2)                       AS avg_review,
       ROUND(SUM(freight_value) * 100 / SUM(order_value), 1) AS freight_pct
FROM v_orders_clean;

SELECT 'customers' AS tbl, COUNT(*) AS actual, 99440 AS expected FROM customers
UNION ALL SELECT 'orders',         COUNT(*), 99440 FROM orders
UNION ALL SELECT 'order_items',    COUNT(*), 112649 FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*), 103885 FROM order_payments
UNION ALL SELECT 'order_reviews',  COUNT(*), 99223 FROM order_reviews
UNION ALL SELECT 'products',       COUNT(*), 32950 FROM products
UNION ALL SELECT 'sellers',        COUNT(*), 3095 FROM sellers
UNION ALL SELECT 'cat_trans',      COUNT(*), 73 FROM category_translation;

UPDATE category_translation
SET product_category_name_english = TRIM(REPLACE(product_category_name_english, CHAR(13), ''));


-- Exporting in CSV
SELECT * FROM v_orders_clean;
SELECT * FROM v_order_items_clean;
SELECT * FROM v_dim_products;
SELECT * FROM v_dim_sellers;
SELECT * FROM v_payments_clean;
SELECT * FROM v_dim_zip_geo;  