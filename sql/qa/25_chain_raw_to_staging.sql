-- Project:     sample-saas-data-trust-audit
-- Layer:       qa (Standard 1, Trust & Quality, Part B: Reconciliation Chain)
-- Query:       25_chain_raw_to_staging.sql
-- Purpose:     Raw -> staging for the 6 tables not chained before (app_users,
--              customers, refunds, subscriptions, crm_companies, crm_deals):
--              same rows and keys (part 1), same IDs both ways (part 2),
--              same values (part 3), and the diagnosis of every difference (part 4).
-- Source:      raw (6 tables), staging (6 tables)
-- Destination: none (read-only checks)
-- Result:      PASS. Nothing lost, nothing added, nothing changed by mistake.
--              Two deliberate cleaning steps explain every value difference:
--              emails lowercased (226 of 2,000) and refund amounts converted
--              from cents to euros (156 of 156). Both rules explain 100% of rows.
--              Whether these rules are documented is checked under Standard 2.

-- Part 1: rows and unique keys, raw vs staging
-- (raw_crm_companies names its key hs_object_id; staging renames it company_id)
SELECT 'app_users' AS tbl,
  (SELECT COUNT(*) FROM raw.raw_app_users) AS raw_rows,
  (SELECT COUNT(*) FROM staging.stg_app_users) AS stg_rows,
  (SELECT COUNT(DISTINCT user_id) FROM raw.raw_app_users) AS raw_keys,
  (SELECT COUNT(DISTINCT user_id) FROM staging.stg_app_users) AS stg_keys
UNION ALL SELECT 'customers',
  (SELECT COUNT(*) FROM raw.raw_billing_customers), (SELECT COUNT(*) FROM staging.stg_customers),
  (SELECT COUNT(DISTINCT customer_id) FROM raw.raw_billing_customers), (SELECT COUNT(DISTINCT customer_id) FROM staging.stg_customers)
UNION ALL SELECT 'refunds',
  (SELECT COUNT(*) FROM raw.raw_billing_refunds), (SELECT COUNT(*) FROM staging.stg_refunds),
  (SELECT COUNT(DISTINCT refund_id) FROM raw.raw_billing_refunds), (SELECT COUNT(DISTINCT refund_id) FROM staging.stg_refunds)
UNION ALL SELECT 'subscriptions',
  (SELECT COUNT(*) FROM raw.raw_billing_subscriptions), (SELECT COUNT(*) FROM staging.stg_subscriptions),
  (SELECT COUNT(DISTINCT subscription_id) FROM raw.raw_billing_subscriptions), (SELECT COUNT(DISTINCT subscription_id) FROM staging.stg_subscriptions)
UNION ALL SELECT 'crm_companies',
  (SELECT COUNT(*) FROM raw.raw_crm_companies), (SELECT COUNT(*) FROM staging.stg_crm_companies),
  (SELECT COUNT(DISTINCT hs_object_id) FROM raw.raw_crm_companies), (SELECT COUNT(DISTINCT company_id) FROM staging.stg_crm_companies)
UNION ALL SELECT 'crm_deals',
  (SELECT COUNT(*) FROM raw.raw_crm_deals), (SELECT COUNT(*) FROM staging.stg_crm_deals),
  (SELECT COUNT(DISTINCT deal_id) FROM raw.raw_crm_deals), (SELECT COUNT(DISTINCT deal_id) FROM staging.stg_crm_deals);
-- Result: all 6 match (rows = keys on both sides): app_users 13,032; customers 2,000;
--   refunds 156; subscriptions 2,000; crm_companies 2,303; crm_deals 1,263.

---

-- Part 2: same IDs in both directions. EXCEPT DISTINCT lists IDs in the first set
-- that are missing from the second. CAST to STRING so text and number IDs compare.
SELECT 'app_users' AS tbl,
  (SELECT COUNT(*) FROM (SELECT CAST(user_id AS STRING) FROM raw.raw_app_users EXCEPT DISTINCT SELECT CAST(user_id AS STRING) FROM staging.stg_app_users)) AS raw_not_in_stg,
  (SELECT COUNT(*) FROM (SELECT CAST(user_id AS STRING) FROM staging.stg_app_users EXCEPT DISTINCT SELECT CAST(user_id AS STRING) FROM raw.raw_app_users)) AS stg_not_in_raw
