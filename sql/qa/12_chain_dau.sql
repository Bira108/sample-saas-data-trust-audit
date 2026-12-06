-- Project:     sample-saas-data-trust-audit
-- Layer:       qa (Standard 1, Trust & Quality, Part B)
-- Query:       12_chain_dau.sql
-- Purpose:     Reconciliation Chain, staging -> intermediate for daily active users:
--              recompute DAU from staging events and compare day by day.
-- Source:      staging.stg_app_events, intermediate.int_daily_active_users
-- Destination: none (results reviewed and recorded in NOTES)

-- Check 1: recomputed DAU vs the table, plus the date range
WITH recomputed AS (
  SELECT
    event_date,
    COUNT(DISTINCT user_id) AS dau_recomputed           -- different users per day
  FROM staging.stg_app_events
  GROUP BY event_date
)
SELECT
  COUNT(*)                                          AS days_compared,
  COUNTIF(d.event_date IS NULL)                     AS days_missing_in_int,
  COUNTIF(r.event_date IS NULL)                     AS days_missing_in_staging,
  COUNTIF(d.dau != r.dau_recomputed)                AS days_different,
  MIN(COALESCE(d.event_date, r.event_date))         AS first_day,
  MAX(COALESCE(d.event_date, r.event_date))         AS last_day,
  DATE_DIFF(MAX(COALESCE(d.event_date, r.event_date)),
            MIN(COALESCE(d.event_date, r.event_date)), DAY) + 1 AS calendar_days   -- days from first to last
FROM intermediate.int_daily_active_users AS d
FULL OUTER JOIN recomputed AS r                         -- keeps days found on only one side
  ON r.event_date = d.event_date;

  -- Check 2: calendar days with no events at all
SELECT day
FROM UNNEST(GENERATE_DATE_ARRAY('2024-11-22', '2026-11-14')) AS day   -- every day from first to last
WHERE day NOT IN (
  SELECT DISTINCT event_date
  FROM staging.stg_app_events
  WHERE event_date IS NOT NULL                                         -- an empty date would break NOT IN
)
ORDER BY day;

-- Check 3: daily activity around both gaps (missing days simply don't appear)
SELECT
  event_date,
  COUNT(*)                AS events,
  COUNT(DISTINCT user_id) AS users
FROM staging.stg_app_events
WHERE event_date BETWEEN '2024-11-20' AND '2024-12-03'    -- around the first gap
   OR event_date BETWEEN '2026-10-15' AND '2026-10-28'    -- around the October gap
GROUP BY event_date
ORDER BY event_date;

