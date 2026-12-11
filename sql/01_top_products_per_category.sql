-- 01 — Top products per category
-- Business question: Inside each category, which 3 products earn the most?
-- Teaches: RANK() vs DENSE_RANK(), PARTITION BY, CTEs.
-- Why RANK matters: two products tied on revenue share a rank, and the
-- next rank is skipped (1, 2, 2, 4). DENSE_RANK does not skip (1, 2, 2, 3).
-- Honest note: this demo data has NO revenue tie inside any category, so
-- rank_no and dense_rank_no agree on every row below — the columns show
-- the two functions side by side, but the difference only appears when
-- a tie exists. Do not claim a tie was demonstrated.
-- Run: sqlite3 data/demo.db < sql/01_top_products_per_category.sql

WITH product_revenue AS (
    SELECT
        p.category,
        p.name AS product,
        COALESCE(SUM(oi.quantity * oi.unit_price_at_sale), 0) AS revenue
    FROM products p
    LEFT JOIN order_items oi ON oi.product_id = p.product_id
    GROUP BY p.product_id, p.category, p.name
),
ranked AS (
    SELECT
        category,
        product,
        revenue,
        RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rank_no,
        DENSE_RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS dense_rank_no
    FROM product_revenue
)
SELECT category, product, revenue, rank_no, dense_rank_no
FROM ranked
WHERE rank_no <= 3
ORDER BY category, rank_no, product;
