-- 05 — Three-month moving average of revenue
-- Business question: Is monthly revenue really trending up, or was one month a spike?
-- A recursive month spine keeps zero-sales months in the series,
-- so a gap month is a real 0, not a missing row.
-- Teaches: AVG() OVER (... ROWS BETWEEN ...), sliding frames.
-- ROWS BETWEEN 2 PRECEDING AND CURRENT ROW averages this month with the
-- two months before it. Early months average over fewer rows — that is
-- honest, and it is why the first two rows differ from a full 3-month mean.
-- Run: sqlite3 data/demo.db < sql/05_three_month_moving_average.sql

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
        SUM(oi.quantity * oi.unit_price_at_sale) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    GROUP BY strftime('%Y-%m', o.order_date)
)
SELECT
    s.month,
    COALESCE(m.revenue, 0) AS revenue,
    ROUND(
        AVG(COALESCE(m.revenue, 0)) OVER (
            ORDER BY s.month
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ),
        0
    ) AS moving_avg_3m
FROM spine s
LEFT JOIN monthly m ON m.month = s.month
ORDER BY s.month;
