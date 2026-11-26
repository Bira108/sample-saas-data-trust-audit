-- Project:     sample-saas-data-trust-audit
-- Layer:       qa (Phase 1, Map)
-- Query:       03_dashboards.sql
-- Purpose:     Record which table each dashboard reads (from the client brief),
--              then compare with the marts that exist: a dashboard reading a
--              missing table, or a mart no dashboard reads, are candidates for findings.
-- Source:      docs/CLIENT_BRIEF.md (dashboards), audit_qa.inv_layers
-- Destination: audit_qa.inv_dashboards

-- Part 1: the dashboard list, typed in from the client brief
CREATE OR REPLACE TABLE audit_qa.inv_dashboards AS
SELECT *
FROM UNNEST([                                            -- UNNEST turns a typed-in list into table rows
  STRUCT('Finance dashboard' AS dashboard, 'marts' AS dataset,
         'mart_finance_mrr_monthly' AS table_name, 'client brief, not verified' AS source),
  ('Board pack',        'marts', 'mart_board_kpis_monthly',    'client brief, not verified'),
  ('Product dashboard', 'marts', 'mart_product_usage_monthly', 'client brief, not verified')
]);

-- Part 2: check, in both directions
WITH marts AS (                                          -- only the tables in the marts dataset
  SELECT dataset, table_name
  FROM audit_qa.inv_layers
  WHERE dataset = 'marts'
)
SELECT
  COALESCE(m.table_name, d.table_name) AS table_name,   -- the name from whichever side has it
  d.dashboard,
  CASE
    WHEN m.table_name IS NULL THEN 'table missing'       -- a dashboard reads a table that doesn't exist
    WHEN d.dashboard  IS NULL THEN 'no dashboard'        -- a mart that no dashboard reads
    ELSE 'OK'
  END AS status
FROM marts AS m
FULL OUTER JOIN audit_qa.inv_dashboards AS d             -- FULL keeps unmatched rows from both sides
  ON  d.dataset    = m.dataset
  AND d.table_name = m.table_name
ORDER BY status, table_name;