UNION ALL SELECT 'customers',
  (SELECT COUNT(*) FROM (SELECT CAST(customer_id AS STRING) FROM raw.raw_billing_customers EXCEPT DISTINCT SELECT CAST(customer_id AS STRING) FROM staging.stg_customers)),
  (SELECT COUNT(*) FROM (SELECT CAST(customer_id AS STRING) FROM staging.stg_customers EXCEPT DISTINCT SELECT CAST(customer_id AS STRING) FROM raw.raw_billing_customers))
UNION ALL SELECT 'refunds',
  (SELECT COUNT(*) FROM (SELECT CAST(refund_id AS STRING) FROM raw.raw_billing_refunds EXCEPT DISTINCT SELECT CAST(refund_id AS STRING) FROM staging.stg_refunds)),
  (SELECT COUNT(*) FROM (SELECT CAST(refund_id AS STRING) FROM staging.stg_refunds EXCEPT DISTINCT SELECT CAST(refund_id AS STRING) FROM raw.raw_billing_refunds))
UNION ALL SELECT 'subscriptions',
  (SELECT COUNT(*) FROM (SELECT CAST(subscription_id AS STRING) FROM raw.raw_billing_subscriptions EXCEPT DISTINCT SELECT CAST(subscription_id AS STRING) FROM staging.stg_subscriptions)),
  (SELECT COUNT(*) FROM (SELECT CAST(subscription_id AS STRING) FROM staging.stg_subscriptions EXCEPT DISTINCT SELECT CAST(subscription_id AS STRING) FROM raw.raw_billing_subscriptions))
UNION ALL SELECT 'crm_companies',
  (SELECT COUNT(*) FROM (SELECT CAST(hs_object_id AS STRING) FROM raw.raw_crm_companies EXCEPT DISTINCT SELECT CAST(company_id AS STRING) FROM staging.stg_crm_companies)),
  (SELECT COUNT(*) FROM (SELECT CAST(company_id AS STRING) FROM staging.stg_crm_companies EXCEPT DISTINCT SELECT CAST(hs_object_id AS STRING) FROM raw.raw_crm_companies))
UNION ALL SELECT 'crm_deals',
  (SELECT COUNT(*) FROM (SELECT CAST(deal_id AS STRING) FROM raw.raw_crm_deals EXCEPT DISTINCT SELECT CAST(deal_id AS STRING) FROM staging.stg_crm_deals)),
  (SELECT COUNT(*) FROM (SELECT CAST(deal_id AS STRING) FROM staging.stg_crm_deals EXCEPT DISTINCT SELECT CAST(deal_id AS STRING) FROM raw.raw_crm_deals));
-- Result: 0 / 0 on all 6 tables. Same IDs on both sides.

---

-- Part 3: same values. Raw and staging joined on their key (unique on both sides,
-- queries 07/08, so no fan-out). Each value is compared in a common form:
--   str  = text, trimmed
--   num  = NUMERIC
--   date = calendar date (text dates in raw are converted the same way)
-- mismatches   = rows where raw and staging disagree after that conversion
-- raw_unparsed = raw values that are filled but cannot be read as a number or date
SELECT 'app_users' AS tbl, 'customer_ref -> customer_id' AS col, 'str' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(TRIM(CAST(r.customer_ref AS STRING)) IS DISTINCT FROM TRIM(CAST(s.customer_id AS STRING))) AS mismatches,
  0 AS raw_unparsed
FROM raw.raw_app_users r
JOIN staging.stg_app_users s ON CAST(r.user_id AS STRING) = CAST(s.user_id AS STRING)
UNION ALL
SELECT 'app_users' AS tbl, 'role' AS col, 'str' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(TRIM(CAST(r.role AS STRING)) IS DISTINCT FROM TRIM(CAST(s.role AS STRING))) AS mismatches,
  0 AS raw_unparsed
FROM raw.raw_app_users r
JOIN staging.stg_app_users s ON CAST(r.user_id AS STRING) = CAST(s.user_id AS STRING)
UNION ALL
SELECT 'app_users' AS tbl, 'email' AS col, 'str' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(TRIM(CAST(r.email AS STRING)) IS DISTINCT FROM TRIM(CAST(s.email AS STRING))) AS mismatches,
  0 AS raw_unparsed
