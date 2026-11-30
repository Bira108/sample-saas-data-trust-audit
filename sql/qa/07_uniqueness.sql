-- Project:     sample-saas-data-trust-audit
-- Layer:       qa (Standard 1, Trust & Quality, Part A)
-- Query:       07_uniqueness.sql
-- Purpose:     Check that each raw table holds every record once: compare total
--              rows with distinct keys. Extra copies = duplicates (dbt test: unique).
-- Source:      raw (all 10 tables); keys chosen from audit_qa.inv_columns
-- Destination: audit_qa.chk_uniqueness

CREATE OR REPLACE TABLE audit_qa.chk_uniqueness AS

WITH counts AS (
  SELECT
    'raw_app_events'           AS table_name,
    'event_id'                 AS key_columns,
    COUNT(*)                   AS total_rows,             -- every row
    COUNT(DISTINCT event_id)   AS distinct_keys,          -- different keys (empty keys not counted)
    COUNTIF(event_id IS NULL)  AS null_keys               -- rows with no key at all
  FROM raw.raw_app_events

  UNION ALL                                               -- same pattern for each table below
  SELECT 'raw_app_users', 'user_id',
    COUNT(*), COUNT(DISTINCT user_id), COUNTIF(user_id IS NULL)
  FROM raw.raw_app_users

  UNION ALL
  SELECT 'raw_billing_customers', 'customer_id',
    COUNT(*), COUNT(DISTINCT customer_id), COUNTIF(customer_id IS NULL)
  FROM raw.raw_billing_customers

  UNION ALL
  SELECT 'raw_billing_invoices', 'invoice_id',
    COUNT(*), COUNT(DISTINCT invoice_id), COUNTIF(invoice_id IS NULL)
  FROM raw.raw_billing_invoices

  UNION ALL
  SELECT 'raw_billing_refunds', 'refund_id',
    COUNT(*), COUNT(DISTINCT refund_id), COUNTIF(refund_id IS NULL)
  FROM raw.raw_billing_refunds

  UNION ALL
  SELECT 'raw_billing_subscriptions', 'subscription_id',
    COUNT(*), COUNT(DISTINCT subscription_id), COUNTIF(subscription_id IS NULL)
  FROM raw.raw_billing_subscriptions

  UNION ALL
  SELECT 'raw_crm_companies', 'hs_object_id',
    COUNT(*), COUNT(DISTINCT hs_object_id), COUNTIF(hs_object_id IS NULL)
  FROM raw.raw_crm_companies

  UNION ALL
  SELECT 'raw_crm_deals', 'deal_id',
    COUNT(*), COUNT(DISTINCT deal_id), COUNTIF(deal_id IS NULL)
  FROM raw.raw_crm_deals

  UNION ALL                                               -- composite key: one row per plan per price period
  SELECT 'ref_plans', 'plan_id + valid_from',
    COUNT(*),
    COUNT(DISTINCT CONCAT(plan_id, '|', CAST(valid_from AS STRING))),
    COUNTIF(plan_id IS NULL OR valid_from IS NULL)
  FROM raw.ref_plans

  UNION ALL                                               -- composite key: date + currency glued into one text
  SELECT 'ref_fx_rates', 'rate_date + currency',
    COUNT(*),
    COUNT(DISTINCT CONCAT(CAST(rate_date AS STRING), '|', currency)),
    COUNTIF(rate_date IS NULL OR currency IS NULL)
  FROM raw.ref_fx_rates
)

SELECT
  'raw' AS dataset,
  table_name,
  key_columns,
  total_rows,
  distinct_keys,
  null_keys,
  total_rows - distinct_keys - null_keys AS duplicate_rows,   -- extra copies of a key
  IF(total_rows - distinct_keys - null_keys = 0, 'PASS', 'FAIL') AS result
FROM counts;

-- Check 1: are the duplicate events exact copies?
SELECT
  COUNT(*)                          AS total_rows,
  COUNT(DISTINCT event_id)          AS distinct_keys,
  COUNT(DISTINCT TO_JSON_STRING(e)) AS distinct_full_rows    -- the whole row turned into one text, so identical rows count once
FROM raw.raw_app_events AS e;

-- Check 2: the duplicated plans, every row of them
SELECT *
FROM raw.ref_plans
WHERE plan_id IN (                                           -- only plan_ids that appear more than once
  SELECT plan_id
  FROM raw.ref_plans
  GROUP BY plan_id
  HAVING COUNT(*) > 1
)
ORDER BY plan_id;
