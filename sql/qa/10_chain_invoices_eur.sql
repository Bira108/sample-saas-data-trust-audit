-- Project:     sample-saas-data-trust-audit
-- Layer:       qa (Standard 1, Trust & Quality, Part B)
-- Query:       10_chain_invoices_eur.sql
-- Purpose:     Reconciliation Chain, staging -> intermediate for invoices: same invoices
--              and amounts per currency, then a plausibility check of the conversion to EUR.
-- Source:      staging.stg_invoices, intermediate.int_invoices_eur
-- Destination: none (results reviewed and recorded in NOTES)

-- Check 1: same invoices and original amounts, per currency
WITH stg AS (
  SELECT currency, COUNT(*) AS invoices, ROUND(SUM(amount), 2) AS amount
  FROM staging.stg_invoices
  GROUP BY currency
),
intm AS (                                                   -- "intm", because INT is a reserved word
  SELECT currency, COUNT(*) AS invoices,
         COUNT(DISTINCT invoice_id) AS distinct_invoices,   -- a join can create copies: check
         ROUND(SUM(amount), 2) AS amount
  FROM intermediate.int_invoices_eur
  GROUP BY currency
)
SELECT
  COALESCE(s.currency, i.currency) AS currency,
  s.invoices            AS stg_invoices,
  i.invoices            AS int_invoices,
  i.distinct_invoices   AS int_distinct_invoices,
  s.amount              AS stg_amount,
  i.amount              AS int_amount,
  ROUND(i.amount - s.amount, 2) AS amount_difference
FROM stg AS s
FULL OUTER JOIN intm AS i                                   -- keeps a currency found on only one side
  ON i.currency = s.currency
ORDER BY currency;

-- Check 2: is the conversion plausible? One row per currency
SELECT
  currency,
  COUNT(*)                       AS invoices,
  COUNTIF(rate_to_eur IS NULL)   AS rate_missing,
  COUNTIF(rate_to_eur = 1)       AS rate_exactly_1,
  ROUND(MIN(rate_to_eur), 4)     AS min_rate,
  ROUND(MAX(rate_to_eur), 4)     AS max_rate,
  ROUND(SUM(amount_eur), 2)      AS amount_eur
FROM intermediate.int_invoices_eur
GROUP BY currency
ORDER BY currency;

-- Check 3: what happens to amount_eur when the rate is missing?
SELECT
  currency,
  COUNTIF(rate_to_eur IS NULL)                         AS rate_missing,
  COUNTIF(rate_to_eur IS NULL AND amount_eur IS NULL)  AS amount_eur_empty,          -- left empty
  COUNTIF(rate_to_eur IS NULL AND amount_eur = amount) AS amount_eur_equals_original -- copied unchanged
FROM intermediate.int_invoices_eur
GROUP BY currency
ORDER BY currency;

-- Check 4: estimated size of the error for invoices without a rate (GBP and USD)
WITH avg_rate AS (                                         -- average known rate per currency
  SELECT currency, AVG(rate_to_eur) AS avg_rate
  FROM intermediate.int_invoices_eur
  WHERE rate_to_eur IS NOT NULL
  GROUP BY currency
)
SELECT
  i.currency,
  COUNT(*)                                       AS invoices_without_rate,
  ROUND(SUM(i.amount_eur), 2)                    AS amount_eur_as_recorded,   -- converted at 1
  ROUND(SUM(i.amount * a.avg_rate), 2)           AS amount_eur_estimated,     -- converted at the average rate
  ROUND(SUM(i.amount_eur) - SUM(i.amount * a.avg_rate), 2) AS error_eur      -- + too high, - too low
FROM intermediate.int_invoices_eur AS i
JOIN avg_rate AS a
  ON a.currency = i.currency
WHERE i.rate_to_eur IS NULL
  AND i.currency != 'EUR'                                  -- EUR is correct at rate 1
GROUP BY i.currency
ORDER BY i.currency;

-- Check 5: on which weekdays do invoices miss a rate?
SELECT
  EXTRACT(DAYOFWEEK FROM invoice_date) AS day_number,   -- 1 = Sunday ... 7 = Saturday
  FORMAT_DATE('%A', invoice_date)      AS weekday,      -- the day's name
  COUNT(*)                             AS invoices,
  COUNTIF(rate_to_eur IS NULL)         AS without_rate
FROM intermediate.int_invoices_eur
GROUP BY day_number, weekday
ORDER BY day_number;

-- Check 6: the weekday invoices without a rate, by date and currency
SELECT
  invoice_date,
  FORMAT_DATE('%A', invoice_date) AS weekday,
  currency,
  COUNT(*)                        AS invoices_without_rate
FROM intermediate.int_invoices_eur
WHERE rate_to_eur IS NULL
  AND EXTRACT(DAYOFWEEK FROM invoice_date) BETWEEN 2 AND 6   -- Monday (2) to Friday (6)
GROUP BY invoice_date, weekday, currency
ORDER BY invoice_date, currency;

-- Check 7: does the rates table have GBP and USD rates in the gap period?
SELECT
  currency,
  COUNT(*)       AS rate_days,          -- business days with a rate
  MIN(rate_date) AS first_date,
  MAX(rate_date) AS last_date
FROM raw.ref_fx_rates
WHERE rate_date BETWEEN '2026-06-08' AND '2026-06-26'   -- the three weeks
GROUP BY currency
ORDER BY currency;
