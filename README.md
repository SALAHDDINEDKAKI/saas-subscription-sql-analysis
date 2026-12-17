# SaaS Subscription Analytics (SQL)

A SQL-based analysis of a subscription (SaaS) business, from raw transactional
data to business-ready findings on growth, retention, customer value, and
revenue efficiency. Built with PostgreSQL.

## Overview

This project simulates the kind of analysis a data analyst would run for a
subscription software company: is the business growing, which customers are
worth the most, where is retention weakest, and where is revenue being lost.
The dataset covers 800 customers across three pricing tiers from January 2022
through December 2024.

**Tools:** PostgreSQL, pgAdmin, SQL (CTEs, window functions, date logic)

## Repository Structure

```
saas-subscription-sql-analysis/
├── data/
│   ├── customers.csv
│   ├── plans.csv
│   ├── subscriptions.csv
│   └── payments.csv
├── sql/
│   ├── 00_schema.sql
│   ├── 01_data_quality_checks.sql
│   ├── 02_mrr_trend.sql
│   ├── 03_churn_rate.sql
│   ├── 04_cohort_retention.sql
│   ├── 05_ltv_by_plan.sql
│   ├── 06_revenue_by_channel.sql
│   ├── 07_payment_failure_analysis.sql
│   └── 08_arpu_by_region.sql
├── docs/
|   └── BUSINESS_QUESTIONS.md
|
└── README.md
```

## Dataset

| Table | Rows | Description |
|---|---|---|
| `customers` | 800 | Signup date, region, acquisition channel |
| `plans` | 3 | Basic ($15/mo), Pro ($49/mo), Enterprise ($199/mo) |
| `subscriptions` | 800 | Plan, start date, cancellation date, status |
| `payments` | ~12,900 | Monthly billing charges, success/failure status |

## Business Questions & Key Findings

Full context for each question is in [`BUSINESS_QUESTIONS.md`](./BUSINESS_QUESTIONS.md).
Summary of findings below.

### 1. Data Quality (`01_data_quality_checks.sql`)

No broken date logic and no orphaned payment records, dataset validated
before analysis.

### 2. MRR Trend (`02_mrr_trend.sql`)

Monthly Recurring Revenue grew from **$925/mo** in the first month of data to
**$26,365/mo** by December 2024, roughly a **28x increase**, reflecting new
customer acquisition consistently outpacing cancellations over the period.

### 3. Churn Rate (`03_churn_rate.sql`)

Average monthly churn rate across the period was **~1.7%**.

### 4. Cohort Retention (`04_cohort_retention.sql`)

Averaged across all cohorts: **96%** of customers are still active at 3
months, **90%** at 6 months, and **83%** at 12 months. Retention decay is
gradual rather than a sharp early drop-off, suggesting most churn happens
steadily over a subscriber's lifetime rather than concentrated in the first
weeks.

### 5. LTV by Plan (`05_ltv_by_plan.sql`)

| Plan | Avg LTV | Overall Churn Rate |
|---|---|---|
| Enterprise | $3,186.69 | 16.2% |
| Pro | $797.12 | 30.7% |
| Basic | $229.42 | 38.8% |

Enterprise customers are worth roughly **14x more** than Basic customers over
their lifetime, driven by both a higher price point and meaningfully lower
churn. This compounding effect (higher price *and* better retention) makes
Enterprise disproportionately valuable, not just proportionally so.

### 6. Revenue by Acquisition Channel (`06_revenue_by_channel.sql`)

| Channel | Customers | Avg Revenue/Customer |
|---|---|---|
| Partner | 91 | $879.22 |
| Organic | 311 | $738.49 |
| Paid Ads | 239 | $636.04 |
| Referral | 159 | $533.81 |

Partner-acquired customers generate the highest average revenue despite being
the smallest channel by volume, suggesting partner-sourced customers are
higher-quality even though the channel isn't the biggest source of growth.

### 7. Payment Failure Analysis (`07_payment_failure_analysis.sql`)

Overall payment failure rate: **~3%**. Subscriptions with at least one failed
payment showed a *lower* observed cancellation rate (24.4%) than those with
none (39.6%), but this is a statistical artifact, not a protective effect.
Subscriptions that cancel quickly generate very few billing attempts, so they
have little exposure to a random failure event; subscriptions that survive
longer accumulate more billing cycles and more chances to see one. Read at
face value, the numbers would misleadingly suggest failures reduce churn, a
reminder that raw correlations need to account for exposure/tenure before
drawing conclusions.

### 8. ARPU by Region (`08_arpu_by_region.sql`)

| Region | Customers | ARPU |
|---|---|---|
| Other | 47 | $1,044.66 |
| Asia | 161 | $734.37 |
| Europe | 221 | $725.67 |
| South America | 82 | $711.60 |
| North America | 289 | $555.40 |

The four largest regions cluster within a fairly tight band. "Other" stands
out as notably higher, but it's also by far the smallest region (47 of 800
customers), most likely sampling noise rather than a genuine regional
pattern, and not something to act on without a larger sample.

## How to Reproduce

1. Install PostgreSQL and pgAdmin.
2. Create a database named `saas_subscription_db`.
3. Run `sql/00_schema.sql` in pgAdmin's Query Tool to create the tables.
4. Load the CSVs from `data/` using `psql`:
   ```
   \copy plans FROM 'plans.csv' WITH (FORMAT csv, HEADER true)
   \copy customers FROM 'customers.csv' WITH (FORMAT csv, HEADER true)
   \copy subscriptions FROM 'subscriptions.csv' WITH (FORMAT csv, HEADER true)
   \copy payments FROM 'payments.csv' WITH (FORMAT csv, HEADER true)
   ```
5. Run any file in `sql/` in order to reproduce each finding.

## Notes on the Data

This is a synthetically generated dataset built to mimic realistic SaaS
subscription patterns (plan-tiered churn, gradual cohort decay, a small rate
of random payment failures). It was built for the purpose of this portfolio
project rather than sourced from a real company.

## Author

Salahddine Dkaki
- LinkedIn: https://www.linkedin.com/in/salahddinedkaki/
- GitHub: https://github.com/SALAHDDINEDKAKI