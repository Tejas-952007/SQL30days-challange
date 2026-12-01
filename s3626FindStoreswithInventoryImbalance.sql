WITH ranked_inv AS (
    SELECT
        store_id,
        product_name,
        quantity,
        ROW_NUMBER() OVER (PARTITION BY store_id ORDER BY price DESC, inventory_id ASC) AS rn_exp,
        ROW_NUMBER() OVER (PARTITION BY store_id ORDER BY price ASC, inventory_id ASC) AS rn_chp,
        COUNT(*) OVER (PARTITION BY store_id) AS prod_cnt
    FROM inventory
),
store_extremes AS (
    SELECT
        store_id,
        MAX(CASE WHEN rn_exp = 1 THEN product_name END) AS most_exp_product,
        MAX(CASE WHEN rn_exp = 1 THEN quantity END) AS most_exp_qty,
        MAX(CASE WHEN rn_chp = 1 THEN product_name END) AS cheapest_product,
        MAX(CASE WHEN rn_chp = 1 THEN quantity END) AS cheapest_qty
    FROM ranked_inv
    WHERE prod_cnt >= 3
    GROUP BY store_id
)
SELECT
    s.store_id,
    s.store_name,
    s.location,
    se.most_exp_product,
    se.cheapest_product,
    ROUND(se.cheapest_qty * 1.0 / se.most_exp_qty, 2) AS imbalance_ratio
FROM store_extremes se
JOIN stores s ON se.store_id = s.store_id
WHERE se.most_exp_qty < se.cheapest_qty
ORDER BY imbalance_ratio DESC, s.store_name ASC;
