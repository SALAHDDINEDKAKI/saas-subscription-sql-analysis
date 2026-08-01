WITH subscription_revenue AS (
    SELECT
        s.subscription_id,
        s.plan_id,
        SUM(p.amount) AS total_revenue
    FROM subscriptions s
    JOIN payments p
        ON s.subscription_id = p.subscription_id
        AND p.status = 'succeeded'
    GROUP BY s.subscription_id, s.plan_id
)
SELECT
    pl.plan_name,
    COUNT(*) AS customer_count,
    ROUND(AVG(sr.total_revenue), 2) AS avg_ltv,
    ROUND(SUM(sr.total_revenue), 2) AS total_plan_revenue
FROM subscription_revenue sr
JOIN plans pl ON sr.plan_id = pl.plan_id
GROUP BY pl.plan_name
ORDER BY avg_ltv DESC;