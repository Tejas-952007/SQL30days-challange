WITH RECURSIVE words AS (
    SELECT
        content_id,
        content_text,
        1 AS pos,
        SUBSTRING_INDEX(content_text, ' ', 1) AS word,
        CASE
            WHEN LOCATE(' ', content_text) > 0
            THEN SUBSTRING(content_text, LOCATE(' ', content_text) + 1)
            ELSE NULL
        END AS rest
    FROM user_content
    UNION ALL
    SELECT
        content_id,
        content_text,
        pos + 1,
        SUBSTRING_INDEX(rest, ' ', 1),
        CASE
            WHEN LOCATE(' ', rest) > 0
            THEN SUBSTRING(rest, LOCATE(' ', rest) + 1)
            ELSE NULL
        END
    FROM words
    WHERE rest IS NOT NULL
),
hyphen_parts AS (
    SELECT
        content_id,
        pos,
        1 AS hpos,
        SUBSTRING_INDEX(word, '-', 1) AS part,
        CASE
            WHEN word REGEXP '^[a-zA-Z]+(-[a-zA-Z]+)+$' AND LOCATE('-', word) > 0
            THEN SUBSTRING(word, LOCATE('-', word) + 1)
            ELSE NULL
        END AS hrest,
        word
    FROM words
    UNION ALL
    SELECT
        content_id,
        pos,
        hpos + 1,
        SUBSTRING_INDEX(hrest, '-', 1),
        CASE
            WHEN LOCATE('-', hrest) > 0
            THEN SUBSTRING(hrest, LOCATE('-', hrest) + 1)
            ELSE NULL
        END,
        word
    FROM hyphen_parts
    WHERE hrest IS NOT NULL
),
transformed_parts AS (
    SELECT
        content_id,
        pos,
        hpos,
        CASE
            WHEN word = '' THEN ''
            WHEN word NOT REGEXP '^[a-zA-Z]' THEN word
            WHEN word REGEXP '^[a-zA-Z]+(-[a-zA-Z]+)+$'
                THEN CONCAT(UPPER(LEFT(part, 1)), LOWER(SUBSTRING(part, 2)))
            ELSE CONCAT(UPPER(LEFT(word, 1)), LOWER(SUBSTRING(word, 2)))
        END AS new_part
    FROM hyphen_parts
),
transformed_words AS (
    SELECT
        content_id,
        pos,
        GROUP_CONCAT(new_part ORDER BY hpos SEPARATOR '-') AS new_word
    FROM transformed_parts
    GROUP BY content_id, pos
)
SELECT
    u.content_id,
    u.content_text AS original_text,
    GROUP_CONCAT(tw.new_word ORDER BY tw.pos SEPARATOR ' ') AS converted_text
FROM user_content u
JOIN transformed_words tw ON u.content_id = tw.content_id
GROUP BY u.content_id, u.content_text
ORDER BY u.content_id ASC;
