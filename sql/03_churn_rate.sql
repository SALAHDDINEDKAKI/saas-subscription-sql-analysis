-- Business Question: What percentage of active customers cancel each month?
-- Churn rate is typically reported alongside MRR to show whether growth is
-- sustainable.

WITH months AS (
  SELECT generate_series(
    date_trunc('month', (SELECT MIN(start_date) FROM subscriptions)),
    date_trunc('month', (SELECT MAX(payment_date) FROM payments)),
    '1 month'
  )::date AS month_start
),
active_start_of_month AS (
  SELECT m.month_start, COUNT(*) AS active_customers
  FROM months m
  JOIN subscriptions s
    ON s.start_date < m.month_start
    AND (s.cancel_date IS NULL OR s.cancel_date >= m.month_start)
  GROUP BY m.month_start
),
canceled_in_month AS (
  SELECT date_trunc('month', cancel_date)::date AS month_start, COUNT(*) AS churned
  FROM subscriptions
  WHERE cancel_date IS NOT NULL
  GROUP BY 1
)
SELECT
  a.month_start,
  a.active_customers,
  COALESCE(c.churned, 0) AS churned_customers,
  ROUND(COALESCE(c.churned, 0)::numeric / NULLIF(a.active_customers, 0) * 100, 2) AS churn_rate_pct
FROM active_start_of_month a
LEFT JOIN canceled_in_month c ON a.month_start = c.month_start
ORDER BY a.month_start;