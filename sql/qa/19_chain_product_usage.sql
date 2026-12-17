-- Project:     SampleSaaS Data Trust Audit
-- Layer:       QA
-- Query:       19_chain_product_usage.sql
-- Purpose:     Test mart_product_usage_monthly against the layer it is built from
-- Source:      marts.mart_product_usage_monthly, staging.stg_app_events
-- Destination: none (read-only checks)
-- Result:      7,127 duplicate events (1.96%) in stg_app_events, spread evenly
--              across all event types, passed straight into the mart.
--              Event counts about 2% too high; MAU not affected.

-- Part 1: grain of the source (one row per event?)
select
  count(*)                 as total_rows,
  count(distinct event_id) as distinct_events
from staging.stg_app_events;
-- Result: 370,206 rows / 363,079 unique events. 7,127 duplicates (1.96%).

-- Part 2: duplicates by event type
select
  event_name,
  count(*)                              as total_rows,
  count(distinct event_id)              as unique_events,
  count(*) - count(distinct event_id)   as duplicates
from staging.stg_app_events
group by 1
order by duplicates desc;
-- Result: every type affected, 1.85% to 2.05% (login 2,410; summary_generated
-- 1,487; meeting_recorded 1,430; note_edited 917; summary_shared 608;
-- export_pdf 275). Even spread points to the delivery pipeline, not one feature.

-- Part 3: does the mart carry the duplicates?
select
  (select sum(events_total) from marts.mart_product_usage_monthly) as mart_events_total,
  (select count(*)                from staging.stg_app_events)       as staging_rows,
  (select count(distinct event_id) from staging.stg_app_events)      as unique_events
from (select 1);
-- Result: 370,206 / 370,206 / 363,079. The mart passes all duplicates through.