FROM raw.raw_app_users r
JOIN staging.stg_app_users s ON CAST(r.user_id AS STRING) = CAST(s.user_id AS STRING)
UNION ALL
SELECT 'app_users' AS tbl, 'signup_ts' AS col, 'date' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(CAST(SAFE_CAST(CAST(r.signup_ts AS STRING) AS TIMESTAMP) AS DATE) IS DISTINCT FROM CAST(SAFE_CAST(CAST(s.signup_ts AS STRING) AS TIMESTAMP) AS DATE)) AS mismatches,
  COUNTIF(r.signup_ts IS NOT NULL AND TRIM(CAST(r.signup_ts AS STRING)) != '' AND CAST(SAFE_CAST(CAST(r.signup_ts AS STRING) AS TIMESTAMP) AS DATE) IS NULL) AS raw_unparsed
FROM raw.raw_app_users r
JOIN staging.stg_app_users s ON CAST(r.user_id AS STRING) = CAST(s.user_id AS STRING)
UNION ALL
SELECT 'customers' AS tbl, 'currency' AS col, 'str' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(TRIM(CAST(r.currency AS STRING)) IS DISTINCT FROM TRIM(CAST(s.currency AS STRING))) AS mismatches,
  0 AS raw_unparsed
FROM raw.raw_billing_customers r
JOIN staging.stg_customers s ON CAST(r.customer_id AS STRING) = CAST(s.customer_id AS STRING)
UNION ALL
SELECT 'customers' AS tbl, 'country' AS col, 'str' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(TRIM(CAST(r.country AS STRING)) IS DISTINCT FROM TRIM(CAST(s.country AS STRING))) AS mismatches,
  0 AS raw_unparsed
FROM raw.raw_billing_customers r
JOIN staging.stg_customers s ON CAST(r.customer_id AS STRING) = CAST(s.customer_id AS STRING)
UNION ALL
SELECT 'customers' AS tbl, 'email' AS col, 'str' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(TRIM(CAST(r.email AS STRING)) IS DISTINCT FROM TRIM(CAST(s.email AS STRING))) AS mismatches,
  0 AS raw_unparsed
FROM raw.raw_billing_customers r
JOIN staging.stg_customers s ON CAST(r.customer_id AS STRING) = CAST(s.customer_id AS STRING)
UNION ALL
SELECT 'customers' AS tbl, 'created_at' AS col, 'date' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(CAST(SAFE_CAST(CAST(r.created_at AS STRING) AS TIMESTAMP) AS DATE) IS DISTINCT FROM CAST(SAFE_CAST(CAST(s.created_at AS STRING) AS TIMESTAMP) AS DATE)) AS mismatches,
  COUNTIF(r.created_at IS NOT NULL AND TRIM(CAST(r.created_at AS STRING)) != '' AND CAST(SAFE_CAST(CAST(r.created_at AS STRING) AS TIMESTAMP) AS DATE) IS NULL) AS raw_unparsed
FROM raw.raw_billing_customers r
JOIN staging.stg_customers s ON CAST(r.customer_id AS STRING) = CAST(s.customer_id AS STRING)
UNION ALL
SELECT 'refunds' AS tbl, 'invoice_id' AS col, 'str' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(TRIM(CAST(r.invoice_id AS STRING)) IS DISTINCT FROM TRIM(CAST(s.invoice_id AS STRING))) AS mismatches,
  0 AS raw_unparsed
FROM raw.raw_billing_refunds r
JOIN staging.stg_refunds s ON CAST(r.refund_id AS STRING) = CAST(s.refund_id AS STRING)
UNION ALL
SELECT 'refunds' AS tbl, 'amount' AS col, 'num' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(SAFE_CAST(CAST(r.amount AS STRING) AS NUMERIC) IS DISTINCT FROM SAFE_CAST(CAST(s.amount AS STRING) AS NUMERIC)) AS mismatches,
  COUNTIF(r.amount IS NOT NULL AND TRIM(CAST(r.amount AS STRING)) != '' AND SAFE_CAST(CAST(r.amount AS STRING) AS NUMERIC) IS NULL) AS raw_unparsed
FROM raw.raw_billing_refunds r
JOIN staging.stg_refunds s ON CAST(r.refund_id AS STRING) = CAST(s.refund_id AS STRING)
UNION ALL
SELECT 'refunds' AS tbl, 'currency' AS col, 'str' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(TRIM(CAST(r.currency AS STRING)) IS DISTINCT FROM TRIM(CAST(s.currency AS STRING))) AS mismatches,
  0 AS raw_unparsed
