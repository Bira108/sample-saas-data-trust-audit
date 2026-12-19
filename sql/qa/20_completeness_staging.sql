-- Project:     sample-saas-data-trust-audit
-- Layer:       qa (Standard 1, Trust & Quality, Part A)
-- Query:       20_completeness_staging.sql
-- Purpose:     Completeness: count empty values in the required columns of the
--              8 staging tables (keys are already covered by 08). Required = a key
--              metric, a join or a date filter depends on it (decided 2026-12-19).
--              Empty = NULL or blank text.
--              Rule refined after diagnosis: current_period_start/end are required
--              for active subscriptions only (canceled and trialing have none by design).
-- Result:      First run: 33 PASS, 2 FAIL (1,144 empty current_period_start/end),
--              explained below as empty by design. Re-run after the refinement: 35 of 35 PASS.
-- Source:      staging (all 8 tables); columns chosen from audit_qa.inv_columns
-- Destination: audit_qa.chk_completeness

CREATE OR REPLACE TABLE audit_qa.chk_completeness AS     -- saves the result; re-running replaces it

WITH counts AS (                                         -- one block per required column, stacked with UNION ALL
  SELECT 'stg_app_events' AS table_name, 'user_id' AS column_name,
    COUNT(*) AS total_rows,                                -- all rows in the table
    COUNTIF(user_id IS NULL                                -- empty = no value at all ...
      OR TRIM(CAST(user_id AS STRING)) = '') AS empty_rows -- ... or blank text; CAST lets the same test work on dates and numbers
  FROM staging.stg_app_events
  UNION ALL
  SELECT 'stg_app_events', 'event_name', COUNT(*), COUNTIF(event_name IS NULL OR TRIM(CAST(event_name AS STRING)) = '')
  FROM staging.stg_app_events
  UNION ALL
  SELECT 'stg_app_events', 'event_ts', COUNT(*), COUNTIF(event_ts IS NULL OR TRIM(CAST(event_ts AS STRING)) = '')
  FROM staging.stg_app_events
  UNION ALL
  SELECT 'stg_app_events', 'event_date', COUNT(*), COUNTIF(event_date IS NULL OR TRIM(CAST(event_date AS STRING)) = '')
  FROM staging.stg_app_events
  UNION ALL
  SELECT 'stg_app_users', 'customer_id', COUNT(*), COUNTIF(customer_id IS NULL OR TRIM(CAST(customer_id AS STRING)) = '')
  FROM staging.stg_app_users
  UNION ALL
  SELECT 'stg_app_users', 'signup_ts', COUNT(*), COUNTIF(signup_ts IS NULL OR TRIM(CAST(signup_ts AS STRING)) = '')
  FROM staging.stg_app_users
  UNION ALL
  SELECT 'stg_crm_companies', 'domain', COUNT(*), COUNTIF(domain IS NULL OR TRIM(CAST(domain AS STRING)) = '')
  FROM staging.stg_crm_companies
  UNION ALL
  SELECT 'stg_crm_companies', 'created_at', COUNT(*), COUNTIF(created_at IS NULL OR TRIM(CAST(created_at AS STRING)) = '')
  FROM staging.stg_crm_companies
  UNION ALL
  SELECT 'stg_crm_deals', 'company_id', COUNT(*), COUNTIF(company_id IS NULL OR TRIM(CAST(company_id AS STRING)) = '')
  FROM staging.stg_crm_deals
  UNION ALL
  SELECT 'stg_crm_deals', 'stage', COUNT(*), COUNTIF(stage IS NULL OR TRIM(CAST(stage AS STRING)) = '')
  FROM staging.stg_crm_deals
  UNION ALL
  SELECT 'stg_crm_deals', 'amount_eur', COUNT(*), COUNTIF(amount_eur IS NULL OR TRIM(CAST(amount_eur AS STRING)) = '')
  FROM staging.stg_crm_deals
  UNION ALL
  SELECT 'stg_crm_deals', 'created_at', COUNT(*), COUNTIF(created_at IS NULL OR TRIM(CAST(created_at AS STRING)) = '')
  FROM staging.stg_crm_deals
  UNION ALL
  SELECT 'stg_customers', 'email', COUNT(*), COUNTIF(email IS NULL OR TRIM(CAST(email AS STRING)) = '')
  FROM staging.stg_customers
  UNION ALL
  SELECT 'stg_customers', 'currency', COUNT(*), COUNTIF(currency IS NULL OR TRIM(CAST(currency AS STRING)) = '')
  FROM staging.stg_customers
  UNION ALL
  SELECT 'stg_customers', 'created_at', COUNT(*), COUNTIF(created_at IS NULL OR TRIM(CAST(created_at AS STRING)) = '')
  FROM staging.stg_customers
  UNION ALL
  SELECT 'stg_customers', 'email_domain', COUNT(*), COUNTIF(email_domain IS NULL OR TRIM(CAST(email_domain AS STRING)) = '')
  FROM staging.stg_customers
  UNION ALL
  SELECT 'stg_invoices', 'customer_id', COUNT(*), COUNTIF(customer_id IS NULL OR TRIM(CAST(customer_id AS STRING)) = '')
  FROM staging.stg_invoices
  UNION ALL
  SELECT 'stg_invoices', 'subscription_id', COUNT(*), COUNTIF(subscription_id IS NULL OR TRIM(CAST(subscription_id AS STRING)) = '')
  FROM staging.stg_invoices
  UNION ALL
  SELECT 'stg_invoices', 'plan_id', COUNT(*), COUNTIF(plan_id IS NULL OR TRIM(CAST(plan_id AS STRING)) = '')
  FROM staging.stg_invoices
  UNION ALL
  SELECT 'stg_invoices', 'invoice_date', COUNT(*), COUNTIF(invoice_date IS NULL OR TRIM(CAST(invoice_date AS STRING)) = '')
  FROM staging.stg_invoices
  UNION ALL
  SELECT 'stg_invoices', 'period_start', COUNT(*), COUNTIF(period_start IS NULL OR TRIM(CAST(period_start AS STRING)) = '')
  FROM staging.stg_invoices
  UNION ALL
  SELECT 'stg_invoices', 'period_end', COUNT(*), COUNTIF(period_end IS NULL OR TRIM(CAST(period_end AS STRING)) = '')
  FROM staging.stg_invoices
  UNION ALL
  SELECT 'stg_invoices', 'amount', COUNT(*), COUNTIF(amount IS NULL OR TRIM(CAST(amount AS STRING)) = '')
  FROM staging.stg_invoices
  UNION ALL
  SELECT 'stg_invoices', 'currency', COUNT(*), COUNTIF(currency IS NULL OR TRIM(CAST(currency AS STRING)) = '')
  FROM staging.stg_invoices
  UNION ALL
  SELECT 'stg_invoices', 'status', COUNT(*), COUNTIF(status IS NULL OR TRIM(CAST(status AS STRING)) = '')
  FROM staging.stg_invoices
  UNION ALL
  SELECT 'stg_refunds', 'invoice_id', COUNT(*), COUNTIF(invoice_id IS NULL OR TRIM(CAST(invoice_id AS STRING)) = '')
  FROM staging.stg_refunds
  UNION ALL
  SELECT 'stg_refunds', 'amount', COUNT(*), COUNTIF(amount IS NULL OR TRIM(CAST(amount AS STRING)) = '')
  FROM staging.stg_refunds
  UNION ALL
  SELECT 'stg_refunds', 'currency', COUNT(*), COUNTIF(currency IS NULL OR TRIM(CAST(currency AS STRING)) = '')
  FROM staging.stg_refunds
  UNION ALL
  SELECT 'stg_refunds', 'created_at', COUNT(*), COUNTIF(created_at IS NULL OR TRIM(CAST(created_at AS STRING)) = '')
  FROM staging.stg_refunds
  UNION ALL
  SELECT 'stg_subscriptions', 'customer_id', COUNT(*), COUNTIF(customer_id IS NULL OR TRIM(CAST(customer_id AS STRING)) = '')
  FROM staging.stg_subscriptions
  UNION ALL
  SELECT 'stg_subscriptions', 'plan_id', COUNT(*), COUNTIF(plan_id IS NULL OR TRIM(CAST(plan_id AS STRING)) = '')
  FROM staging.stg_subscriptions
  UNION ALL
  SELECT 'stg_subscriptions', 'status', COUNT(*), COUNTIF(status IS NULL OR TRIM(CAST(status AS STRING)) = '')
  FROM staging.stg_subscriptions
  UNION ALL
  SELECT 'stg_subscriptions', 'created_at', COUNT(*), COUNTIF(created_at IS NULL OR TRIM(CAST(created_at AS STRING)) = '')
  FROM staging.stg_subscriptions
  UNION ALL
  -- Billing-period dates: required only while a subscription is active (see diagnosis below)
  SELECT 'stg_subscriptions', 'current_period_start (active only)', COUNTIF(status = 'active'),  -- total = active rows only
    COUNTIF(status = 'active' AND (current_period_start IS NULL OR TRIM(CAST(current_period_start AS STRING)) = ''))
  FROM staging.stg_subscriptions
  UNION ALL
  SELECT 'stg_subscriptions', 'current_period_end (active only)', COUNTIF(status = 'active'),
    COUNTIF(status = 'active' AND (current_period_end IS NULL OR TRIM(CAST(current_period_end AS STRING)) = ''))
  FROM staging.stg_subscriptions
)

