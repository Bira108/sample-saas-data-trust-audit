-- Project:     sample-saas-data-trust-audit
-- Layer:       qa (Standard 1, Trust & Quality, Part B)
-- Query:       09_chain_invoices.sql
-- Purpose:     Reconciliation Chain, raw -> staging for invoices: find the invoices
--              that exist in raw but not in staging, and look at them.
-- Source:      raw.raw_billing_invoices, staging.stg_invoices
-- Destination: none (results reviewed and recorded in NOTES)

-- Check 1: how many invoices are missing in staging?
SELECT COUNT(*) AS missing_invoices
FROM raw.raw_billing_invoices AS r
LEFT JOIN staging.stg_invoices AS s            -- LEFT keeps every raw invoice
  ON s.invoice_id = r.invoice_id
WHERE s.invoice_id IS NULL;                    -- no match in staging = missing

-- Check 2: show 20 of them, every column
SELECT r.*
FROM raw.raw_billing_invoices AS r
LEFT JOIN staging.stg_invoices AS s
  ON s.invoice_id = r.invoice_id
WHERE s.invoice_id IS NULL
ORDER BY r.invoice_id
LIMIT 20;

-- Check 3: every status, split into "missing in staging" and "in staging"
SELECT
  r.status,
  COUNTIF(s.invoice_id IS NULL)     AS missing_in_staging,   -- dropped on the way
  COUNTIF(s.invoice_id IS NOT NULL) AS in_staging            -- arrived in staging
FROM raw.raw_billing_invoices AS r
LEFT JOIN staging.stg_invoices AS s
  ON s.invoice_id = r.invoice_id
GROUP BY r.status
ORDER BY r.status;

-- Check 4: do the invoices that reached staging keep their amounts and dates?
SELECT
  r.currency,                                                   -- totals per group: one row per currency
  COUNT(*)                                       AS invoices,
  ROUND(SUM(r.amount_due) / 100, 2)              AS raw_amount,        -- raw is in cents
  ROUND(SUM(s.amount), 2)                        AS staging_amount,    -- staging is in units
  ROUND(SUM(s.amount) - SUM(r.amount_due) / 100, 2) AS amount_difference,
  COUNTIF(r.period_start IS NOT NULL)            AS raw_period_start_filled,
  COUNTIF(s.period_start IS NOT NULL)            AS stg_period_start_filled,
  COUNTIF(r.period_end   IS NOT NULL)            AS raw_period_end_filled,
  COUNTIF(s.period_end   IS NOT NULL)            AS stg_period_end_filled
FROM raw.raw_billing_invoices AS r
JOIN staging.stg_invoices AS s                                  -- only invoices that reached staging
  ON s.invoice_id = r.invoice_id
GROUP BY r.currency
ORDER BY r.currency;
