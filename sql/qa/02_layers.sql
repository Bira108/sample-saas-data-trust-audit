-- Project:     sample-saas-data-trust-audit
-- Layer:       qa (Phase 1, Map)
-- Query:       02_layers.sql
-- Purpose:     Assign each table a layer from its name prefix and compare it
--              with the dataset it sits in. Mismatches and unknowns are
--              candidates for findings.
-- Source:      audit_qa.inv_tables
-- Destination: audit_qa.inv_layers

CREATE OR REPLACE TABLE audit_qa.inv_layers AS

SELECT
  dataset,
  table_name,
  CASE                                                   -- layer suggested by the name prefix
    WHEN STARTS_WITH(table_name, 'raw_')  THEN 'raw'
    WHEN STARTS_WITH(table_name, 'stg_')  THEN 'staging'
    WHEN STARTS_WITH(table_name, 'int_')  THEN 'intermediate'
    WHEN STARTS_WITH(table_name, 'mart_') THEN 'marts'
    WHEN STARTS_WITH(table_name, 'ref_')  THEN 'reference'            -- lookup tables (plans, rates
    ELSE 'unknown'                                       -- no recognised prefix
  END AS layer_by_name,
  CASE                                                   -- does the name agree with the dataset?
    WHEN STARTS_WITH(table_name, 'raw_')  AND dataset = 'raw'          THEN 'OK'
    WHEN STARTS_WITH(table_name, 'stg_')  AND dataset = 'staging'      THEN 'OK'
    WHEN STARTS_WITH(table_name, 'int_')  AND dataset = 'intermediate' THEN 'OK'
    WHEN STARTS_WITH(table_name, 'mart_') AND dataset = 'marts'        THEN 'OK'
    WHEN STARTS_WITH(table_name, 'ref_')  AND dataset = 'raw'          THEN 'OK'
    ELSE 'CHECK'
  END AS layer_check
FROM audit_qa.inv_tables;
