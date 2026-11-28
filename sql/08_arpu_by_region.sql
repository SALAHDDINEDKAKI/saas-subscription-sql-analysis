-- Business Question: How does revenue per customer vary by geographic region?
--
-- monthly_arpu                      = revenue collected / billed customer-months
-- avg_lifetime_revenue_per_customer = total revenue per customer to date
-- pct_enterprise shows each region's plan mix, which drives most of the gap.

-- Part 1: region overview
WITH customer_revenue AS (
    SELECT
        c.customer_id,
        c.region,
        pl.plan_name,
        COALESCE(SUM(p.amount) FILTER (WHERE p.status = 'succeeded'), 0) AS total_revenue,
        COUNT(p.payment_id) AS billed_months
    FROM customers c
    JOIN subscriptions s ON c.customer_id = s.customer_id
    JOIN plans pl ON pl.plan_id = s.plan_id
    JOIN payments p ON s.subscription_id = p.subscription_id
    GROUP BY c.customer_id, c.region, pl.plan_name
)
SELECT
    region,
    COUNT(*) AS customer_count,
    ROUND(SUM(total_revenue), 2) AS total_revenue,
    ROUND(SUM(total_revenue) / SUM(billed_months), 2) AS monthly_arpu,
    ROUND(AVG(total_revenue), 2) AS avg_lifetime_revenue_per_customer,
    ROUND(100.0 * COUNT(*) FILTER (WHERE plan_name = 'Enterprise') / COUNT(*), 1) AS pct_enterprise
FROM customer_revenue
GROUP BY region
ORDER BY monthly_arpu DESC;

-- Part 2: lifetime revenue per customer within each plan
WITH customer_revenue AS (
    SELECT
        c.customer_id,
        c.region,
        pl.plan_name,
        SUM(p.amount) AS total_revenue
    FROM customers c
    JOIN subscriptions s ON c.customer_id = s.customer_id
    JOIN plans pl ON pl.plan_id = s.plan_id
    JOIN payments p
        ON s.subscription_id = p.subscription_id
        AND p.status = 'succeeded'
    GROUP BY c.customer_id, c.region, pl.plan_name
)
SELECT
    plan_name,
    region,
    COUNT(*) AS customer_count,
    ROUND(AVG(total_revenue), 2) AS avg_lifetime_revenue_per_customer
FROM customer_revenue
GROUP BY plan_name, region
ORDER BY plan_name, avg_lifetime_revenue_per_customer DESC;