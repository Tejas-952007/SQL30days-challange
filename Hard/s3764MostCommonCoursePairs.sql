WITH top_users AS (
    SELECT user_id
    FROM course_completions
    GROUP BY user_id
    HAVING COUNT(*) >= 5
       AND AVG(course_rating) >= 4
),
transitions AS (
    SELECT
        cc.course_name AS first_course,
        LEAD(cc.course_name) OVER (
            PARTITION BY cc.user_id
            ORDER BY cc.completion_date ASC, cc.course_id ASC
        ) AS second_course
    FROM course_completions cc
    JOIN top_users tu ON cc.user_id = tu.user_id
)
SELECT
    first_course,
    second_course,
    COUNT(*) AS transition_count
FROM transitions
WHERE second_course IS NOT NULL
GROUP BY first_course, second_course
ORDER BY transition_count DESC, first_course ASC, second_course ASC;
