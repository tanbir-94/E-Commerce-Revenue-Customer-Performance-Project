-- validate data 
SELECT COUNT(*) FROM raw.customers;
SELECT COUNT(*) FROM raw.orders;
SELECT COUNT(*) FROM raw.products;
SELECT COUNT(*) FROM raw.marketing_spend;

-- Duplicate Order Check
SELECT order_id, COUNT(*) FROM raw.orders
GROUP BY order_id 
HAVING COUNT(*)>1
LIMIT 10;

-- Missing order_value
SELECT COUNT(*) FROM raw.orders
WHERE order_value IS NULL;


-- Create CLEAN Schema
CREATE SCHEMA clean;

-- duplicate orders
SELECT order_id, COUNT (*) AS duplicate_count
FROM raw.orders
GROUP BY order_id 
HAVING COUNT(*)>1
ORDER BY duplicate_count DESC;


-- Missing order_value
SELECT COUNT(*) AS missing_order_value
FROM raw.orders
WHERE order_value IS NULL;


-- Invallid Customers
SELECT COUNT(*) FROM raw.orders o 
LEFT JOIN raw.customers c 
ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;



-- create clean.order_analysis view


CREATE VIEW clean.order_analysis AS SELECT
o.order_id,
o.order_date,
o.order_value,
o.payment_mode,
c.customer_id,
c.city,c.gender,
DATE_TRUNC('month',o.order_date) AS order_month
FROM clean.orders o
JOIN clean.customers c ON o.customer_id = c.customer_id;



-- create a fact_orders view for analysis 
CREATE OR REPLACE VIEW clean.fact_orders AS
SELECT
    oa.order_id,
    oa.order_date,
    oa.order_month,
    oa.order_value,
    oa.payment_mode,
    oa.city,
    p.category,
    oa.customer_id,
    CASE WHEN (oa.customer_id % 5) IN (1,2,3) THEN 1 ELSE 0 END AS is_repeat
FROM clean.order_analysis oa
JOIN raw.products p
ON oa.order_id % 500 + 1 = p.product_id;    --mapping synthetic data
