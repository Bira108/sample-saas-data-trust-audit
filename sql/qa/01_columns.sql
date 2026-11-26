-- Project:     sample-saas-data-trust-audit
-- Layer:       qa (Phase 1, Map)
-- Query:       01_columns.sql
-- Purpose:     List every column in the four client datasets with its position,
--              data type and whether it may be empty. Base for the type checks
--              (Standard 1) and the naming checks (Standard 4). Reads metadata only.
-- Source:      raw / staging / intermediate / marts .INFORMATION_SCHEMA.COLUMNS
-- Destination: audit_qa.inv_columns

CREATE OR REPLACE TABLE audit_qa.inv_columns AS      -- saves the result so later checks can use it

SELECT
  table_schema      AS dataset,                      -- the dataset the table sits in
  table_name,                                        -- the table the column belongs to
  ordinal_position,                                  -- the column's position in the table (1 = first)
  column_name,
  data_type,                                         -- STRING, INT64, DATE ...
  is_nullable                                        -- YES = the column is allowed to be empty
FROM raw.INFORMATION_SCHEMA.COLUMNS                  -- dataset-level view: works with read-only access

UNION ALL                                            -- stacks the next dataset's rows below; ALL keeps every row
SELECT table_schema, table_name, ordinal_position, column_name, data_type, is_nullable
FROM staging.INFORMATION_SCHEMA.COLUMNS

UNION ALL
SELECT table_schema, table_name, ordinal_position, column_name, data_type, is_nullable
FROM intermediate.INFORMATION_SCHEMA.COLUMNS

UNION ALL
SELECT table_schema, table_name, ordinal_position, column_name, data_type, is_nullable
FROM marts.INFORMATION_SCHEMA.COLUMNS;

-- Check 1: how many columns allow empty values (evidence for the nullability observation)

SELECT
  is_nullable,
  COUNT(*) AS total_columns
FROM audit_qa.inv_columns
GROUP BY is_nullable;

-- Check 2: every table in inv_tables has columns in inv_columns (no table shows 0)

SELECT
  t.dataset,
  t.table_name,
  COUNT(c.column_name) AS total_columns     -- counts matched columns; a table with no match shows 0
FROM audit_qa.inv_tables AS t               -- start from the 27 tables we know exist
LEFT JOIN audit_qa.inv_columns AS c         -- LEFT keeps every table, even one with no columns found
  ON  c.dataset    = t.dataset
  AND c.table_name = t.table_name
GROUP BY t.dataset, t.table_name
ORDER BY t.dataset, t.table_name;
