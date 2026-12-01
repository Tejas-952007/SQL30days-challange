WITH user_totals AS (
    SELECT
        user_id,
        COUNT(*) AS total_reactions
    FROM reactions
    GROUP BY user_id
    HAVING COUNT(*) >= 5
),
reaction_counts AS (
    SELECT
        r.user_id,
        r.reaction AS dominant_reaction,
        ROUND(COUNT(*) * 1.0 / ut.total_reactions, 2) AS reaction_ratio
    FROM reactions r
    JOIN user_totals ut ON r.user_id = ut.user_id
    GROUP BY r.user_id, r.reaction, ut.total_reactions
    HAVING COUNT(*) * 1.0 / ut.total_reactions >= 0.60
)
SELECT
    user_id,
    dominant_reaction,
    reaction_ratio
FROM reaction_counts
ORDER BY reaction_ratio DESC, user_id ASC;
