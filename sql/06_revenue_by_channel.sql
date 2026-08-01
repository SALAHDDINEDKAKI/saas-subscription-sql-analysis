WITH customer_revenue AS (
    SELECT
        c.customer_id,
        c.acquisition_channel,
        SUM(p.amount) AS total_revenue
    FROM customers c
    JOIN subscriptions s ON c.customer_id = s.customer_id
    JOIN payments p
        ON s.subscription_id = p.subscription_id
        AND p.status = 'succeeded'
    GROUP BY c.customer_id, c.acquisition_channel
)
SELECT
    acquisition_channel,
    COUNT(*) AS customer_count,
    ROUND(SUM(total_revenue), 2) AS total_revenue,
    ROUND(AVG(total_revenue), 2) AS avg_revenue_per_customer
FROM customer_revenue
GROUP BY acquisition_channel
ORDER BY avg_revenue_per_customer DESC;