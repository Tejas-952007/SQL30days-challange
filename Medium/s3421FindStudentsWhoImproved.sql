WITH ranked AS (
    SELECT
        student_id,
        subject,
        score,
        ROW_NUMBER() OVER (PARTITION BY student_id, subject ORDER BY exam_date ASC) AS rn_first,
        ROW_NUMBER() OVER (PARTITION BY student_id, subject ORDER BY exam_date DESC) AS rn_last,
        COUNT(*) OVER (PARTITION BY student_id, subject) AS exam_cnt
    FROM Scores
)
SELECT
    student_id,
    subject,
    MAX(CASE WHEN rn_first = 1 THEN score END) AS first_score,
    MAX(CASE WHEN rn_last = 1 THEN score END) AS latest_score
FROM ranked
WHERE exam_cnt >= 2
GROUP BY student_id, subject
HAVING latest_score > first_score
ORDER BY student_id ASC, subject ASC;
