-- 03 — Running total of monthly revenue
-- Business question: How does revenue build up through the year, month by month?
-- A recursive month spine keeps zero-sales months in the series,
-- so a gap month is a real 0, not a missing row.
-- Teaches: SUM() OVER (ORDER BY ...), cumulative windows, strftime for months.
-- The default window (UNBOUNDED PRECEDING to CURRENT ROW) is what makes
-- this a running total instead of a plain monthly total.
-- Run: sqlite3 data/demo.db < sql/03_running_total_monthly_revenue.sql

WITH RECURSIVE bounds AS (
    SELECT MIN(strftime('%Y-%m', order_date)) AS first_month,
           MAX(strftime('%Y-%m', order_date)) AS last_month
    FROM orders
),
spine(month) AS (
    SELECT first_month FROM bounds WHERE first_month IS NOT NULL
    UNION ALL
    SELECT strftime('%Y-%m', date(month || '-01', '+1 month'))
    FROM spine, bounds WHERE month < bounds.last_month
),
monthly AS (
    SELECT
        strftime('%Y-%m', o.order_date) AS month,
        SUM(oi.quantity * oi.unit_price_at_sale) AS revenue,
        COUNT(DISTINCT o.order_id) AS orders
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    GROUP BY strftime('%Y-%m', o.order_date)
)
SELECT
    s.month,
    COALESCE(m.revenue, 0) AS revenue,
    COALESCE(m.orders, 0) AS orders,
    SUM(COALESCE(m.revenue, 0)) OVER (ORDER BY s.month) AS running_total
FROM spine s
LEFT JOIN monthly m ON m.month = s.month
ORDER BY s.month;
