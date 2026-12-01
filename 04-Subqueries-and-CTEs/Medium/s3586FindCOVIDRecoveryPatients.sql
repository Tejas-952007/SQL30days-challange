WITH first_pos AS (
    SELECT
        patient_id,
        MIN(test_date) AS pos_date
    FROM covid_tests
    WHERE result = 'Positive'
    GROUP BY patient_id
),
first_neg AS (
    SELECT
        fp.patient_id,
        fp.pos_date,
        MIN(ct.test_date) AS neg_date
    FROM first_pos fp
    JOIN covid_tests ct
        ON fp.patient_id = ct.patient_id
       AND ct.result = 'Negative'
       AND ct.test_date > fp.pos_date
    GROUP BY fp.patient_id, fp.pos_date
)
SELECT
    p.patient_id,
    p.patient_name,
    p.age,
    DATEDIFF(fn.neg_date, fn.pos_date) AS recovery_time
FROM first_neg fn
JOIN patients p ON fn.patient_id = p.patient_id
ORDER BY recovery_time ASC, p.patient_name ASC;
