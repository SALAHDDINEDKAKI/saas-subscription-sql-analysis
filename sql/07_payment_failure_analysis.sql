-- Business Question: How often do payments fail, and are customers with a failed
-- payment more likely to cancel afterward?

-- Part 1: overall payment failure rate
SELECT
    COUNT(*) AS total_payments,
    COUNT(*) FILTER (WHERE status = 'failed') AS failed_payments,
    ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'failed') / COUNT(*), 2) AS failure_rate_pct
FROM payments;

-- Part 2: NAIVE comparison (misleading, kept to show why it needs adjusting)
-- Long-lived subscriptions have more billing cycles, so more chances to see a failure.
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

-- Part 3: FAIR comparison (adjusted for exposure)
-- For each billing event: did the subscription cancel within 90 days AFTER it?
-- Only events with a full 90 days of follow-up in the data are included.
WITH data_end AS (
    SELECT MAX(payment_date) AS end_date FROM payments
),
billing_events AS (
    SELECT
        p.status AS payment_status,
        p.payment_date,
        s.cancel_date
    FROM payments p
    JOIN subscriptions s ON s.subscription_id = p.subscription_id
    CROSS JOIN data_end d
    WHERE p.payment_date + 90 <= d.end_date
)
SELECT
    payment_status,
    COUNT(*) AS billing_events,
    COUNT(*) FILTER (
        WHERE cancel_date > payment_date AND cancel_date <= payment_date + 90
    ) AS canceled_within_90d,
    ROUND(100.0 * COUNT(*) FILTER (
        WHERE cancel_date > payment_date AND cancel_date <= payment_date + 90
    ) / COUNT(*), 2) AS cancel_within_90d_pct
FROM billing_events
GROUP BY payment_status
ORDER BY payment_status;