SELECT
  'staging' AS dataset,
  table_name,
  column_name,
  total_rows,
  empty_rows,
  ROUND(100 * empty_rows / total_rows, 2) AS empty_pct,  -- share of empty rows, in %
  IF(empty_rows = 0, 'PASS', 'FAIL') AS result           -- any empty value in a required column fails
FROM counts;

---

SELECT * FROM audit_qa.chk_completeness ORDER BY result, table_name, column_name;

---

-- Diagnosis of the first-run FAIL (current_period_start/end, 1,144 empty rows)

-- Diagnosis 1: empties by status in staging
SELECT
  status,
  COUNT(*)                                   AS subscriptions,
  COUNTIF(current_period_start IS NULL)      AS empty_start,
  COUNTIF(current_period_end IS NULL)        AS empty_end
FROM staging.stg_subscriptions
GROUP BY status
ORDER BY subscriptions DESC;
-- Result: canceled 1,094 / 1,094 / 1,094; active 856 / 0 / 0; trialing 50 / 50 / 50.
-- Empties only where there is no current billing period (1,094 + 50 = 1,144).

-- Diagnosis 2: same split one layer down, in raw (was anything lost?)
SELECT
  status,
  COUNT(*) AS subscriptions,
  COUNTIF(current_period_start IS NULL
          OR TRIM(CAST(current_period_start AS STRING)) = '') AS empty_start_raw
FROM raw.raw_billing_subscriptions
GROUP BY status
ORDER BY subscriptions DESC;
-- Result: identical to staging (1,094 / 0 / 50). Nothing lost between layers:
-- empty by design, not a finding.
