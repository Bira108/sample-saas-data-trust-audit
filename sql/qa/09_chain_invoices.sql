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
