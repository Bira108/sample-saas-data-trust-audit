-- Project:     sample-saas-data-trust-audit
-- Layer:       qa (Phase 1, Map)
-- Query:       00_inventory.sql
-- Purpose:     List every table in the four client datasets with its size,
--              row count and dates, as the starting map for the audit.
--              Reads metadata only.
-- Source:      raw / staging / intermediate / marts .__TABLES__ (dataset metadata)
-- Destination: audit_qa.inv_tables

CREATE OR REPLACE TABLE audit_qa.inv_tables AS       -- save the result as evidence in audit_qa
SELECT
  dataset_id                             AS dataset,        -- the dataset name
  table_id                               AS table_name,     -- the table name
  row_count                              AS total_rows,     -- rows stored in the table
  ROUND(size_bytes / 1e6, 2)             AS size_mb,        -- size in megabytes
  TIMESTAMP_MILLIS(creation_time)        AS creation_time,  -- stored as milliseconds, converted to a timestamp
  TIMESTAMP_MILLIS(last_modified_time)   AS last_modified   -- when the table last changed
FROM raw.__TABLES__                                         -- dataset 1 of 4
UNION ALL                                                   -- stack the next dataset's rows underneath
SELECT dataset_id, table_id, row_count, ROUND(size_bytes / 1e6, 2),
       TIMESTAMP_MILLIS(creation_time), TIMESTAMP_MILLIS(last_modified_time)
FROM staging.__TABLES__                                     -- dataset 2 of 4
UNION ALL
SELECT dataset_id, table_id, row_count, ROUND(size_bytes / 1e6, 2),
       TIMESTAMP_MILLIS(creation_time), TIMESTAMP_MILLIS(last_modified_time)
FROM intermediate.__TABLES__                                -- dataset 3 of 4
UNION ALL
SELECT dataset_id, table_id, row_count, ROUND(size_bytes / 1e6, 2),
       TIMESTAMP_MILLIS(creation_time), TIMESTAMP_MILLIS(last_modified_time)
FROM marts.__TABLES__;                                      -- dataset 4 of 4