FROM raw.raw_billing_refunds r
JOIN staging.stg_refunds s ON CAST(r.refund_id AS STRING) = CAST(s.refund_id AS STRING)
UNION ALL
SELECT 'refunds' AS tbl, 'created_at' AS col, 'date' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(CAST(SAFE_CAST(CAST(r.created_at AS STRING) AS TIMESTAMP) AS DATE) IS DISTINCT FROM CAST(SAFE_CAST(CAST(s.created_at AS STRING) AS TIMESTAMP) AS DATE)) AS mismatches,
  COUNTIF(r.created_at IS NOT NULL AND TRIM(CAST(r.created_at AS STRING)) != '' AND CAST(SAFE_CAST(CAST(r.created_at AS STRING) AS TIMESTAMP) AS DATE) IS NULL) AS raw_unparsed
FROM raw.raw_billing_refunds r
JOIN staging.stg_refunds s ON CAST(r.refund_id AS STRING) = CAST(s.refund_id AS STRING)
UNION ALL
SELECT 'subscriptions' AS tbl, 'customer_id' AS col, 'str' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(TRIM(CAST(r.customer_id AS STRING)) IS DISTINCT FROM TRIM(CAST(s.customer_id AS STRING))) AS mismatches,
  0 AS raw_unparsed
FROM raw.raw_billing_subscriptions r
JOIN staging.stg_subscriptions s ON CAST(r.subscription_id AS STRING) = CAST(s.subscription_id AS STRING)
UNION ALL
SELECT 'subscriptions' AS tbl, 'plan_id' AS col, 'str' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(TRIM(CAST(r.plan_id AS STRING)) IS DISTINCT FROM TRIM(CAST(s.plan_id AS STRING))) AS mismatches,
  0 AS raw_unparsed
FROM raw.raw_billing_subscriptions r
JOIN staging.stg_subscriptions s ON CAST(r.subscription_id AS STRING) = CAST(s.subscription_id AS STRING)
UNION ALL
SELECT 'subscriptions' AS tbl, 'quantity -> seats' AS col, 'num' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(SAFE_CAST(CAST(r.quantity AS STRING) AS NUMERIC) IS DISTINCT FROM SAFE_CAST(CAST(s.seats AS STRING) AS NUMERIC)) AS mismatches,
  COUNTIF(r.quantity IS NOT NULL AND TRIM(CAST(r.quantity AS STRING)) != '' AND SAFE_CAST(CAST(r.quantity AS STRING) AS NUMERIC) IS NULL) AS raw_unparsed
FROM raw.raw_billing_subscriptions r
JOIN staging.stg_subscriptions s ON CAST(r.subscription_id AS STRING) = CAST(s.subscription_id AS STRING)
UNION ALL
SELECT 'subscriptions' AS tbl, 'status' AS col, 'str' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(TRIM(CAST(r.status AS STRING)) IS DISTINCT FROM TRIM(CAST(s.status AS STRING))) AS mismatches,
  0 AS raw_unparsed
FROM raw.raw_billing_subscriptions r
JOIN staging.stg_subscriptions s ON CAST(r.subscription_id AS STRING) = CAST(s.subscription_id AS STRING)
UNION ALL
SELECT 'subscriptions' AS tbl, 'created_at' AS col, 'date' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(CAST(SAFE_CAST(CAST(r.created_at AS STRING) AS TIMESTAMP) AS DATE) IS DISTINCT FROM CAST(SAFE_CAST(CAST(s.created_at AS STRING) AS TIMESTAMP) AS DATE)) AS mismatches,
  COUNTIF(r.created_at IS NOT NULL AND TRIM(CAST(r.created_at AS STRING)) != '' AND CAST(SAFE_CAST(CAST(r.created_at AS STRING) AS TIMESTAMP) AS DATE) IS NULL) AS raw_unparsed
FROM raw.raw_billing_subscriptions r
JOIN staging.stg_subscriptions s ON CAST(r.subscription_id AS STRING) = CAST(s.subscription_id AS STRING)
UNION ALL
SELECT 'subscriptions' AS tbl, 'current_period_start' AS col, 'date' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(CAST(SAFE_CAST(CAST(r.current_period_start AS STRING) AS TIMESTAMP) AS DATE) IS DISTINCT FROM CAST(SAFE_CAST(CAST(s.current_period_start AS STRING) AS TIMESTAMP) AS DATE)) AS mismatches,
  COUNTIF(r.current_period_start IS NOT NULL AND TRIM(CAST(r.current_period_start AS STRING)) != '' AND CAST(SAFE_CAST(CAST(r.current_period_start AS STRING) AS TIMESTAMP) AS DATE) IS NULL) AS raw_unparsed
