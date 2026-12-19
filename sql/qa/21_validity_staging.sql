-- Project:     sample-saas-data-trust-audit
-- Layer:       qa (Standard 1, Trust & Quality, Part A)
-- Query:       21_validity_staging.sql
-- Purpose:     Validity: do the values follow the rules? Part 1 lists every value of
--              the 12 fixed-list columns (status, currency, stage ...); Part 2 shows the
--              smallest and largest value of the key numbers and dates.
--              Allowed lists come from the values found plus the source system
--              (billing values match Stripe's documented codes).
-- Source:      staging (8 tables)
-- Destination: none (read-only checks)
-- Result:      PASS. Part 1: 12 clean lists (no spelling variants, no odd values,
--              no nulls). Part 2: all amounts and counts positive, all dates between
--              Nov 2024 and the build date (19 Nov 2026); period_end up to Nov 2027
--              is valid (annual invoices cover the coming year).

-- Part 1: allowed lists. One row per value found in each fixed-list column.
SELECT 'stg_app_events' AS tbl, 'event_name' AS col,
  CAST(event_name AS STRING) AS value,              -- CAST so every column fits one "value" column
  COUNT(*) AS rows_                                 -- how many rows carry this value
FROM staging.stg_app_events
GROUP BY 3                                          -- 3 = the third column, the value
UNION ALL SELECT 'stg_app_events', 'client', CAST(client AS STRING), COUNT(*) FROM staging.stg_app_events GROUP BY 3
UNION ALL SELECT 'stg_app_users', 'role', CAST(role AS STRING), COUNT(*) FROM staging.stg_app_users GROUP BY 3
UNION ALL SELECT 'stg_crm_companies', 'lifecycle_stage', CAST(lifecycle_stage AS STRING), COUNT(*) FROM staging.stg_crm_companies GROUP BY 3
UNION ALL SELECT 'stg_crm_deals', 'stage', CAST(stage AS STRING), COUNT(*) FROM staging.stg_crm_deals GROUP BY 3
UNION ALL SELECT 'stg_customers', 'currency', CAST(currency AS STRING), COUNT(*) FROM staging.stg_customers GROUP BY 3
UNION ALL SELECT 'stg_invoices', 'currency', CAST(currency AS STRING), COUNT(*) FROM staging.stg_invoices GROUP BY 3
UNION ALL SELECT 'stg_invoices', 'status', CAST(status AS STRING), COUNT(*) FROM staging.stg_invoices GROUP BY 3
UNION ALL SELECT 'stg_invoices', 'billing_reason', CAST(billing_reason AS STRING), COUNT(*) FROM staging.stg_invoices GROUP BY 3
UNION ALL SELECT 'stg_refunds', 'currency', CAST(currency AS STRING), COUNT(*) FROM staging.stg_refunds GROUP BY 3
UNION ALL SELECT 'stg_refunds', 'reason', CAST(reason AS STRING), COUNT(*) FROM staging.stg_refunds GROUP BY 3
UNION ALL SELECT 'stg_subscriptions', 'status', CAST(status AS STRING), COUNT(*) FROM staging.stg_subscriptions GROUP BY 3
ORDER BY tbl, col, rows_ DESC;
-- Result: 41 values, all valid.
--   client: web, desktop, ios, android | event_name: 6 product events
--   role: member, admin, owner | lifecycle_stage: customer, opportunity, lead
--   deal stage: closed_won, closed_lost, proposal_sent, qualified, appointment_scheduled
--   currency (customers, invoices, refunds): EUR, USD, GBP
--   invoice status: paid 6,486, open 46 | billing_reason: subscription_cycle, _create, _update
--   refund reason: requested_by_customer, duplicate, fraudulent (Stripe codes)
--   subscription status: canceled, active, trialing
-- Each list adds up to its table's rows (e.g. invoice currency 3,952 + 1,608 + 972 = 6,532).

---

-- Part 2: sensible ranges. Smallest and largest value of key numbers and dates.
SELECT 'stg_invoices' AS tbl, 'amount' AS col,
  CAST(MIN(amount) AS STRING) AS min_value,         -- MIN/MAX work in the column's own type,
  CAST(MAX(amount) AS STRING) AS max_value          -- then CAST to text so all rows fit
FROM staging.stg_invoices
UNION ALL SELECT 'stg_invoices', 'seats', CAST(MIN(seats) AS STRING), CAST(MAX(seats) AS STRING) FROM staging.stg_invoices
UNION ALL SELECT 'stg_invoices', 'invoice_date', CAST(MIN(invoice_date) AS STRING), CAST(MAX(invoice_date) AS STRING) FROM staging.stg_invoices
UNION ALL SELECT 'stg_invoices', 'period_end', CAST(MIN(period_end) AS STRING), CAST(MAX(period_end) AS STRING) FROM staging.stg_invoices
UNION ALL SELECT 'stg_refunds', 'amount', CAST(MIN(amount) AS STRING), CAST(MAX(amount) AS STRING) FROM staging.stg_refunds
UNION ALL SELECT 'stg_crm_deals', 'amount_eur', CAST(MIN(amount_eur) AS STRING), CAST(MAX(amount_eur) AS STRING) FROM staging.stg_crm_deals
UNION ALL SELECT 'stg_crm_companies', 'employees', CAST(MIN(employees) AS STRING), CAST(MAX(employees) AS STRING) FROM staging.stg_crm_companies
UNION ALL SELECT 'stg_subscriptions', 'seats', CAST(MIN(seats) AS STRING), CAST(MAX(seats) AS STRING) FROM staging.stg_subscriptions
UNION ALL SELECT 'stg_subscriptions', 'created_at', CAST(MIN(created_at) AS STRING), CAST(MAX(created_at) AS STRING) FROM staging.stg_subscriptions
UNION ALL SELECT 'stg_customers', 'created_at', CAST(MIN(created_at) AS STRING), CAST(MAX(created_at) AS STRING) FROM staging.stg_customers
UNION ALL SELECT 'stg_app_events', 'event_date', CAST(MIN(event_date) AS STRING), CAST(MAX(event_date) AS STRING) FROM staging.stg_app_events;
-- Result:
--   invoice amount 9.23 to 28,420 | refund amount 6.18 to 22,050 | deal amount_eur 240 to 32,400
--   seats 2 to 59 (invoices), 2 to 60 (subscriptions) | employees 5 to 300
--   invoice_date 2024-12-06 to 2026-11-15 | event_date 2024-11-22 to 2026-11-14
--   customers and subscriptions created 2024-11-20 to 2026-11-11
--   period_end 2025-01-13 to 2027-11-13: future dates are valid (annual invoices
--   paid in advance cover the next 12 months).
-- No negative or zero amounts, no impossible counts, no dates after the build date.
-- Lead for Consistency (point 3): the largest refund (22,050) is close to the
-- largest invoice (28,420); check that no refund is larger than its own invoice.
