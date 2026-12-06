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

-- Check 2: how much of Board revenue is the fan-out? (unexplained should be about 0)
WITH dup_customers AS (                                    -- the 77 customers with two CRM rows
  SELECT customer_id
  FROM intermediate.int_customer_crm
  GROUP BY customer_id
  HAVING COUNT(*) > 1
),
invoiced AS (                                              -- invoices per month, each counted once
  SELECT
    DATE_TRUNC(i.invoice_date, MONTH)                     AS mth,
    SUM(i.amount_eur)                                     AS invoiced_eur,
    SUM(IF(d.customer_id IS NOT NULL, i.amount_eur, 0))   AS fanout_eur     -- invoices of the 77
  FROM intermediate.int_invoices_eur AS i
  LEFT JOIN dup_customers AS d
    ON d.customer_id = i.customer_id
  GROUP BY mth
)
SELECT
  b.mth,
  b.rev_tot                                              AS board_revenue,
  ROUND(i.invoiced_eur, 2)                               AS invoiced_once,
  ROUND(b.rev_tot - i.invoiced_eur, 2)                   AS extra_in_board,
  ROUND(i.fanout_eur, 2)                                 AS fanout_customers_invoices,
  ROUND(b.rev_tot - i.invoiced_eur - i.fanout_eur, 2)    AS unexplained
FROM marts.mart_board_kpis_monthly AS b
JOIN invoiced AS i
  ON i.mth = b.mth
ORDER BY b.mth;
