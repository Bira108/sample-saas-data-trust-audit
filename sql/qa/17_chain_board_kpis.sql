-- Project:     SampleSaaS Data Trust Audit
-- Layer:       QA
-- Query:       17_chain_board_kpis.sql
-- Purpose:     Test mart_board_kpis_monthly against the layers it is built from
-- Source:      marts.mart_board_kpis_monthly, intermediate.int_invoices_eur,
--              intermediate.int_customer_crm
-- Destination: none (read-only checks)
-- Result:      Board revenue is too high in all 24 months. Total extra:
--              EUR 157,829.33 (4.05%), exactly the invoices of the 77
--              customers duplicated in int_customer_crm.

-- Part 1: revenue per month, mart vs invoices before the CRM join
with source as (
  select
    date_trunc(invoice_date, month) as mth,
    round(sum(amount_eur), 2)       as rev_source
  from intermediate.int_invoices_eur
  group by 1
)
select
  m.mth,
  m.rev_tot,
  s.rev_source,
  round(m.rev_tot - s.rev_source, 2) as diff
from marts.mart_board_kpis_monthly m
left join source s
  on s.mth = m.mth
order by m.mth;
-- Result: diff positive in 24 of 24 months (e.g. +13,758.41 Jan 2026, +25,567.37 Jun 2026)

-- Part 2: root cause proof
select
  (select round(sum(rev_tot), 2)    from marts.mart_board_kpis_monthly)
  - (select round(sum(amount_eur), 2) from intermediate.int_invoices_eur) as total_extra_in_mart,
  (select round(sum(i.amount_eur), 2)
   from intermediate.int_invoices_eur i
   where i.customer_id in (
     select customer_id
     from intermediate.int_customer_crm
     group by customer_id
     having count(*) > 1
   ))                                                                     as invoices_of_duplicated_customers
from (select 1);
-- Result: 157,829.33 / 157,829.33. Root cause confirmed.
