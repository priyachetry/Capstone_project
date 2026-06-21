create database sales_data;
use sales_data;
select * from transactions

DROP TABLE IF EXISTS stg_orders;

SELECT
    order_id,
    customer_id,
    CAST(order_date AS DATE) AS order_date,
    total_amount
INTO stg_orders
FROM transactions
WHERE order_id IS NOT NULL;

SELECT * FROM stg_orders;


DROP TABLE IF EXISTS int_customer_metrics;

SELECT
    customer_id,
    COUNT(order_id) AS total_orders,
    SUM(total_amount) AS total_spend,
    MAX(order_date) AS last_order_date
INTO int_customer_metrics
FROM stg_orders
GROUP BY customer_id;

SELECT * FROM int_customer_metrics;


DROP TABLE IF EXISTS mart_monthly_revenue;

SELECT
    FORMAT(order_date, 'yyyy-MM') AS month,
    SUM(total_amount) AS revenue
INTO mart_monthly_revenue
FROM stg_orders
GROUP BY FORMAT(order_date, 'yyyy-MM');

DROP TABLE IF EXISTS mart_monthly_revenue_final;

SELECT 
    a.month,
    a.revenue,
    b.revenue AS last_month_revenue,
    (a.revenue - b.revenue) AS revenue_change
INTO mart_monthly_revenue_final
FROM mart_monthly_revenue a
LEFT JOIN mart_monthly_revenue b
ON b.month = FORMAT(
    DATEADD(MONTH, -1, CAST(a.month + '-01' AS DATE)),
    'yyyy-MM'
);
SELECT * FROM mart_monthly_revenue_final;

-- Unique customer_id
SELECT customer_id, COUNT(*)
FROM int_customer_metrics
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Not null order_date
SELECT * FROM stg_orders
WHERE order_date IS NULL;

-- Revenue > 0
SELECT * FROM stg_orders
WHERE total_amount <= 0;

