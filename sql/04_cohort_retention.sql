-- Business Question: Of customers who signed up in a given month, what percentage
-- are still active 1, 3, 6, and 12 months later?
--
-- Definition: a subscription is "retained at N months" if it has not been
-- canceled before (start_date + N months). Months are counted from each
-- subscription's own start_date. A subscription is only measured once it has
-- had N full months to be observed (start_date + N months <= last payment date).

WITH data_end AS (
    SELECT MAX(payment_date) AS end_date FROM payments
),
subs AS (
    SELECT
        subscription_id,
        start_date,
        cancel_date,
        date_trunc('month', start_date)::date AS cohort_month
    FROM subscriptions
)

-- Part 1: retention by cohort month
SELECT
    s.cohort_month,
    COUNT(*) AS cohort_size,
    ROUND(100.0 * COUNT(*) FILTER (WHERE s.start_date + INTERVAL '1 month' <= d.end_date
            AND (s.cancel_date IS NULL OR s.cancel_date >= s.start_date + INTERVAL '1 month'))
        / NULLIF(COUNT(*) FILTER (WHERE s.start_date + INTERVAL '1 month' <= d.end_date), 0), 1) AS retained_month_1_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE s.start_date + INTERVAL '3 months' <= d.end_date
            AND (s.cancel_date IS NULL OR s.cancel_date >= s.start_date + INTERVAL '3 months'))
        / NULLIF(COUNT(*) FILTER (WHERE s.start_date + INTERVAL '3 months' <= d.end_date), 0), 1) AS retained_month_3_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE s.start_date + INTERVAL '6 months' <= d.end_date
            AND (s.cancel_date IS NULL OR s.cancel_date >= s.start_date + INTERVAL '6 months'))
        / NULLIF(COUNT(*) FILTER (WHERE s.start_date + INTERVAL '6 months' <= d.end_date), 0), 1) AS retained_month_6_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE s.start_date + INTERVAL '12 months' <= d.end_date
            AND (s.cancel_date IS NULL OR s.cancel_date >= s.start_date + INTERVAL '12 months'))
        / NULLIF(COUNT(*) FILTER (WHERE s.start_date + INTERVAL '12 months' <= d.end_date), 0), 1) AS retained_month_12_pct
FROM subs s
CROSS JOIN data_end d
GROUP BY s.cohort_month
ORDER BY s.cohort_month;

-- Part 2: overall retention (all eligible subscriptions pooled together)
WITH data_end AS (
    SELECT MAX(payment_date) AS end_date FROM payments
)
SELECT
    ROUND(100.0 * COUNT(*) FILTER (WHERE s.start_date + INTERVAL '3 months' <= d.end_date
            AND (s.cancel_date IS NULL OR s.cancel_date >= s.start_date + INTERVAL '3 months'))
        / COUNT(*) FILTER (WHERE s.start_date + INTERVAL '3 months' <= d.end_date), 1) AS overall_retained_3m_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE s.start_date + INTERVAL '6 months' <= d.end_date
            AND (s.cancel_date IS NULL OR s.cancel_date >= s.start_date + INTERVAL '6 months'))
        / COUNT(*) FILTER (WHERE s.start_date + INTERVAL '6 months' <= d.end_date), 1) AS overall_retained_6m_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE s.start_date + INTERVAL '12 months' <= d.end_date
            AND (s.cancel_date IS NULL OR s.cancel_date >= s.start_date + INTERVAL '12 months'))
        / COUNT(*) FILTER (WHERE s.start_date + INTERVAL '12 months' <= d.end_date), 1) AS overall_retained_12m_pct
FROM subscriptions s CROSS JOIN data_end d;