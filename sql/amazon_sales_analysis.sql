-- Note: Net sales exclude cancelled orders.
-- 1 order can have a few rows, to calculate orders COUNT(DISTINCT) is used. 

-- 1. Total rows and Total Orders 
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT order_id) AS total_orders
FROM amazon_sales;

-- 2. Check data structure
SELECT * FROM amazon_sales LIMIT 5;

-- 3. Order status distribution
SELECT status, COUNT(DISTINCT order_id) AS total_orders
FROM amazon_sales
GROUP BY status
ORDER BY total_orders DESC;

-- 4. Fulfilment distribution
SELECT fulfilment, COUNT(DISTINCT order_id) AS total_orders
FROM amazon_sales
GROUP BY fulfilment
ORDER BY total_orders DESC;

-- 5. Total Sales (INR)
SELECT
    SUM(amount) AS gross_sales,
    SUM(amount) FILTER (WHERE status = 'Cancelled') AS cancelled_sales,
    SUM(amount) FILTER (WHERE status <> 'Cancelled') AS net_sales,
    ROUND(100.0 * COUNT(DISTINCT order_id) FILTER (WHERE status = 'Cancelled')
          / COUNT(DISTINCT order_id), 2) AS cancellation_rate
FROM amazon_sales;

-- 6. Average Order Value (INR)
SELECT SUM(amount) / COUNT(DISTINCT order_id) AS average_order_value
FROM amazon_sales
WHERE status <> 'Cancelled' AND amount > 0;

-- 7. Monthly Sales Trend
SELECT DATE_TRUNC('month', date::date)::date AS sales_month, SUM(amount) AS total_sales
FROM amazon_sales
WHERE status <> 'Cancelled'
GROUP BY 1
ORDER BY 1;

-- 8. Sales and Ranking by Category  
SELECT category,
       SUM(amount) AS total_sales,
       COUNT(DISTINCT order_id) AS total_orders,
       RANK() OVER (ORDER BY SUM(amount) DESC) AS sales_rank
FROM amazon_sales
WHERE status <> 'Cancelled' AND amount IS NOT NULL
GROUP BY category
ORDER BY sales_rank;

-- 9. Amazon vs Merchant
SELECT fulfilment, SUM(amount) AS total_sales, COUNT(DISTINCT order_id) AS total_orders
FROM amazon_sales
WHERE status <> 'Cancelled'
GROUP BY fulfilment
ORDER BY total_sales DESC;

-- 10. Cancellation Rate by Category (%)
SELECT category,
       COUNT(DISTINCT CASE WHEN status = 'Cancelled' THEN order_id END) AS cancelled_orders,
       COUNT(DISTINCT order_id) AS total_orders,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN status = 'Cancelled' THEN order_id END)
             / COUNT(DISTINCT order_id), 2) AS cancellation_rate
FROM amazon_sales
GROUP BY category
ORDER BY cancellation_rate DESC;

-- 11. Net Sales by State (Top 20)
SELECT ship_state, SUM(amount) AS net_sales
FROM amazon_sales
WHERE status <> 'Cancelled' AND ship_state <> 'Unknown'
GROUP BY ship_state
ORDER BY net_sales DESC NULLS LAST
LIMIT 20;

-- Data Quality Validation
-- 12. Rows with missing amount
SELECT COUNT(*) AS missing_amount_count FROM amazon_sales WHERE amount IS NULL;

-- 13. Orders with more than one row.
SELECT order_id, COUNT(*) AS line_count
FROM amazon_sales
GROUP BY order_id
HAVING COUNT(*) > 1;

-- 14. Check invalid qty
SELECT status, COUNT(*) AS total_rows
FROM amazon_sales
WHERE qty <= 0
GROUP BY status;

-- 15. View for monthly sales trend (for dashboard)
CREATE OR REPLACE VIEW monthly_sales AS
SELECT DATE_TRUNC('month', date::date)::date AS sales_month, SUM(amount) AS total_sales
FROM amazon_sales
WHERE status <> 'Cancelled'
GROUP BY 1;

SELECT * FROM monthly_sales ORDER BY sales_month;
