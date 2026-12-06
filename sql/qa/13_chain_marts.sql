-- Project:     sample-saas-data-trust-audit
-- Layer:       qa (Standard 1, Trust & Quality, Part B)
-- Query:       13_chain_marts.sql
-- Purpose:     Reconciliation Chain, link 3: compare the Finance and Board marts month
--              by month (revenue and customers): the client's main question.
-- Source:      marts.mart_finance_mrr_monthly, marts.mart_board_kpis_monthly
-- Destination: none (results reviewed and recorded in NOTES)

-- Check 1: Finance vs Board, month by month
SELECT
  COALESCE(f.month_start, b.mth)    AS month,
  ROUND(f.mrr_eur, 2)               AS finance_mrr,
  ROUND(b.rev_tot, 2)               AS board_revenue,
  ROUND(b.rev_tot - f.mrr_eur, 2)   AS revenue_difference,     -- + Board higher, - Board lower
  f.paying_customers                AS finance_customers,
  b.cust_n                          AS board_customers,
  b.cust_n - f.paying_customers     AS customer_difference
FROM marts.mart_finance_mrr_monthly AS f
FULL OUTER JOIN marts.mart_board_kpis_monthly AS b      -- keeps a month found in only one mart
  ON b.mth = f.month_start
ORDER BY month;
