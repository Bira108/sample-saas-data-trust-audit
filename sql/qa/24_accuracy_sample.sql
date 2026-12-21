-- Project:     sample-saas-data-trust-audit
-- Layer:       qa (Standard 1, Trust & Quality, Part A)
-- Query:       24_accuracy_sample.sql
-- Purpose:     Accuracy: does the data match reality? A random sample of 5 invoices
--              from staging, compared value by value with the source file.
--              Source in this practice run: the CSV export raw/raw_billing_invoices
--              (sample_client_package1). At a real client: the billing system (Stripe).
-- Source:      staging.stg_invoices; source file raw_billing_invoices.csv
-- Destination: none (read-only check; comparison done by hand in Excel)
-- Result:      PASS. 25 of 25 values match (5 invoices x 5 columns).

-- Random but reproducible sample: FARM_FINGERPRINT turns each invoice_id into a
-- scrambled number, so sorting by it mixes the rows; the order is the same on every run.
SELECT
  invoice_id,
  customer_id,
  invoice_date,
  amount,
  currency,
  status
FROM staging.stg_invoices
ORDER BY FARM_FINGERPRINT(invoice_id)
LIMIT 5;
-- Result (all matched the CSV; file opened read-only, closed without saving):
--   in_0002670 | cus_100531 | 2026-02-01 |   48.00 | EUR | paid
--   in_0004344 | cus_100882 | 2026-04-27 |  270.00 | EUR | paid
--   in_0002815 | cus_100554 | 2026-04-08 | 2025.00 | EUR | paid
--   in_0000129 | cus_100025 | 2026-08-07 |  253.00 | GBP | paid
--   in_0000688 | cus_100143 | 2025-04-13 |   72.00 | EUR | paid
-- Limit: 5 records prove the load and staging kept values intact for this sample,
--   not for every row. Row counts were matched for all tables in query 06.

