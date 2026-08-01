WITH customer_revenue AS (
    SELECT
        c.customer_id,
        c.region,
        SUM(p.amount) AS total_revenue
    FROM customers c
    JOIN subscriptions s ON c.customer_id = s.customer_id
    JOIN payments p
        ON s.subscription_id = p.subscription_id
        AND p.status = 'succeeded'
    GROUP BY c.customer_id, c.region
)
SELECT
    region,
    COUNT(*) AS customer_count,
    ROUND(SUM(total_revenue), 2) AS total_revenue,
    ROUND(AVG(total_revenue), 2) AS arpu
FROM customer_revenue
GROUP BY region
ORDER BY arpu DESC;