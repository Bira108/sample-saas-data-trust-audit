-- Project:     sample-saas-data-trust-audit
-- Layer:       qa (Standard 1, Trust & Quality, Part B)
-- Query:       14_chain_product.sql
-- Purpose:     Reconciliation Chain, link 3 for the Product mart: how many of the
--              monthly event counts are duplicate copies?
-- Source:      staging.stg_app_events (same source as mart_product_usage_monthly)
-- Destination: none (results reviewed and recorded in NOTES)

SELECT
  DATE_TRUNC(event_date, MONTH)             AS month_start,
  COUNT(*)                                  AS events_total,      -- what the mart shows
  COUNT(DISTINCT event_id)                  AS events_unique,     -- each event once
  COUNT(*) - COUNT(DISTINCT event_id)       AS duplicate_events,
  ROUND(100 * (COUNT(*) - COUNT(DISTINCT event_id)) / COUNT(*), 1) AS duplicate_pct
FROM staging.stg_app_events
GROUP BY month_start
ORDER BY month_start;
