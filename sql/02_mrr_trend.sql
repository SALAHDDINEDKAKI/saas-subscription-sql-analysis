-- Business Question: How has predictable monthly revenue (MRR) changed over time?
-- MRR is the core health metric of a subscription business, used to track growth
-- month over month.

WITH months AS (
  SELECT generate_series(
    date_trunc('month', (SELECT MIN(start_date) FROM subscriptions)),
    date_trunc('month', (SELECT MAX(payment_date) FROM payments)),
    '1 month'
  )::date AS month_start
)
SELECT
  m.month_start,
  ROUND(SUM(pl.monthly_price), 2) AS mrr
FROM months m
JOIN subscriptions s
  ON s.start_date <= (m.month_start + INTERVAL '1 month' - INTERVAL '1 day')
  AND (s.cancel_date IS NULL OR s.cancel_date >= m.month_start)
JOIN plans pl ON pl.plan_id = s.plan_id
GROUP BY m.month_start
ORDER BY m.month_start;