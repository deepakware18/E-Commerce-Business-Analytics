-- E-Commerce Business Analytics | MySQL 8+
-- Load CSVs into tables named orders, customers, products.
-- Run data-quality checks before KPI analysis.

-- 1. Duplicate order IDs
SELECT order_id, COUNT(*) AS row_count
FROM orders GROUP BY order_id HAVING COUNT(*) > 1;

-- 2. Missing values
SELECT
  SUM(payment_method IS NULL) AS missing_payment_method,
  SUM(shipping_days IS NULL) AS missing_shipping_days
FROM orders;

-- 3. Monthly sales and profit (exclude cancelled orders)
SELECT DATE_FORMAT(order_date, '%Y-%m') AS order_month,
       ROUND(SUM(net_sales),2) AS net_sales,
       ROUND(SUM(profit),2) AS profit,
       COUNT(DISTINCT order_id) AS orders
FROM orders
WHERE order_status <> 'Cancelled'
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY order_month;

-- 4. Category profitability
SELECT category, ROUND(SUM(net_sales),2) AS revenue,
       ROUND(SUM(profit),2) AS profit,
       ROUND(100*SUM(profit)/NULLIF(SUM(net_sales),0),2) AS margin_pct
FROM orders
WHERE order_status <> 'Cancelled'
GROUP BY category ORDER BY profit DESC;

-- 5. Top 10 products by profit
SELECT product_id, category, SUM(quantity) AS units,
       ROUND(SUM(net_sales),2) AS revenue, ROUND(SUM(profit),2) AS profit
FROM orders WHERE order_status <> 'Cancelled'
GROUP BY product_id, category ORDER BY profit DESC LIMIT 10;

-- 6. Regional performance (join customer dimension)
SELECT c.state, c.city, ROUND(SUM(o.net_sales),2) AS revenue,
       ROUND(SUM(o.profit),2) AS profit
FROM orders o JOIN customers c ON o.customer_id=c.customer_id
WHERE o.order_status <> 'Cancelled'
GROUP BY c.state,c.city ORDER BY revenue DESC;

-- 7. Customer repeat purchase summary
SELECT customer_id, COUNT(DISTINCT order_id) AS order_count,
       ROUND(SUM(net_sales),2) AS lifetime_revenue
FROM orders WHERE order_status <> 'Cancelled'
GROUP BY customer_id HAVING COUNT(DISTINCT order_id)>1
ORDER BY lifetime_revenue DESC;

-- 8. Discount impact
SELECT CASE
         WHEN discount_pct=0 THEN '0%'
         WHEN discount_pct<=0.10 THEN '1-10%'
         WHEN discount_pct<=0.20 THEN '11-20%'
         ELSE 'Above 20%'
       END AS discount_band,
       ROUND(SUM(net_sales),2) AS revenue,
       ROUND(SUM(profit),2) AS profit,
       ROUND(100*SUM(profit)/NULLIF(SUM(net_sales),0),2) AS margin_pct
FROM orders WHERE order_status <> 'Cancelled'
GROUP BY discount_band ORDER BY MIN(discount_pct);

-- 9. Shipping performance
SELECT shipping_mode, ROUND(AVG(shipping_days),2) AS avg_shipping_days,
       COUNT(*) AS order_lines
FROM orders WHERE order_status='Delivered'
GROUP BY shipping_mode;

-- 10. Month-over-month sales growth
WITH monthly AS (
  SELECT DATE_FORMAT(order_date,'%Y-%m') AS month,
         SUM(net_sales) AS revenue
  FROM orders WHERE order_status <> 'Cancelled'
  GROUP BY DATE_FORMAT(order_date,'%Y-%m')
), lagged AS (
  SELECT month, revenue,
         LAG(revenue) OVER (ORDER BY month) AS previous_revenue
  FROM monthly
)
SELECT month, ROUND(revenue,2) AS revenue,
       ROUND(100*(revenue-previous_revenue)/NULLIF(previous_revenue,0),2) AS mom_growth_pct
FROM lagged ORDER BY month;

-- 11. Customer ranking by revenue
SELECT customer_id, SUM(net_sales) AS revenue,
       DENSE_RANK() OVER (ORDER BY SUM(net_sales) DESC) AS revenue_rank
FROM orders WHERE order_status <> 'Cancelled'
GROUP BY customer_id;

-- 12. Returns and cancellations
SELECT order_status, COUNT(DISTINCT order_id) AS orders,
       ROUND(SUM(net_sales),2) AS order_value
FROM orders GROUP BY order_status;
