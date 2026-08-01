-- Business Question: Is the dataset internally consistent and free of structural errors?
-- Validates the data before drawing any business conclusions from it.

-- 1. Any broken date logic? (cancel_date before start_date would indicate a data bug)
SELECT *
FROM subscriptions
WHERE cancel_date < start_date;
-- Expected: 0 rows

-- 2. Any orphaned payments? (payments pointing to a subscription that doesn't exist)
SELECT COUNT(*) AS orphaned_payments
FROM payments p
LEFT JOIN subscriptions s ON p.subscription_id = s.subscription_id
WHERE s.subscription_id IS NULL;
-- Expected: 0

-- 3. Plan distribution — how customers are spread across pricing tiers
SELECT plan_id, COUNT(*) AS subscriber_count
FROM subscriptions
GROUP BY plan_id
ORDER BY plan_id;

-- 4. Overall subscription status snapshot
SELECT status, COUNT(*) AS subscription_count
FROM subscriptions
GROUP BY status;

-- 5. Payment success rate
SELECT status, COUNT(*) AS payment_count
FROM payments
GROUP BY status;