-- Project:     sample-saas-data-trust-audit
-- Layer:       qa (Standard 1, Trust & Quality, Part A)
-- Query:       22_consistency_staging.sql
-- Purpose:     Consistency: do the tables agree with each other? Part 1 counts
--              orphan rows (a child row whose parent does not exist) on 9 links.
--              Part 2 checks refunds against their own invoices (amount, currency, date).
-- Source:      staging (8 tables), raw.ref_plans
-- Destination: none (read-only checks)
-- Result:      PASS. Part 1: 0 orphans on all 9 links; child_rows equal each table's
--              row count (no join fan-out). Part 2: 0 of 156 refunds larger than their
--              invoice, in another currency, or dated before the invoice.

-- Part 1: orphan rows. LEFT JOIN keeps every child row; a missing parent shows as NULL.
-- The parent side is reduced to DISTINCT keys so the join cannot multiply child rows
-- (needed for raw.ref_plans, whose key is plan_id + valid_from).
SELECT
  'invoices -> customers' AS link,
  COUNT(*) AS child_rows,                              -- must equal the child table's rows
  COUNTIF(p.customer_id IS NULL) AS orphans            -- child rows with no matching parent
FROM staging.stg_invoices c
LEFT JOIN (SELECT DISTINCT customer_id FROM staging.stg_customers) p
  ON c.customer_id = p.customer_id
UNION ALL
SELECT 'invoices -> subscriptions', COUNT(*), COUNTIF(p.subscription_id IS NULL)
FROM staging.stg_invoices c LEFT JOIN (SELECT DISTINCT subscription_id FROM staging.stg_subscriptions) p ON c.subscription_id = p.subscription_id
UNION ALL
SELECT 'invoices -> plans', COUNT(*), COUNTIF(p.plan_id IS NULL)
FROM staging.stg_invoices c LEFT JOIN (SELECT DISTINCT plan_id FROM raw.ref_plans) p ON c.plan_id = p.plan_id
UNION ALL
SELECT 'subscriptions -> customers', COUNT(*), COUNTIF(p.customer_id IS NULL)
FROM staging.stg_subscriptions c LEFT JOIN (SELECT DISTINCT customer_id FROM staging.stg_customers) p ON c.customer_id = p.customer_id
UNION ALL
SELECT 'subscriptions -> plans', COUNT(*), COUNTIF(p.plan_id IS NULL)
FROM staging.stg_subscriptions c LEFT JOIN (SELECT DISTINCT plan_id FROM raw.ref_plans) p ON c.plan_id = p.plan_id
UNION ALL
SELECT 'refunds -> invoices', COUNT(*), COUNTIF(p.invoice_id IS NULL)
FROM staging.stg_refunds c LEFT JOIN (SELECT DISTINCT invoice_id FROM staging.stg_invoices) p ON c.invoice_id = p.invoice_id
UNION ALL
SELECT 'app_users -> customers', COUNT(*), COUNTIF(p.customer_id IS NULL)
FROM staging.stg_app_users c LEFT JOIN (SELECT DISTINCT customer_id FROM staging.stg_customers) p ON c.customer_id = p.customer_id
UNION ALL
SELECT 'app_events -> app_users', COUNT(*), COUNTIF(p.user_id IS NULL)
FROM staging.stg_app_events c LEFT JOIN (SELECT DISTINCT user_id FROM staging.stg_app_users) p ON c.user_id = p.user_id
UNION ALL
SELECT 'deals -> companies', COUNT(*), COUNTIF(p.company_id IS NULL)
FROM staging.stg_crm_deals c LEFT JOIN (SELECT DISTINCT company_id FROM staging.stg_crm_companies) p ON c.company_id = p.company_id;
-- Result: 0 orphans on all 9 links.
--   child_rows: invoices 6,532 (x3), subscriptions 2,000 (x2), refunds 156,
--   app_users 13,032, app_events 370,206, deals 1,263.
-- Note: the 300 invoices removed raw -> staging (query 09) leave no refund orphaned.

---

-- Part 2: refunds against their own invoice
SELECT
  COUNT(*)                                       AS refunds,                     -- expect 156
  COUNTIF(r.amount > i.amount)                   AS refund_larger_than_invoice,  -- more money back than paid
  COUNTIF(r.currency != i.currency)              AS currency_mismatch,           -- refund in another currency
  COUNTIF(r.created_at < i.invoice_created_at)   AS refund_before_invoice        -- refund before the invoice existed
FROM staging.stg_refunds r
JOIN staging.stg_invoices i                      -- invoice_id is unique in staging (query 08): no fan-out
  ON r.invoice_id = i.invoice_id;
-- Result: 156 / 0 / 0 / 0.

