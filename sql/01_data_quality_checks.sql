-- Business Question: Is the dataset internally consistent and free of structural errors?
-- Every check below is expected to return 0 unless a comment says otherwise.

-- 1. Broken date logic: a cancellation before the subscription started
SELECT COUNT(*) AS cancel_before_start
FROM subscriptions
WHERE cancel_date < start_date;
-- Expected: 0

-- 2. Orphaned payments
SELECT COUNT(*) AS orphaned_payments
FROM payments p
LEFT JOIN subscriptions s ON p.subscription_id = s.subscription_id
WHERE s.subscription_id IS NULL;
-- Expected: 0

-- 3. Payments dated outside the life of their subscription
SELECT
    COUNT(*) FILTER (WHERE p.payment_date < s.start_date)  AS paid_before_start,
    COUNT(*) FILTER (WHERE p.payment_date > s.cancel_date) AS paid_after_cancel
FROM payments p
JOIN subscriptions s ON s.subscription_id = p.subscription_id;
-- Expected: 0 and 0

-- 4. Status must agree with cancel_date
SELECT
    COUNT(*) FILTER (WHERE status = 'canceled' AND cancel_date IS NULL)      AS canceled_without_date,
    COUNT(*) FILTER (WHERE status <> 'canceled' AND cancel_date IS NOT NULL) AS active_with_cancel_date
FROM subscriptions;
-- Expected: 0 and 0

-- 5. Customers with more than one subscription
SELECT COUNT(*) AS customers_with_multiple_subscriptions
FROM (
    SELECT customer_id
    FROM subscriptions
    GROUP BY customer_id
    HAVING COUNT(*) > 1
) t;
-- Expected: 0

-- 6. Subscriptions that never had a payment
SELECT COUNT(*) AS subscriptions_without_payments
FROM subscriptions s
LEFT JOIN payments p ON p.subscription_id = s.subscription_id
WHERE p.payment_id IS NULL;
-- Expected: 0

-- 7. Missing values in the columns used for segmentation
SELECT
    COUNT(*) FILTER (WHERE region IS NULL)              AS missing_region,
    COUNT(*) FILTER (WHERE acquisition_channel IS NULL) AS missing_channel
FROM customers;
-- Expected: 0 and 0

-- 8. Gap between signup date and subscription start date (in days)
SELECT
    MIN(s.start_date - c.signup_date) AS min_gap_days,
    MAX(s.start_date - c.signup_date) AS max_gap_days
FROM subscriptions s
JOIN customers c ON c.customer_id = s.customer_id;
-- Expected: 0 to 3 days

-- 9. Plan distribution
SELECT plan_id, COUNT(*) AS subscriber_count
FROM subscriptions
GROUP BY plan_id
ORDER BY plan_id;

-- 10. Subscription status snapshot
SELECT status, COUNT(*) AS subscription_count
FROM subscriptions
GROUP BY status;

-- 11. Payment status split
SELECT status, COUNT(*) AS payment_count
FROM payments
GROUP BY status;