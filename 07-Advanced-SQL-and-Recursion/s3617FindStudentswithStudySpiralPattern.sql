WITH ordered_sessions AS (
    SELECT
        student_id,
        subject,
        session_date,
        hours_studied,
        ROW_NUMBER() OVER (PARTITION BY student_id ORDER BY session_date ASC, session_id ASC) AS rn,
        DATEDIFF(
            session_date,
            LAG(session_date) OVER (PARTITION BY student_id ORDER BY session_date ASC, session_id ASC)
        ) AS gap
    FROM study_sessions
),
student_stats AS (
    SELECT
        student_id,
        COUNT(*) AS total_sessions,
        COUNT(DISTINCT subject) AS cycle_length,
        SUM(hours_studied) AS total_study_hours,
        MAX(COALESCE(gap, 0)) AS max_gap
    FROM ordered_sessions
    GROUP BY student_id
    HAVING COUNT(DISTINCT subject) >= 3
       AND COUNT(*) >= 2 * COUNT(DISTINCT subject)
       AND MAX(COALESCE(gap, 0)) <= 2
),
cycle_check AS (
    SELECT
        os.student_id,
        ss.cycle_length,
        ss.total_study_hours,
        SUM(CASE WHEN os.subject = base.subject THEN 1 ELSE 0 END) AS matched_rows,
        ss.total_sessions
    FROM ordered_sessions os
    JOIN student_stats ss ON os.student_id = ss.student_id
    JOIN ordered_sessions base
        ON os.student_id = base.student_id
       AND base.rn = ((os.rn - 1) % ss.cycle_length) + 1
    GROUP BY os.student_id, ss.cycle_length, ss.total_study_hours, ss.total_sessions
    HAVING matched_rows = ss.total_sessions
)
SELECT
    s.student_id,
    s.student_name,
    s.major,
    c.cycle_length,
    c.total_study_hours
FROM cycle_check c
JOIN students s ON c.student_id = s.student_id
ORDER BY c.cycle_length DESC, c.total_study_hours DESC;
