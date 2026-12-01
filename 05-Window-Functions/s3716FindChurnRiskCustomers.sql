WITH user_summary AS (
    SELECT
        user_id,
        MAX(monthly_amount) AS max_historical_amount,
        DATEDIFF(MAX(event_date), MIN(event_date)) AS days_as_subscriber,
        SUM(CASE WHEN event_type = 'downgrade' THEN 1 ELSE 0 END) AS downgrade_cnt
    FROM subscription_events
    GROUP BY user_id
),
latest_event AS (
    SELECT
        user_id,
        event_type,
        plan_name,
        monthly_amount,
        ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY event_date DESC, event_id DESC) AS rn
    FROM subscription_events
)
SELECT
    le.user_id,
    le.plan_name AS current_plan,
    le.monthly_amount AS current_monthly_amount,
    us.max_historical_amount,
    us.days_as_subscriber
FROM latest_event le
JOIN user_summary us ON le.user_id = us.user_id
WHERE le.rn = 1
  AND le.event_type != 'cancel'
  AND us.downgrade_cnt >= 1
  AND le.monthly_amount < 0.5 * us.max_historical_amount
  AND us.days_as_subscriber >= 60
ORDER BY us.days_as_subscriber DESC, le.user_id ASC;
