-- Business Question: What is the average total revenue generated per customer, by pricing tier?
--
-- This is "revenue to date" (an LTV proxy), not a forecast.
-- churn_rate_pct    = share of all subscriptions that have canceled so far
-- monthly_churn_pct = cancellations per month of exposure (fairer)

WITH data_end AS (
    SELECT MAX(payment_date) AS end_date FROM payments
),
subscription_revenue AS (
    SELECT
        s.subscription_id,
        s.plan_id,
        s.status,
        (COALESCE(s.cancel_date, d.end_date) - s.start_date) / 30.4 AS observed_months,
        SUM(p.amount)       AS total_revenue,
        COUNT(p.payment_id) AS months_paid
    FROM subscriptions s
    CROSS JOIN data_end d
    JOIN payments p
        ON s.subscription_id = p.subscription_id
        AND p.status = 'succeeded'
    GROUP BY s.subscription_id, s.plan_id, s.status, s.cancel_date, s.start_date, d.end_date
)
SELECT
    pl.plan_name,
    COUNT(*) AS customer_count,
    ROUND(AVG(sr.total_revenue), 2) AS avg_revenue_to_date,
    ROUND(AVG(sr.months_paid), 1)   AS avg_months_paid,
    ROUND(SUM(sr.total_revenue), 2) AS total_plan_revenue,
    ROUND(100.0 * COUNT(*) FILTER (WHERE sr.status = 'canceled') / COUNT(*), 1) AS churn_rate_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE sr.status = 'canceled') / SUM(sr.observed_months), 2) AS monthly_churn_pct
FROM subscription_revenue sr
JOIN plans pl ON sr.plan_id = pl.plan_id
GROUP BY pl.plan_name
ORDER BY avg_revenue_to_date DESC;