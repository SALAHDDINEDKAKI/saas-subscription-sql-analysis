WITH sub_failures AS (
    SELECT
        subscription_id,
        COUNT(*) FILTER (WHERE status = 'failed') AS failed_payment_count
    FROM payments
    GROUP BY subscription_id
),
tagged AS (
    SELECT
        s.subscription_id,
        s.status,
        CASE WHEN sf.failed_payment_count > 0 THEN 'Had a failed payment'
             ELSE 'No failed payments' END AS payment_history
    FROM subscriptions s
    JOIN sub_failures sf ON s.subscription_id = sf.subscription_id
)
SELECT
    payment_history,
    COUNT(*) AS subscription_count,
    COUNT(*) FILTER (WHERE status = 'canceled') AS canceled_count,
    ROUND(COUNT(*) FILTER (WHERE status = 'canceled')::numeric / COUNT(*) * 100, 2) AS cancellation_rate_pct
FROM tagged
GROUP BY payment_history
ORDER BY payment_history;