-- Project:     sample-saas-data-trust-audit
-- Layer:       qa (Standard 1, Trust & Quality, Part A)
-- Query:       11_uniqueness_intermediate.sql
-- Purpose:     Same duplicate check as 07/08, for the 4 intermediate tables. Adds its
--              rows to audit_qa.chk_uniqueness (re-runnable: old rows deleted first).
-- Source:      intermediate (all 4 tables); keys chosen from audit_qa.inv_columns
-- Destination: audit_qa.chk_uniqueness

DELETE FROM audit_qa.chk_uniqueness                       -- remove old intermediate results
WHERE dataset = 'intermediate';

INSERT INTO audit_qa.chk_uniqueness
  (dataset, table_name, key_columns, total_rows, distinct_keys, null_keys, duplicate_rows, result)

WITH counts AS (
  SELECT 'int_customer_crm' AS table_name, 'customer_id' AS key_columns,
    COUNT(*) AS total_rows, COUNT(DISTINCT customer_id) AS distinct_keys, COUNTIF(customer_id IS NULL) AS null_keys
  FROM intermediate.int_customer_crm
  UNION ALL
  SELECT 'int_daily_active_users', 'event_date',
    COUNT(*), COUNT(DISTINCT event_date), COUNTIF(event_date IS NULL)
  FROM intermediate.int_daily_active_users
  UNION ALL
  SELECT 'int_invoices_eur', 'invoice_id',
    COUNT(*), COUNT(DISTINCT invoice_id), COUNTIF(invoice_id IS NULL)
  FROM intermediate.int_invoices_eur
  UNION ALL                                               -- composite key: month + subscription + plan
  SELECT 'int_mrr_monthly', 'month_start + subscription_id + plan_id',
    COUNT(*),
    COUNT(DISTINCT CONCAT(CAST(month_start AS STRING), '|', subscription_id, '|', plan_id)),
    COUNTIF(month_start IS NULL OR subscription_id IS NULL OR plan_id IS NULL)
  FROM intermediate.int_mrr_monthly
)

SELECT
  'intermediate',
  table_name,
  key_columns,
  total_rows,
  distinct_keys,
  null_keys,
  total_rows - distinct_keys - null_keys,                 -- extra copies of a key
  IF(total_rows - distinct_keys - null_keys = 0, 'PASS', 'FAIL')
FROM counts;

-- Check 1: three duplicated customers in int_customer_crm, every row
WITH dup_ids AS (
  SELECT customer_id
  FROM intermediate.int_customer_crm
  GROUP BY customer_id
  HAVING COUNT(*) > 1                    -- customers that appear more than once
  LIMIT 3                                -- three examples are enough to see the pattern
)
SELECT c.*
FROM intermediate.int_customer_crm AS c
JOIN dup_ids USING (customer_id)
ORDER BY c.customer_id;

-- Check 2: CRM domains shared by more than one company (cause of the fan-out)
SELECT
  COUNT(*)       AS shared_domains,          -- domains that appear more than once
  SUM(companies) AS companies_involved       -- CRM companies behind those domains
FROM (
  SELECT domain, COUNT(*) AS companies
  FROM staging.stg_crm_companies
  WHERE domain IS NOT NULL
  GROUP BY domain
  HAVING COUNT(*) > 1
);

-- Check 3: billing customers whose domain is shared in the CRM (should be 77)
SELECT COUNT(*) AS customers_on_shared_domain
FROM staging.stg_customers
WHERE email_domain IN (
  SELECT domain
  FROM staging.stg_crm_companies
  WHERE domain IS NOT NULL
  GROUP BY domain
  HAVING COUNT(*) > 1
);

-- Check 4: three duplicated month + subscription pairs in int_mrr_monthly, every row
WITH dup_keys AS (
  SELECT month_start, subscription_id
  FROM intermediate.int_mrr_monthly
  GROUP BY month_start, subscription_id
  HAVING COUNT(*) > 1                    -- same subscription, same month, more than one row
  LIMIT 3
)
SELECT m.*
FROM intermediate.int_mrr_monthly AS m
JOIN dup_keys USING (month_start, subscription_id)
ORDER BY m.subscription_id, m.month_start;

-- Check 5: with plan in the key, are there still duplicates? (0 = all 86 are plan changes)
SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT CONCAT(CAST(month_start AS STRING), '|', subscription_id, '|', plan_id)) AS distinct_keys
FROM intermediate.int_mrr_monthly;