FROM raw.raw_billing_subscriptions r
JOIN staging.stg_subscriptions s ON CAST(r.subscription_id AS STRING) = CAST(s.subscription_id AS STRING)
UNION ALL
SELECT 'subscriptions' AS tbl, 'current_period_end' AS col, 'date' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(CAST(SAFE_CAST(CAST(r.current_period_end AS STRING) AS TIMESTAMP) AS DATE) IS DISTINCT FROM CAST(SAFE_CAST(CAST(s.current_period_end AS STRING) AS TIMESTAMP) AS DATE)) AS mismatches,
  COUNTIF(r.current_period_end IS NOT NULL AND TRIM(CAST(r.current_period_end AS STRING)) != '' AND CAST(SAFE_CAST(CAST(r.current_period_end AS STRING) AS TIMESTAMP) AS DATE) IS NULL) AS raw_unparsed
FROM raw.raw_billing_subscriptions r
JOIN staging.stg_subscriptions s ON CAST(r.subscription_id AS STRING) = CAST(s.subscription_id AS STRING)
UNION ALL
SELECT 'crm_companies' AS tbl, 'domain' AS col, 'str' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(TRIM(CAST(r.domain AS STRING)) IS DISTINCT FROM TRIM(CAST(s.domain AS STRING))) AS mismatches,
  0 AS raw_unparsed
FROM raw.raw_crm_companies r
JOIN staging.stg_crm_companies s ON CAST(r.hs_object_id AS STRING) = CAST(s.company_id AS STRING)
UNION ALL
SELECT 'crm_companies' AS tbl, 'lifecyclestage -> lifecycle_stage' AS col, 'str' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(TRIM(CAST(r.lifecyclestage AS STRING)) IS DISTINCT FROM TRIM(CAST(s.lifecycle_stage AS STRING))) AS mismatches,
  0 AS raw_unparsed
FROM raw.raw_crm_companies r
JOIN staging.stg_crm_companies s ON CAST(r.hs_object_id AS STRING) = CAST(s.company_id AS STRING)
UNION ALL
SELECT 'crm_companies' AS tbl, 'numberofemployees -> employees' AS col, 'num' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(SAFE_CAST(CAST(r.numberofemployees AS STRING) AS NUMERIC) IS DISTINCT FROM SAFE_CAST(CAST(s.employees AS STRING) AS NUMERIC)) AS mismatches,
  COUNTIF(r.numberofemployees IS NOT NULL AND TRIM(CAST(r.numberofemployees AS STRING)) != '' AND SAFE_CAST(CAST(r.numberofemployees AS STRING) AS NUMERIC) IS NULL) AS raw_unparsed
FROM raw.raw_crm_companies r
JOIN staging.stg_crm_companies s ON CAST(r.hs_object_id AS STRING) = CAST(s.company_id AS STRING)
UNION ALL
SELECT 'crm_companies' AS tbl, 'createdate -> created_at' AS col, 'date' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(CAST(SAFE_CAST(CAST(r.createdate AS STRING) AS TIMESTAMP) AS DATE) IS DISTINCT FROM CAST(SAFE_CAST(CAST(s.created_at AS STRING) AS TIMESTAMP) AS DATE)) AS mismatches,
  COUNTIF(r.createdate IS NOT NULL AND TRIM(CAST(r.createdate AS STRING)) != '' AND CAST(SAFE_CAST(CAST(r.createdate AS STRING) AS TIMESTAMP) AS DATE) IS NULL) AS raw_unparsed
FROM raw.raw_crm_companies r
JOIN staging.stg_crm_companies s ON CAST(r.hs_object_id AS STRING) = CAST(s.company_id AS STRING)
UNION ALL
SELECT 'crm_deals' AS tbl, 'hs_company_id -> company_id' AS col, 'str' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(TRIM(CAST(r.hs_company_id AS STRING)) IS DISTINCT FROM TRIM(CAST(s.company_id AS STRING))) AS mismatches,
  0 AS raw_unparsed
FROM raw.raw_crm_deals r
JOIN staging.stg_crm_deals s ON CAST(r.deal_id AS STRING) = CAST(s.deal_id AS STRING)
UNION ALL
SELECT 'crm_deals' AS tbl, 'dealstage -> stage' AS col, 'str' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(TRIM(CAST(r.dealstage AS STRING)) IS DISTINCT FROM TRIM(CAST(s.stage AS STRING))) AS mismatches,
  0 AS raw_unparsed
