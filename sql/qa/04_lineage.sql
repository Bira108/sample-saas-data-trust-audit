-- Project:     sample-saas-data-trust-audit
-- Layer:       qa (Phase 1, Map)
-- Query:       04_lineage.sql
-- Purpose:     Build the lineage (which table feeds which) from BigQuery's own
--              query history: for each table-building query, the tables it read.
-- Source:      region-eu INFORMATION_SCHEMA.JOBS_BY_USER (query history)
-- Destination: audit_qa.inv_lineage

CREATE OR REPLACE TABLE audit_qa.inv_lineage AS
SELECT DISTINCT                                            -- run_all may have run more than once
  ref.dataset_id                AS from_dataset,           -- the table that was read
  ref.table_id                  AS from_table,
  destination_table.dataset_id  AS to_dataset,             -- the table that was built
  destination_table.table_id    AS to_table
FROM `region-eu`.INFORMATION_SCHEMA.JOBS_BY_USER,          -- my own query history in the EU region
  UNNEST(referenced_tables) AS ref                         -- one row per table each query read
WHERE statement_type = 'CREATE_TABLE_AS_SELECT'            -- only queries that built a table
  AND destination_table.dataset_id IN ('staging', 'intermediate', 'marts');

-- test run:

SELECT * FROM audit_qa.inv_lineage ORDER BY to_dataset, to_table;

