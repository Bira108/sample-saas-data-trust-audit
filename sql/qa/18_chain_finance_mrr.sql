-- Project:     SampleSaaS Data Trust Audit
-- Layer:       QA
-- Query:       18_chain_finance_mrr.sql
-- Purpose:     Test mart_finance_mrr_monthly against the layer it is built from
-- Source:      marts.mart_finance_mrr_monthly, intermediate.int_mrr_monthly,
--              marts.INFORMATION_SCHEMA.TABLES
-- Destination: none (read-only checks)
-- Result:      Logic correct, data stale. The gap to the source is fully
--              explained: future months (by design) plus December 2026,
--              missing because the table was last built on 19 Nov 2026.

-- Part 1: totals and the date filter
select
  (select round(sum(mrr_eur), 2) from intermediate.int_mrr_monthly)       as source_total,
  (select round(sum(mrr_eur), 2) from marts.mart_finance_mrr_monthly)       as mart_total,
  (select count(distinct month_start)
   from intermediate.int_mrr_monthly
   where month_start > date_trunc(current_date(), month))                   as future_months,
  (select round(sum(mrr_eur), 2)
   from intermediate.int_mrr_monthly
   where month_start > date_trunc(current_date(), month))                   as future_mrr
from (select 1);
-- Result (run 17 Dec 2026): 3,896,167.67 / 3,350,667.82 / 10 / 461,918.97
-- Gap 545,499.85 = 461,918.97 (future months) + 83,580.88 (unexplained)

-- Part 2: is the unexplained gap exactly December 2026?
select
  round(sum(mrr_eur), 2) as dec_2026_mrr
from intermediate.int_mrr_monthly
where month_start = date '2026-12-01';
-- Result: 83,580.88. Gap fully explained.

-- Part 3: when was the mart built, and what is its latest month?
select
  (select max(creation_time)
   from marts.INFORMATION_SCHEMA.TABLES
   where table_name = 'mart_finance_mrr_monthly')          as table_built_at,
  (select max(month_start)
   from marts.mart_finance_mrr_monthly)                   as latest_month_in_mart
from (select 1);
-- Result: 2026-11-19 22:42 UTC / 2026-11-01. The mart is 28 days stale.

-- Part 4: freshness of all marts
select
  table_name,
  creation_time
from marts.INFORMATION_SCHEMA.TABLES
order by table_name;
-- Result: all 5 marts built 2026-11-19 22:42:22 to 22:42:28 UTC.
-- One pipeline run, never repeated: the whole reporting layer is stale.