FROM raw.raw_crm_deals r
JOIN staging.stg_crm_deals s ON CAST(r.deal_id AS STRING) = CAST(s.deal_id AS STRING)
UNION ALL
SELECT 'crm_deals' AS tbl, 'amount -> amount_eur' AS col, 'num' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(SAFE_CAST(CAST(r.amount AS STRING) AS NUMERIC) IS DISTINCT FROM SAFE_CAST(CAST(s.amount_eur AS STRING) AS NUMERIC)) AS mismatches,
  COUNTIF(r.amount IS NOT NULL AND TRIM(CAST(r.amount AS STRING)) != '' AND SAFE_CAST(CAST(r.amount AS STRING) AS NUMERIC) IS NULL) AS raw_unparsed
FROM raw.raw_crm_deals r
JOIN staging.stg_crm_deals s ON CAST(r.deal_id AS STRING) = CAST(s.deal_id AS STRING)
UNION ALL
SELECT 'crm_deals' AS tbl, 'createdate -> created_at' AS col, 'date' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(CAST(SAFE_CAST(CAST(r.createdate AS STRING) AS TIMESTAMP) AS DATE) IS DISTINCT FROM CAST(SAFE_CAST(CAST(s.created_at AS STRING) AS TIMESTAMP) AS DATE)) AS mismatches,
  COUNTIF(r.createdate IS NOT NULL AND TRIM(CAST(r.createdate AS STRING)) != '' AND CAST(SAFE_CAST(CAST(r.createdate AS STRING) AS TIMESTAMP) AS DATE) IS NULL) AS raw_unparsed
FROM raw.raw_crm_deals r
JOIN staging.stg_crm_deals s ON CAST(r.deal_id AS STRING) = CAST(s.deal_id AS STRING)
UNION ALL
SELECT 'crm_deals' AS tbl, 'closedate -> close_date' AS col, 'date' AS kind,
  COUNT(*) AS joined_rows,
  COUNTIF(CAST(SAFE_CAST(CAST(r.closedate AS STRING) AS TIMESTAMP) AS DATE) IS DISTINCT FROM CAST(SAFE_CAST(CAST(s.close_date AS STRING) AS TIMESTAMP) AS DATE)) AS mismatches,
  COUNTIF(r.closedate IS NOT NULL AND TRIM(CAST(r.closedate AS STRING)) != '' AND CAST(SAFE_CAST(CAST(r.closedate AS STRING) AS TIMESTAMP) AS DATE) IS NULL) AS raw_unparsed
FROM raw.raw_crm_deals r
JOIN staging.stg_crm_deals s ON CAST(r.deal_id AS STRING) = CAST(s.deal_id AS STRING)
ORDER BY mismatches DESC, raw_unparsed DESC, tbl, col;
-- Result: 26 of 28 columns match exactly, raw_unparsed 0 everywhere.
--   customers.email: 226 of 2,000 differ; refunds.amount: 156 of 156 differ (see part 4).

---

-- Part 4: diagnosis of the two differences
-- 4a: look at the rows
SELECT r.customer_id, r.email AS raw_email, s.email AS stg_email
FROM raw.raw_billing_customers r
JOIN staging.stg_customers s ON r.customer_id = s.customer_id
WHERE TRIM(CAST(r.email AS STRING)) IS DISTINCT FROM TRIM(CAST(s.email AS STRING))
LIMIT 8;
-- Result: e.g. Elias.brown@orbitpartners.de -> elias.brown@orbitpartners.de. Staging lowercases emails.

SELECT r.refund_id, r.amount AS raw_amount, s.amount AS stg_amount, r.currency
FROM raw.raw_billing_refunds r
JOIN staging.stg_refunds s ON r.refund_id = s.refund_id
LIMIT 8;
-- Result: e.g. 43149 -> 431.49, 4240 -> 42.4 (EUR and GBP). Raw stores cents (Stripe), staging euros.

-- 4b: prove each rule explains every row
SELECT
  (SELECT COUNTIF(LOWER(TRIM(r.email)) = s.email)
     FROM raw.raw_billing_customers r JOIN staging.stg_customers s USING (customer_id)) AS emails_explained_by_lowercase,
  (SELECT COUNTIF(SAFE_CAST(CAST(r.amount AS STRING) AS NUMERIC) / 100 = SAFE_CAST(CAST(s.amount AS STRING) AS NUMERIC))
     FROM raw.raw_billing_refunds r JOIN staging.stg_refunds s USING (refund_id)) AS refunds_explained_by_cents
FROM (SELECT 1);
-- Result: 2,000 of 2,000 and 156 of 156. Both differences are deliberate, correct cleaning.
