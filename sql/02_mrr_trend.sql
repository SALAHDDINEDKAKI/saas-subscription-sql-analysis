-- Business Question: How has predictable monthly revenue (MRR) changed over time?
--
-- Definition: a subscription counts toward a month's MRR if it was active at any
-- point during that month.
-- mom_growth_pct = change versus the previous month
-- yoy_growth_pct = change versus the same month one year earlier

WITH months AS (
  SELECT generate_series(
    date_trunc('month', (SELECT MIN(start_date) FROM subscriptions)),
    date_trunc('month', (SELECT MAX(payment_date) FROM payments)),
    '1 month'
  )::date AS month_start
),
monthly_mrr AS (
  SELECT
    m.month_start,
    SUM(pl.monthly_price) AS mrr
  FROM months m
  JOIN subscriptions s
    ON s.start_date <= (m.month_start + INTERVAL '1 month' - INTERVAL '1 day')
    AND (s.cancel_date IS NULL OR s.cancel_date >= m.month_start)
  JOIN plans pl ON pl.plan_id = s.plan_id
  GROUP BY m.month_start
)
SELECT
  month_start,
  ROUND(mrr, 2) AS mrr,
  ROUND((mrr - LAG(mrr) OVER (ORDER BY month_start))
        / NULLIF(LAG(mrr) OVER (ORDER BY month_start), 0) * 100, 1) AS mom_growth_pct,
  ROUND((mrr - LAG(mrr, 12) OVER (ORDER BY month_start))
        / NULLIF(LAG(mrr, 12) OVER (ORDER BY month_start), 0) * 100, 1) AS yoy_growth_pct
FROM monthly_mrr
ORDER BY month_start;