# Business Questions — SaaS Subscription Analytics

## Project Context

This project analyzes transactional data from a simulated SaaS (Software-as-a-Service)
subscription business. The dataset covers 800 customers across three pricing tiers
(Basic, Pro, Enterprise) from January 2022 through December 2024, including their
subscription lifecycle and monthly payment history.

The goal is to answer the questions a subscription business's leadership team would
actually ask: is the business growing, how much revenue is it retaining, which
customers are most valuable, and where is revenue being lost.

## Data Overview

| Table | Description |
|---|---|
| `customers` | One row per customer: signup date, region, acquisition channel |
| `plans` | The three pricing tiers and their monthly price |
| `subscriptions` | One row per subscription: plan, start date, cancellation date (if any), status |
| `payments` | One row per monthly billing charge: date, amount, success/failure status |

## Questions

### 1. Data Quality Checks
**Question:** Is the dataset internally consistent and free of structural errors?
**Why it matters:** No analysis is trustworthy until the underlying data has been
validated — this is the first thing any analyst does before drawing conclusions.
**Checks:** no cancellation dates preceding start dates; no payments referencing
non-existent subscriptions.
**File:** `sql/01_data_quality_checks.sql`

### 2. Monthly Recurring Revenue (MRR) Trend
**Question:** How has predictable monthly revenue changed over time?
**Why it matters:** MRR is the core health metric of any subscription business —
the standard measure of growth used in board reports and investor updates.
**Metric:** Sum of the monthly plan price for every subscription active during
a given calendar month.
**File:** `sql/02_mrr_trend.sql`

### 3. Monthly Churn Rate
**Question:** What percentage of active customers cancel each month?
**Why it matters:** Growth is only sustainable if churn is controlled — this
metric is typically reported alongside MRR and is a frequent interview topic
for analytics roles.
**Metric:** Customers who canceled in a given month, divided by customers
active at the start of that month.
**File:** `sql/03_churn_rate.sql`

### 4. Cohort Retention
**Question:** Of customers who signed up in a given month, what percentage
are still active 1, 3, 6, and 12 months later?
**Why it matters:** Aggregate churn rate hides whether retention is improving
or worsening over time. Cohort analysis reveals whether newer customers are
"stickier" than older ones — a key input to forecasting and product decisions.
**File:** `sql/04_cohort_retention.sql`

### 5. Customer Lifetime Value (LTV) by Plan
**Question:** What is the average total revenue generated per customer, by
pricing tier?
**Why it matters:** LTV determines how much a business can afford to spend
acquiring a customer on each plan, and which tier is most valuable to grow.
**File:** `sql/05_ltv_by_plan.sql`

### 6. Revenue by Acquisition Channel
**Question:** Which acquisition channel (Organic, Paid Ads, Referral, Partner)
generates the most revenue per customer?
**Why it matters:** Directly informs where marketing budget should be
allocated for the best return.
**File:** `sql/06_revenue_by_channel.sql`

### 7. Payment Failure Analysis
**Question:** How often do payments fail, and are customers with a failed
payment more likely to cancel afterward?
**Why it matters:** Failed payments ("involuntary churn") are often a
recoverable revenue leak — distinct from customers who choose to leave, and
addressable through billing-retry improvements.
**File:** `sql/07_payment_failure_analysis.sql`

### 8. Average Revenue Per User (ARPU) by Region
**Question:** How does average revenue per customer vary by geographic region?
**Why it matters:** Highlights whether certain markets are under- or
over-monetized, informing regional pricing or expansion strategy.
**File:** `sql/08_arpu_by_region.sql`

## Analytical Arc

Together, these questions move through a complete narrative:

**Growth** (MRR) → **Retention** (churn, cohorts) → **Value** (LTV) →
**Efficiency** (acquisition channel) → **Risk** (payment failures) →
**Segmentation** (region)

This structure is intentional — it mirrors how a real analytics function
would be asked to report on a subscription business, rather than presenting
a disconnected list of queries.