-- Project:     sample-saas-data-trust-audit
-- Layer:       qa (Standard 1, Trust & Quality, Part A)
-- Query:       08_uniqueness_staging.sql
-- Purpose:     Same duplicate check as 07, for the 8 staging tables. Adds its rows
--              to audit_qa.chk_uniqueness (re-runnable: old staging rows deleted first).
--              Note: re-running 07 replaces the table, so run 08 again after it.
-- Source:      staging (all 8 tables); keys chosen from audit_qa.inv_columns
-- Destination: audit_qa.chk_uniqueness

DELETE FROM audit_qa.chk_uniqueness                       -- remove old staging results, keep raw
WHERE dataset = 'staging';

INSERT INTO audit_qa.chk_uniqueness
  (dataset, table_name, key_columns, total_rows, distinct_keys, null_keys, duplicate_rows, result)

WITH counts AS (
  SELECT 'stg_app_events' AS table_name, 'event_id' AS key_columns,
    COUNT(*) AS total_rows, COUNT(DISTINCT event_id) AS distinct_keys, COUNTIF(event_id IS NULL) AS null_keys
  FROM staging.stg_app_events
  UNION ALL
  SELECT 'stg_app_users', 'user_id',
    COUNT(*), COUNT(DISTINCT user_id), COUNTIF(user_id IS NULL)
  FROM staging.stg_app_users
  UNION ALL
  SELECT 'stg_crm_companies', 'company_id',
    COUNT(*), COUNT(DISTINCT company_id), COUNTIF(company_id IS NULL)
  FROM staging.stg_crm_companies
  UNION ALL
  SELECT 'stg_crm_deals', 'deal_id',
    COUNT(*), COUNT(DISTINCT deal_id), COUNTIF(deal_id IS NULL)
  FROM staging.stg_crm_deals
  UNION ALL
  SELECT 'stg_customers', 'customer_id',
    COUNT(*), COUNT(DISTINCT customer_id), COUNTIF(customer_id IS NULL)
  FROM staging.stg_customers
  UNION ALL
  SELECT 'stg_invoices', 'invoice_id',
    COUNT(*), COUNT(DISTINCT invoice_id), COUNTIF(invoice_id IS NULL)
  FROM staging.stg_invoices
  UNION ALL
  SELECT 'stg_refunds', 'refund_id',
    COUNT(*), COUNT(DISTINCT refund_id), COUNTIF(refund_id IS NULL)
  FROM staging.stg_refunds
  UNION ALL
  SELECT 'stg_subscriptions', 'subscription_id',
    COUNT(*), COUNT(DISTINCT subscription_id), COUNTIF(subscription_id IS NULL)
  FROM staging.stg_subscriptions
)

SELECT
  'staging',
  table_name,
  key_columns,
  total_rows,
  distinct_keys,
  null_keys,
  total_rows - distinct_keys - null_keys,                 -- extra copies of a key
  IF(total_rows - distinct_keys - null_keys = 0, 'PASS', 'FAIL')
FROM counts;

---

SELECT * FROM audit_qa.chk_uniqueness WHERE dataset = 'staging' ORDER BY result, table_name;
