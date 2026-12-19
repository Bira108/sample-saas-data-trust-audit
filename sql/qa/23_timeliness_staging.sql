-- Project:     sample-saas-data-trust-audit
-- Layer:       qa (Standard 1, Trust & Quality, Part A)
-- Query:       23_timeliness_staging.sql
-- Purpose:     Timeliness: how recent is the data in each staging table, compared with
--              the day it was loaded and with today (2026-12-19)? Marts were checked in
--              query 18; this checks one layer down.
-- Source:      staging (8 tables), staging.INFORMATION_SCHEMA.TABLES, raw.raw_billing_refunds
-- Destination: none (read-only checks)
-- Result:      Newest records 11-15 Nov 2026 in 7 tables, all built 2026-11-19 22:42 UTC:
--              4-8 days old at load, 34-38 days behind today. In this practice setup the
--              warehouse was loaded once, so the staleness comes from the setup (at a real
--              client it would be a finding). Candidate finding: stg_refunds holds 2 refunds
--              dated after the load (23 Nov and 1 Dec, EUR 291.51); raw has the same dates.

-- Part 1: newest date in each staging table
SELECT 'stg_app_events' AS tbl,
  CAST(MAX(event_date) AS DATE) AS latest_date     -- CAST turns timestamps into dates, so all tables compare the same way
FROM staging.stg_app_events
UNION ALL SELECT 'stg_app_users', CAST(MAX(signup_ts) AS DATE) FROM staging.stg_app_users
UNION ALL SELECT 'stg_crm_companies', CAST(MAX(created_at) AS DATE) FROM staging.stg_crm_companies
UNION ALL SELECT 'stg_crm_deals', CAST(MAX(created_at) AS DATE) FROM staging.stg_crm_deals
UNION ALL SELECT 'stg_customers', CAST(MAX(created_at) AS DATE) FROM staging.stg_customers
UNION ALL SELECT 'stg_invoices', CAST(MAX(invoice_date) AS DATE) FROM staging.stg_invoices
UNION ALL SELECT 'stg_refunds', CAST(MAX(created_at) AS DATE) FROM staging.stg_refunds
UNION ALL SELECT 'stg_subscriptions', CAST(MAX(created_at) AS DATE) FROM staging.stg_subscriptions
ORDER BY latest_date;
-- Result: customers 2026-11-11, subscriptions 2026-11-11, app_events 2026-11-14,
--   app_users, crm_companies, crm_deals, invoices 2026-11-15, refunds 2026-12-01.

---

-- Part 2: when was each staging table built (loaded)?
SELECT
  table_name,
  creation_time                                    -- when the table was last created or replaced
FROM staging.INFORMATION_SCHEMA.TABLES
ORDER BY creation_time;
-- Result: all 8 built 2026-11-19 between 22:42:07 and 22:42:15 UTC, in the same run
--   as the marts (query 18, part 4).

---

-- Part 3: refunds dated after the load (impossible if the dates are right)
SELECT refund_id, invoice_id, amount, created_at, reason
FROM staging.stg_refunds
WHERE created_at > '2026-11-19'                    -- the load date from part 2
ORDER BY created_at;
-- Result: re_000152 (in_0006582, 122.70, 2026-11-23 05:07:38 UTC) and
--   re_000067 (in_0002910, 168.81, 2026-12-01 11:58:11 UTC), both requested_by_customer.

---

-- Part 4: did the dates already arrive like this?
SELECT refund_id, created_at
FROM raw.raw_billing_refunds
WHERE refund_id IN ('re_000152', 're_000067');
-- Result: same dates in raw. The source sent them; staging did not change them.
-- Note: query 21 (validity ranges) did not include stg_refunds.created_at; this
--   check closes that gap.

