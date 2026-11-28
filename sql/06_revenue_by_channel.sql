-- Business Question: Which acquisition channel generates the most revenue per customer?
--
-- Revenue per customer is driven by WHICH PLAN the customer chose.
-- Part 1 shows each channel's plan mix, Part 2 compares channels within the same plan.

-- Part 1: channel overview, including the share of Enterprise customers
WITH customer_revenue AS (
    SELECT
        c.customer_id,
        c.acquisition_channel,
        pl.plan_name,
        SUM(p.amount) AS total_revenue
    FROM customers c
    JOIN subscriptions s ON c.customer_id = s.customer_id
    JOIN plans pl ON pl.plan_id = s.plan_id
    JOIN payments p
        ON s.subscription_id = p.subscription_id
        AND p.status = 'succeeded'
    GROUP BY c.customer_id, c.acquisition_channel, pl.plan_name
)
SELECT
    acquisition_channel,
    COUNT(*) AS customer_count,
    ROUND(SUM(total_revenue), 2) AS total_revenue,
    ROUND(AVG(total_revenue), 2) AS avg_revenue_per_customer,
    ROUND(100.0 * COUNT(*) FILTER (WHERE plan_name = 'Enterprise') / COUNT(*), 1) AS pct_enterprise
FROM customer_revenue
GROUP BY acquisition_channel
ORDER BY avg_revenue_per_customer DESC;

-- Part 2: the same comparison within each plan
WITH customer_revenue AS (
    SELECT
        c.customer_id,
        c.acquisition_channel,
        pl.plan_name,
        SUM(p.amount) AS total_revenue
    FROM customers c
    JOIN subscriptions s ON c.customer_id = s.customer_id
    JOIN plans pl ON pl.plan_id = s.plan_id
    JOIN payments p
        ON s.subscription_id = p.subscription_id
        AND p.status = 'succeeded'
    GROUP BY c.customer_id, c.acquisition_channel, pl.plan_name
)
SELECT
    plan_name,
    acquisition_channel,
    COUNT(*) AS customer_count,
    ROUND(AVG(total_revenue), 2) AS avg_revenue_per_customer
FROM customer_revenue
GROUP BY plan_name, acquisition_channel
ORDER BY plan_name, avg_revenue_per_customer DESC;