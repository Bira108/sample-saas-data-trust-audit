-- Project:     SampleSaaS Data Trust Audit
-- Layer:       QA
-- Query:       16_chain_sales_pipeline.sql
-- Purpose:     Test mart_sales_pipeline against the layers it is built from
-- Source:      marts.mart_sales_pipeline, staging.stg_crm_deals,
--              staging.stg_crm_companies
-- Destination: none (read-only checks)
-- Result:      Clean. Grain, completeness and value all match staging.

-- Part 1: grain check (one row per deal)
select
  (select count(*)                from marts.mart_sales_pipeline) as mart_rows,
  (select count(distinct deal_id) from marts.mart_sales_pipeline) as mart_distinct_deals,
  (select count(*)                from staging.stg_crm_deals)      as staging_rows
from (select 1);
-- Result: 1263 / 1263 / 1263

-- Part 2: do all deals find their company?
select
  countif(d.company_id is null)                               as deals_without_company_id,
  countif(d.company_id is not null and co.company_id is null) as deals_with_unknown_company
from staging.stg_crm_deals d
left join staging.stg_crm_companies co
  on co.company_id = d.company_id;
-- Result: 0 / 0

-- Part 3: does the pipeline value match staging?
select
  (select round(sum(amount_eur), 2) from marts.mart_sales_pipeline) as mart_amount_eur,
  (select round(sum(amount_eur), 2) from staging.stg_crm_deals)      as staging_amount_eur
from (select 1);
-- Result: 5,338,494.00 / 5,338,494.00
