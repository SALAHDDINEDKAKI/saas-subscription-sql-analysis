WITH cohorts AS (
    SELECT
        subscription_id,
        date_trunc('month', start_date)::date AS cohort_month,
        cancel_date
    FROM subscriptions
),
cohort_sizes AS (
    SELECT cohort_month, COUNT(*) AS cohort_size
    FROM cohorts
    GROUP BY cohort_month
),
data_end AS (
    SELECT DATE '2024-12-31' AS max_date
)
SELECT
    c.cohort_month,
    cs.cohort_size,

    CASE WHEN c.cohort_month + INTERVAL '1 month' <= d.max_date THEN
        ROUND(COUNT(*) FILTER (
            WHERE cancel_date IS NULL OR cancel_date >= c.cohort_month + INTERVAL '1 month'
        )::numeric / cs.cohort_size * 100, 1)
    END AS retained_month_1_pct,

    CASE WHEN c.cohort_month + INTERVAL '3 month' <= d.max_date THEN
        ROUND(COUNT(*) FILTER (
            WHERE cancel_date IS NULL OR cancel_date >= c.cohort_month + INTERVAL '3 month'
        )::numeric / cs.cohort_size * 100, 1)
    END AS retained_month_3_pct,

    CASE WHEN c.cohort_month + INTERVAL '6 month' <= d.max_date THEN
        ROUND(COUNT(*) FILTER (
            WHERE cancel_date IS NULL OR cancel_date >= c.cohort_month + INTERVAL '6 month'
        )::numeric / cs.cohort_size * 100, 1)
    END AS retained_month_6_pct,

    CASE WHEN c.cohort_month + INTERVAL '12 month' <= d.max_date THEN
        ROUND(COUNT(*) FILTER (
            WHERE cancel_date IS NULL OR cancel_date >= c.cohort_month + INTERVAL '12 month'
        )::numeric / cs.cohort_size * 100, 1)
    END AS retained_month_12_pct

FROM cohorts c
JOIN cohort_sizes cs ON c.cohort_month = cs.cohort_month
CROSS JOIN data_end d
GROUP BY c.cohort_month, cs.cohort_size, d.max_date
ORDER BY c.cohort_month;