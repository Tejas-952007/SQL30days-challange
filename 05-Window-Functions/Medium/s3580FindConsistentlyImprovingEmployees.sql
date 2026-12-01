WITH last_three AS (
    SELECT
        employee_id,
        rating,
        ROW_NUMBER() OVER (PARTITION BY employee_id ORDER BY review_date DESC) AS rn
    FROM performance_reviews
),
pivoted AS (
    SELECT
        employee_id,
        MAX(CASE WHEN rn = 3 THEN rating END) AS r1,
        MAX(CASE WHEN rn = 2 THEN rating END) AS r2,
        MAX(CASE WHEN rn = 1 THEN rating END) AS r3
    FROM last_three
    WHERE rn <= 3
    GROUP BY employee_id
)
SELECT
    e.employee_id,
    e.name,
    p.r3 - p.r1 AS improvement_score
FROM pivoted p
JOIN employees e ON p.employee_id = e.employee_id
WHERE p.r1 IS NOT NULL
  AND p.r1 < p.r2
  AND p.r2 < p.r3
ORDER BY improvement_score DESC, e.name ASC;
