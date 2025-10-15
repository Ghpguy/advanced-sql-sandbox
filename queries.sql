SELECT
    c.name,
    MAX(o.order_date) AS latest_order
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id
ORDER BY c.name;


SELECT DISTINCT
    c.name,
    MAX(o.order_date) OVER (PARTITION BY c.customer_id) AS latest_order
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
ORDER BY c.name;

WITH DailySales AS (
    SELECT o.order_date, 
    SUM(p.price * oi.quantity) AS total_sales
    FROM Orders o
    JOIN OrderItems oi ON o.order_id = oi.order_id
    JOIN Products p ON p.product_id = oi.product_id
    GROUP BY o.order_date
),
RunningTotal AS (
    SELECT order_date, total_sales, total_sales AS running_total
    FROM DailySales
    WHERE order_date = (SELECT MIN(order_date) FROM DailySales)
    UNION ALL
    SELECT ds.order_date, ds.total_sales, rt.running_total + ds.total_sales
    FROM DailySales ds
    JOIN RunningTotal rt
    ON ds.order_date = (SELECT MIN(order_date) FROM DailySales WHERE order_date > rt.order_date)
)
SELECT * FROM RunningTotal;

WITH customer_orders AS (
    SELECT
        c.customer_id,
        c.name,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM Customers c
    LEFT JOIN Orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id
),
retention AS (
    SELECT
        COUNT(CASE WHEN order_count > 1 THEN 1 END) AS repeat_customers,
        COUNT(*) AS total_customers
    FROM customer_orders
)
SELECT
    repeat_customers,
    total_customers,
    ROUND(100.0 * repeat_customers / total_customers, 2) AS retention_rate
FROM retention;



WITH monthly_sales AS (
    SELECT
        STRFTIME('%Y-%m', o.order_date) AS month,
        p.category,
        ROUND(SUM(p.price * oi.quantity), 2) AS revenue
    FROM Orders o
    JOIN OrderItems oi ON o.order_id = oi.order_id
    JOIN Products p ON p.product_id = oi.product_id
    GROUP BY 1, 2
),
growth AS (
    SELECT
        category,
        month,
        revenue,
        LAG(revenue) OVER (PARTITION BY category ORDER BY month) AS prev_revenue
    FROM monthly_sales
)
SELECT
    category,
    month,
    revenue,
    ROUND(100.0 * (revenue - prev_revenue) / prev_revenue, 2) AS month_over_month_growth
FROM growth
ORDER BY category, month;


WITH customer_first_purchase AS (
    SELECT
        c.customer_id,
        MIN(STRFTIME('%Y-%m', o.order_date)) AS cohort_month
    FROM Customers c
    JOIN Orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id
),
customer_month_activity AS (
    SELECT
        c.customer_id,
        STRFTIME('%Y-%m', o.order_date) AS activity_month
    FROM Customers c
    JOIN Orders o ON c.customer_id = o.customer_id
),
cohort_analysis AS (
    SELECT
        fp.cohort_month,
        ca.activity_month,
        COUNT(DISTINCT ca.customer_id) AS active_customers
    FROM customer_first_purchase fp
    JOIN customer_month_activity ca
    ON fp.customer_id = ca.customer_id
    GROUP BY 1, 2
),
cohort_sizes AS (
    SELECT cohort_month, COUNT(DISTINCT customer_id) AS cohort_size
    FROM customer_first_purchase
    GROUP BY cohort_month
)
SELECT
    ca.cohort_month,
    ca.activity_month,
    ca.active_customers,
    cs.cohort_size,
    ROUND(100.0 * ca.active_customers / cs.cohort_size, 2) AS retention_percent
FROM cohort_analysis ca
JOIN cohort_sizes cs USING (cohort_month)
ORDER BY ca.cohort_month, ca.activity_month;