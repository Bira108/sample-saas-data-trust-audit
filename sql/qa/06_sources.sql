-- Project:     sample-saas-data-trust-audit
-- Layer:       qa (Phase 1, Map)
-- Query:       06_sources.sql
-- Purpose:     Record each raw table's source system and the row count the source
--              sent, then compare with the rows loaded in raw (first link of the
--              Reconciliation Chain: source -> raw).
-- Source:      docs/CLIENT_BRIEF.md (source systems), CSV file row counts, audit_qa.inv_tables
-- Destination: audit_qa.inv_sources

-- Part 1: what the sources say they sent
CREATE OR REPLACE TABLE audit_qa.inv_sources AS
SELECT *
FROM UNNEST([                                                -- typed-in list, one row per source file
  STRUCT('Billing system' AS source_system, 'raw_billing_customers' AS table_name, 2000 AS source_rows),
  ('Billing system', 'raw_billing_subscriptions',   2000),
  ('Billing system', 'raw_billing_invoices',        6832),
  ('Billing system', 'raw_billing_refunds',          156),
  ('CRM',            'raw_crm_companies',           2303),
  ('CRM',            'raw_crm_deals',               1263),
  ('Product app',    'raw_app_users',              13032),
  ('Product app',    'raw_app_events',            370206),
  ('Reference file', 'ref_plans',                      8),
  ('Reference file', 'ref_fx_rates',                1590)
]);

-- Part 2: compare with what was loaded
SELECT
  s.source_system,
  s.table_name,
  s.source_rows,                                             -- what the source sent
  t.total_rows                AS loaded_rows,                -- what arrived in raw
  t.total_rows - s.source_rows AS difference                 -- 0 = same count
FROM audit_qa.inv_sources AS s
LEFT JOIN audit_qa.inv_tables AS t                           -- LEFT keeps a source even if its table is missing
  ON  t.dataset    = 'raw'
  AND t.table_name = s.table_name
ORDER BY s.source_system, s.table_name;
