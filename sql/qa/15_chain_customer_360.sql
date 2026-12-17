-- Project:     SampleSaaS Data Trust Audit
-- Layer:       QA
-- Query:       15_chain_customer_360.sql
-- Purpose:     Test mart_customer_360 against the layers it is built from
-- Source:      marts.mart_customer_360, intermediate.int_customer_crm,
--              staging.stg_subscriptions, staging.stg_crm_companies,
--              staging.stg_customers
-- Destination: none (read-only checks)
-- Result:      2,077 rows for 2,000 customers. All 77 extra rows come from
--              duplicate domains in stg_crm_companies (join on email_domain).

-- Part 1: grain check on the mart
select
  count(*)                    as total_rows,
  count(distinct customer_id) as distinct_customers
from marts.mart_customer_360;
-- Result: 2077 rows, 2000 customers

-- Part 2: do multiple subscriptions explain the extra rows?
with subs_per_customer as (
  select
    customer_id,
    count(*) as n_subs
  from staging.stg_subscriptions
  where customer_id in (select customer_id from intermediate.int_customer_crm)
  group by customer_id
)
select
  countif(n_subs > 1) as customers_with_multiple_subs,
  sum(n_subs - 1)     as extra_rows
from subs_per_customer;
-- Result: 0 extra rows. Subscriptions are not the cause.

-- Part 3: grain check on the base table
select
  count(*)                    as total_rows,
  count(distinct customer_id) as distinct_customers
from intermediate.int_customer_crm;
-- Result: 2077 rows, 2000 customers. Duplicates exist before the mart.

-- Part 4: inspect the duplicates
with dupes as (
  select
    customer_id
  from intermediate.int_customer_crm
  group by customer_id
  having count(*) > 1
)
select
  cc.*
from intermediate.int_customer_crm cc
join dupes d
  on d.customer_id = cc.customer_id
order by cc.customer_id
limit 20;
-- Result: rows identical except crm_company_id

-- Part 5: root cause proof
with domain_counts as (
  select
    domain,
    count(*) as n_companies
  from staging.stg_crm_companies
  group by domain
  having count(*) > 1
)
select
  count(distinct c.customer_id) as affected_customers,
  sum(dc.n_companies - 1)       as extra_rows
from staging.stg_customers c
join domain_counts dc
  on dc.domain = c.email_domain;
-- Result: 77 affected customers, 77 extra rows. Root cause confirmed.

-- Part 6: do duplicate company records disagree on account owner?
with owners_per_customer as (
  select
    customer_id,
    count(distinct account_owner) as n_owners
  from intermediate.int_customer_crm
  group by customer_id
  having count(*) > 1
)
select
  count(*)              as duplicated_customers,
  countif(n_owners > 1) as conflicting_owners
from owners_per_customer;
-- Result: 77 duplicated customers, 60 with two different account owners.


-- Part 7: how much LTV is counted twice in the mart?
with one_row_per_customer as (
  select distinct
    customer_id,
    ltv
  from marts.mart_customer_360
)
select
  (select round(sum(ltv), 2) from marts.mart_customer_360) as ltv_mart_total,
  round(sum(ltv), 2)                                       as ltv_deduplicated
from one_row_per_customer;
-- Result: 4,059,585.91 vs 3,901,756.58. LTV overstated by EUR 157,829.33 (4.05%).

