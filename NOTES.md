# NOTES

Decisions, observations, gaps and questions, newest last.

- Pattern: `### YYYY-MM-DD | Phase | Type`, then What / Why it matters / Evidence / Next action
- Types: Decision, Observation, Gap, Question, Setup

### 2026-11-19 | Practice setup | Setup
- **What:** Recreated the sample client's warehouse in project samplesaas-sample-client: 5 datasets (raw, staging, intermediate, marts, audit_qa) in EU, and 10 raw tables loaded.
- **Why it matters:** Practice only. In a real audit the client's warehouse already exists, and we only read it.
- **Evidence:** Row counts of all 10 raw tables match load/LOAD_INSTRUCTIONS.md (for example raw_app_events: 370,206).
- **Next action:** Run client_repo/run_all.sql to build the client's staging, intermediate and marts layers.

### 2026-11-19 | Practice setup | Setup
- **What:** Ran the previous freelancer's run_all.sql. It completed without errors and built 17 tables (staging 8, intermediate 4, marts 5); 27 tables in total.
- **Why it matters:** The sample warehouse now matches what the client hands over at kickoff.
- **Evidence:** BigQuery query history, 19 Nov 2026; dataset table lists.
- **Next action:** Start Phase 0 of the audit.

### 2026-11-19 | Map | Observation
- **What:** Reference tables (ref_plans, ref_fx_rates) are stored in the raw dataset, mixed with source data.
- **Why it matters:** Raw should hold only untouched source data. Mixing them makes ownership and refresh rules unclear.
- **Evidence:** BigQuery dataset raw: 8 raw_ tables and 2 ref_ tables.
- **Next action:** Confirm at kickoff who maintains the reference files and how often. Consider for the fix plan.

### 2026-11-25 | Phase 0 | Setup
- **What:** Created the private repository sample-saas-data-trust-audit with folders sql/qa, docs and screenshots.
- **Why it matters:** Every query, finding and decision is recorded from the first step.
- **Evidence:** Repository commit history.
- **Next action:** Record the account roles, then hold the (simulated) kickoff from CLIENT_BRIEF.md.

### 2026-11-25 | Phase 0 | Decision
- **What:** In this practice my account is the project Owner. I will act as if I had only the audit access: read data and run queries everywhere, write only to audit_qa, and read query history and access settings.
- **Why it matters:** At a real client this access level is what protects their data. Here my own discipline has to replace it.
- **Evidence:** Role names differ by warehouse; see Platform notes in instructions_package_1. For this practice (BigQuery): BigQuery Data Viewer and BigQuery Job User on the project, BigQuery Data Editor on audit_qa only, BigQuery Resource Viewer for query history.
- **Next action:** Use access_export.csv as the client's access record for Standard 5. Hold the simulated kickoff from CLIENT_BRIEF.md.

### 2026-11-25 | Phase 0 | Setup
- **What:** Kickoff held with the client (simulated from CLIENT_BRIEF.md).
- **Client's pain, in their words:** "Our finance dashboard and our board pack show different monthly revenue, and our Series B investors start due diligence in six weeks. The freelancer who built our data setup left in the summer. We don't know which number is right, or what else is wrong."
- **Deadline:** Due diligence starts around 2027-01-06. The audit report must be delivered by 2026-12-09.
- **Access received:** Read access to the BigQuery project (raw, staging, intermediate, marts); write access to audit_qa only; the previous freelancer's repository; access_export.csv.
- **Scope confirmed:**
    - Warehouse: BigQuery, 27 tables (to confirm in Phase 1; limit 30)
    - Data sources: billing system, CRM, product app, reference files
    - Dashboards: Finance (marts.mart_finance_mrr_monthly), Board pack (marts.mart_board_kpis_monthly), Product (marts.mart_product_usage_monthly)
- **10 key metrics, word for word:** MRR; ARR; Paying customers; New customers per month; Churned customers per month; Monthly churn rate; ARPA (average revenue per account); Net revenue (after refunds); Trial-to-paid conversion rate; Monthly active users.
- **What the brief does NOT tell me:**
    - How each of the 10 metrics is defined, and who owns each definition
    - Which revenue number goes to the investors today, and by how much the two dashboards differ
    - Which BI tool runs the dashboards (the old README says Looker)
    - Who uses each dashboard, and how often
    - When the data loads each night, and who notices if a load fails
    - Who maintains the reference files (plans, exchange rates)
    - Whether the previous freelancer left any documentation beyond the README, and whether they can be contacted
    - Whether the company has a data protection contact or policy
    - My contact person, and the date of the walkthrough
- **Next action:** Phase 1, Map.

### 2026-11-25 | Phase 0 | Decision
- **What:** Added the client brief to docs/CLIENT_BRIEF.md.
- **Why it matters:** The client is fictional, so the brief helps demo readers understand the starting point. With a real client, the brief stays private and only the kickoff summary in NOTES goes in the repo.
- **Evidence:** docs/CLIENT_BRIEF.md; commit "Add fictional client brief for demo context".
- **Next action:** Phase 1, Map.

### 2026-11-25 | Phase 0 | Gap
- **What:** The project-wide storage metadata view (region-eu.INFORMATION_SCHEMA.TABLE_STORAGE) is not switched on. Switching it on is a project setting, with about a day's delay. Owner (Legacy) alone did not give access; adding BigQuery Data Viewer, Job User and Resource Viewer did.
- **Why it matters:** An audit must not change client settings. Access has to be tested at the start, before any planning.
- **Evidence:** Error messages from Test A and Test B, 25 Nov 2026; IAM roles on the project.
- **Next action:** Build the map from each dataset's own metadata (__TABLES__). Added an access test to Phase 0 of instructions_package_1.

### 2026-11-25 | Map | Setup
- **What:** Table inventory built: 27 tables (raw 10, staging 8, intermediate 4, marts 5), with rows, size and dates.
- **Why it matters:** The map is the base for every check and for the data catalogue.
- **Evidence:** sql/qa/00_inventory.sql; result table audit_qa.inv_tables.
- **Next action:** Phase 1, step 2: list every column with its type.

### 2026-11-25 | Map | Observation
- **What:** All 27 tables show 19 Nov 2026 as creation and last-modified date.
- **Why it matters:** Practice only: this is the setup date. In general, last_modified shows when a table was rebuilt, not how recent its data is. Freshness is checked on the dates inside the data (Standard 1, timeliness).
- **Evidence:** audit_qa.inv_tables.
- **Next action:** Phase 1, step 2: list every column with its type.

### 2026-11-26 | Map | Setup | Column inventory
- **What:** Ran `sql/qa/01_columns.sql` (dataset-level `INFORMATION_SCHEMA.COLUMNS` for raw, staging, intermediate, marts). Saved to `audit_qa.inv_columns`: 219 columns.
- **Why it matters:** Base list for the type checks (Standard 1) and the naming checks (Standard 4).
- **Evidence:** `sql/qa/01_columns.sql`, table `audit_qa.inv_columns`.
- **Next action:** Sanity-check the 219 against the table inventory.

### 2026-11-26 | Map | Observation | No column is required
- **What:** All 219 columns have `is_nullable = YES`. The warehouse enforces no required columns.
- **Why it matters:** Completeness can't be judged from metadata. Not a finding yet: it becomes one only if key columns contain empty values and nothing else (such as tests) protects them.
- **Evidence:** Count by `is_nullable` on `audit_qa.inv_columns`: YES 219, NO 0.
- **Next action:** Standard 1: count empty values in key columns. Standard 2: check whether any tests protect them.

### 2026-11-26 | Map | Observation | Table layers
- **What:** 25 of 27 tables have a name prefix that matches their dataset. The other 2 (`ref_plans`, `ref_fx_rates`) are reference tables kept in raw (first noted 2026-11-19); now classified as layer "reference".
- **Why it matters:** Consistent naming makes the setup easier to read for people and AI tools (Standard 4). Reference tables still need an owner and an update rule.
- **Evidence:** `sql/qa/02_layers.sql`, table `audit_qa.inv_layers`.
- **Next action:** Standard 2: check whether the reference tables are documented (who updates them, and how often).

### 2026-11-26 | Map | Question | Marts without a dashboard
- **What:** 3 of 5 marts match the dashboards in the client brief (not verified in a BI tool). `mart_customer_360` and `mart_sales_pipeline` are read by no listed dashboard.
- **Why it matters:** An unused mart costs storage and refresh time, and nobody notices when it breaks. A mart used outside the dashboards needs to be known before anything changes.
- **Evidence:** `sql/qa/03_dashboards.sql`, table `audit_qa.inv_dashboards`.
- **Next action:** Ask the client who uses these two marts. Cost snapshot: check query history for who reads them.

### 2026-11-26 | Map | Setup | Lineage
- **What:** Lineage built from BigQuery query history: 26 table-to-table links and 3 dashboard links. Diagram in `docs/lineage.md`.
- **Why it matters:** Shows where every dashboard number comes from. Base for Standard 3.
- **Evidence:** `sql/qa/04_lineage.sql`, table `audit_qa.inv_lineage`, `docs/lineage.md`.
- **Next action:** Check the diagram for tables with no arrows.

### 2026-11-26 | Map | Observation | Finance and board paths split
- **What:** The Finance dashboard and the Board pack share `int_invoices_eur`. After it, Finance goes through `int_mrr_monthly`. The Board pack reads `int_invoices_eur` directly and adds `int_customer_crm` and `stg_subscriptions`.
- **Why it matters:** The revenue difference the client reported must start after `int_invoices_eur`. Suspects: two different revenue calculations, and the two extra tables the Board pack joins.
- **Evidence:** `docs/lineage.md`.
- **Next action:** Standard 3: compare one month of revenue at `int_invoices_eur`, `int_mrr_monthly` and both marts.

### 2026-11-26 | Map | Observation | Tables nothing reads
- **What:** Three tables are built or loaded but read by nothing: `ref_plans` (raw), `stg_refunds` (staging), `int_daily_active_users` (intermediate).
- **Why it matters:** Either waste (storage, refresh time, maintenance) or a sign that a metric ignores data it should use. Related key metrics: #8 Net revenue (refunds), #10 Monthly active users, #7 ARPA (plan prices).
- **Evidence:** `docs/lineage.md`, table `audit_qa.inv_lineage`.
- **Next action:** Standard 3: check where refunds are subtracted, how active users are defined, and where plan prices come from.

### 2026-11-30 | Map | Setup | Lineage diagram generated
- **What:** Added `sql/qa/05_lineage_mermaid.sql`: writes the Mermaid diagram text from `inv_tables`, `inv_dashboards` and `inv_lineage` (70 lines). `docs/lineage.md` now uses its output.
- **Why it matters:** The diagram comes straight from the evidence, with no hand-typing. Tested once against the hand-typed version: same 30 boxes, same 29 arrows.
- **Evidence:** `sql/qa/05_lineage_mermaid.sql`, `docs/lineage.md`.
- **Next action:** Phase 1, step 6: raw sources.

### 2026-11-30 | Map | Setup | Raw sources
- **What:** Recorded the source system of each raw table (Billing, CRM, Product app, Reference files) and compared source row counts with loaded rows. All 10 match (difference 0).
- **Why it matters:** First link of the Reconciliation Chain (source → raw): no rows lost or added at load. Row counts alone don't prove the data is correct; Standard 1 checks the content.
- **Evidence:** `sql/qa/06_sources.sql`, table `audit_qa.inv_sources`.
- **Next action:** Phase 1 complete. Start Standard 1: Trust & Quality.

### 2026-11-30 | Trust & Quality | Observation | Duplicate events in raw
- **What:** `raw_app_events` has 370,206 rows but 363,079 distinct `event_id`s: 7,127 events appear twice. In each pair every column is identical except `received_at` (minutes later): the same event delivered twice. No other raw table has duplicates.
- **Why it matters:** Candidate finding. Every event-based number (product usage, active users, Product dashboard) may be inflated unless a later layer removes the copies.
- **Evidence:** `sql/qa/07_uniqueness.sql` (main check, Checks 1 and 3), table `audit_qa.chk_uniqueness`.
- **Next action:** Part B: check whether `stg_app_events` removes the duplicates.

### 2026-11-30 | Trust & Quality | Decision | Key for ref_plans
- **What:** The first check flagged 2 duplicate `plan_id`s. Diagnosis showed a price history (`valid_from` / `valid_to`, price change on 2026-03-01), not duplicates. Key corrected to `plan_id` + `valid_from`; check re-run: PASS.
- **Why it matters:** A FAIL can come from a wrong test, not wrong data. Anyone using this table must pick the price valid on the date (the table is currently read by nothing).
- **Evidence:** `sql/qa/07_uniqueness.sql` (Check 2, corrected key).
- **Next action:** None for now.

### 2026-11-30 | Trust & Quality | Observation | Duplicate events reach staging
- **What:** Uniqueness check on the 8 staging tables (keys from `inv_columns`; the CRM key is `company_id` in staging, a normal rename of `hs_object_id`). 7 pass. `stg_app_events` fails with the same 7,127 duplicates as raw: staging does not remove them.
- **Why it matters:** Candidate finding gets stronger. Every table built from `stg_app_events` inherits the duplicates: `int_daily_active_users`, `mart_customer_360`, `mart_product_usage_monthly` (Product dashboard).
- **Evidence:** `sql/qa/08_uniqueness_staging.sql`, table `audit_qa.chk_uniqueness` (dataset = staging).
- **Next action:** Standard 3: measure how much the duplicates change monthly active users and usage numbers.

### 2026-11-30 | Trust & Quality | Observation | 300 invoices lost raw to staging
- **What:** `raw_billing_invoices` has 6,832 rows, `stg_invoices` 6,532: 300 invoices do not reach staging. All other raw → staging links match.
- **Why it matters:** Invoices feed every revenue number. Either an intended filter (must be documented) or lost revenue (candidate finding).
- **Evidence:** Row counts in `audit_qa.chk_uniqueness`, joined through `audit_qa.inv_lineage`.
- **Next action:** Part B: list the 300 missing invoices, find what they have in common, read the staging SQL.

### 2026-12-01 | Trust & Quality | Observation | Invoice filter explained
- **What:** The 300 invoices missing in staging are exactly all void (170) and uncollectible (130) invoices. No void or uncollectible invoice reaches staging; all paid (6,486) and open (46) do. Totals close: 300 + 6,532 = 6,832.
- **Why it matters:** The raw → staging gap is a clean status filter, not lost data. It matches a sensible revenue rule, but it must be intended and documented.
- **Evidence:** `sql/qa/09_chain_invoices.sql` (Checks 1–3).
- **Next action:** Read the staging SQL and the previous freelancer's README: is the filter deliberate and written down?

### 2026-12-01 | Trust & Quality | Observation | Invoice filter not documented
- **What:** `stg_invoices` keeps only `status in ('paid', 'open')` (last line of the SQL). Not documented in the materials received (SQL comments, repository README). Written as an include-list, so any new status would also be dropped silently.
- **Why it matters:** The data is correct, but the rule lives only in the code. Candidate finding for Standard 2 (Documentation). Suggested fix: "Add a comment to stg_invoices explaining why only paid and open invoices are kept, and add a test that flags any new invoice status, so it can't disappear silently."
- **Evidence:** `client_repo/models/staging/stg_invoices.sql`, `client_repo/README.md` (materials received at kickoff).
- **Next action:** Standard 2: check BigQuery table descriptions; ask the client whether the rule is documented elsewhere.

### 2026-12-01 | Trust & Quality | Question | Churn dashboard reads a missing table
- **What:** The previous freelancer's README lists 4 dashboards; the client brief lists 3. The extra one, "Churn dashboard", reads `mart_churn_monthly`, which does not exist in the four datasets (no table with "churn" in `audit_qa.inv_tables`).
- **Why it matters:** Either the README is outdated, or a dashboard is broken. Churned customers (#5) and churn rate (#6) are key metrics: it is unclear where they are shown today.
- **Evidence:** `client_repo/README.md`, quick look on `audit_qa.inv_tables` (no rows).
- **Next action:** Ask the client: does the Churn dashboard still exist, and where do they see churn? Standard 3: find where churn is calculated.

### 2026-12-03 | Trust & Quality | Observation | Invoice amounts and dates intact raw to staging
- **What:** For the 6,532 invoices in staging, amounts match raw in all three currencies after the cents conversion (difference 0.00 in EUR, GBP, USD), and every period start and end date in raw is still filled in staging.
- **Why it matters:** The raw → staging link is complete: row counts match for all 8 tables, the only gap is the explained status filter, and invoice values arrive unchanged.
- **Evidence:** `sql/qa/09_chain_invoices.sql` (Check 4).
- **Next action:** Part B, link 2: staging → intermediate.

### 2026-12-03 | Trust & Quality | Observation | Missing exchange rates convert at 1
- **What:** In `int_invoices_eur`, 1,905 invoices have no exchange rate (EUR 1,146, GBP 309, USD 450). When no rate is found, `amount_eur` = the original amount (rate treated as 1). Correct for EUR; wrong for GBP and USD. Estimated error at average rates: GBP −€19,479 (too low), USD +€22,447 (too high); net about +€3,000, gross about €42,000.
- **Why it matters:** Candidate finding. Euro revenue is wrong for 759 invoices, and the errors partly cancel in the total, which hides them. Both Finance and Board numbers read this table. The README TODO "currency conversion for USD" suggests the conversion was known to be unfinished.
- **Evidence:** `sql/qa/10_chain_invoices_eur.sql` (Checks 1–4). Estimate uses each currency's average known rate.
- **Next action:** Find why rates are missing: which dates have no rate in `ref_fx_rates`?

### 2026-12-03 | Trust & Quality | Observation | Missing rates: weekends, plus 30 weekdays
- **What:** All 1,875 invoices dated Saturday or Sunday have no exchange rate: the rates table has business days only, and the lookup uses the exact invoice date. A further 30 weekday invoices also have no rate: a second cause, not yet found.
- **Why it matters:** Explains most of the conversion error. Suggested fix: "For dates without a rate (weekends), use the last available rate before the invoice date, following the accounting team's rule. Never fall back to 1; add a test that fails when a non-euro invoice has no rate."
- **Evidence:** `sql/qa/10_chain_invoices_eur.sql` (Check 5).
- **Next action:** List the 30 weekday invoices without a rate: which dates and currencies? Ask the client which rate their accountant uses for weekends.

### 2026-12-03 | Trust & Quality | Observation | GBP rates missing 8-26 June 2026
- **What:** The 30 weekday invoices without a rate are all GBP, dated 8-26 June 2026. In that period `ref_fx_rates` has 15 days of EUR and 15 of USD rates, but none for GBP: the gap is in the rates table, not in the lookup.
- **Why it matters:** Second cause of the conversion error. The data shows what is missing, not why (rates provider, loading tool or a manual file).
- **Evidence:** `sql/qa/10_chain_invoices_eur.sql` (Checks 6 and 7).
- **Next action:** Ask the client why GBP rates stopped for three weeks and whether anyone noticed. Suggested fix adds: a check that every currency has a rate for every business day.

### 2026-12-05 | Trust & Quality | Observation | Customer fan-out from shared CRM domains
- **What:** `int_customer_crm` has 2,077 rows for 2,000 customers: 77 extra rows. The join matches customers to CRM companies on `email_domain` = `domain`. 82 CRM domains belong to two companies each (164 companies); 77 billing customers use one of them, so each gets two rows.
- **Why it matters:** Candidate finding. The table feeds the Board pack and `mart_customer_360`: any revenue or customer count through it may double-count these 77 customers. Suggested fix: "Match customers to the CRM on a unique key (for example a CRM company ID stored in billing), or decide which company counts for a shared domain; add a uniqueness test on customer_id."
- **Evidence:** `sql/qa/11_uniqueness_intermediate.sql` (main check, Checks 1-3); `client_repo/models/intermediate/int_customer_crm.sql`.
- **Next action:** Link 3: check whether the Board pack's revenue double-counts these customers. Then diagnose the 86 duplicates in `int_mrr_monthly`.

### 2026-12-05 | Trust & Quality | Question | MRR in months with a plan change
- **What:** `int_mrr_monthly` has 86 subscription-months with two rows: the customer upgraded during the month (for example team_m and business_m), and both plans get MRR. Key corrected to `month_start` + `subscription_id` + `plan_id`: no duplicates (10,705 rows, 10,705 keys).
- **Why it matters:** Not a copying error, but a metric definition question: in an upgrade month, MRR currently adds the old plan and the partial upgrade charge. Common SaaS practice counts only the recurring price at month end and treats partial charges as one-time. Finance and Board may follow different rules.
- **Evidence:** `sql/qa/11_uniqueness_intermediate.sql` (Checks 4 and 5).
- **Next action:** Ask the client which MRR rule they want for upgrade months. Standard 3: compare how Finance and Board treat these months.

### 2026-12-06 | Trust & Quality | Observation | Days without events
- **What:** `int_daily_active_users` matches a recount from `stg_app_events` on every day (it counts distinct users, so duplicate events do not affect it). But 10 of 723 calendar days have no events at all: 23-29 Nov 2024 (except the 25th, first week of data) and 20-23 Oct 2026 (four days in a row).
- **Why it matters:** The first group is plausibly real (launch period). The October 2026 gap most likely is missing data: candidate finding affecting monthly active users (#10) and the Product dashboard.
- **Evidence:** `sql/qa/12_chain_dau.sql` (Checks 1 and 2).
- **Next action:** Compare daily event counts around both gaps; ask the client whether the loading tool failed on 20-23 Oct 2026.

### 2026-12-06 | Trust & Quality | Observation | Events missing 20-23 Oct 2026
- **What:** Around the October gap, activity is normal: about 770-830 users and 1,150-1,280 events per day on 15-19 and 24-28 Oct 2026, then zero on 20-23 Oct. The November 2024 gap is real: only 1-2 users per day in the launch week.
- **Why it matters:** Candidate finding: four days of product data are missing. October 2026 event counts are too low, and monthly active users (#10) and the Product dashboard may be understated. The data shows what is missing, not why.
- **Evidence:** `sql/qa/12_chain_dau.sql` (Check 3).
- **Next action:** Ask the client whether the loading tool failed on 20-23 Oct 2026 and whether the source can resend those days. Standard 3: measure the effect on monthly active users.

### 2026-12-06 | Trust & Quality | Observation | Finance vs Board: first comparison
- **What:** Month by month, Board `rev_tot` is higher than Finance `mrr_eur` in 23 of 24 months, by amounts that jump (€277 in Jun 2025, €84,118 in Aug 2025). Board `cust_n` (5-75) does not match Finance paying customers (9-828). November 2026 is a half month (snapshot 15 Nov) and drops in both.
- **Why it matters:** Hypothesis: the marts answer different questions. Finance spreads annual plans as MRR; Board seems to count revenue in the month invoiced, giving spikes. `cust_n` looks like new customers, not paying customers: the unclear names misled the comparison itself (Standard 4). Dashboards show the unfinished month without a warning.
- **Evidence:** `sql/qa/13_chain_marts.sql` (Check 1).
- **Next action:** Read the SQL of `mart_board_kpis_monthly` to confirm what `rev_tot` and `cust_n` mean; compare `cust_cum` with Finance paying customers.

### 2026-12-06 | Trust & Quality | Observation | Board revenue double-counts 77 customers
- **What:** `mart_board_kpis_monthly` joins invoices to `int_customer_crm` but uses none of its columns. The join doubles every invoice of the 77 fan-out customers. Measured: Board revenue minus invoices counted once equals exactly the invoices of those 77 customers in all 24 months (unexplained 0.00). About €157,800 counted twice in total; the largest month is June 2026 (€25,567).
- **Why it matters:** Candidate critical finding (red): an overstated revenue number reaches the board and, in six weeks, the investors. Suggested fix: "Remove the unused join to int_customer_crm from the Board revenue calculation; fix the CRM match as described for int_customer_crm."
- **Evidence:** `sql/qa/13_chain_marts.sql` (Check 2); `client_repo/models/marts/mart_board_kpis_monthly.sql`.
- **Next action:** Confirm the total with a SUM.

### 2026-12-06 | Trust & Quality | Observation | What the Board numbers really measure
- **What:** `rev_tot` = all invoiced amounts (paid and open) by invoice month, so annual plans land in one month; Finance spreads them as MRR. `cust_n` counts subscriptions (not customers) created in the month that are active or trialing today; `cust_cum` is their running total; `arpa_x` = `rev_tot` / `cust_cum`.
- **Why it matters:** Finance and Board answer different questions under similar labels (Standard 3). `cust_n` rewrites history: a subscription that cancels disappears from the month it started, and trials count as customers. The names promise more than the code delivers (Standard 4).
- **Evidence:** `client_repo/models/marts/mart_board_kpis_monthly.sql`; `sql/qa/13_chain_marts.sql` (Check 1).
- **Next action:** Read the Finance SQL (`int_mrr_monthly`, `mart_finance_mrr_monthly`); ask the client what the board should see: MRR or invoiced revenue, and which customer count.

### 2026-12-06 | Trust & Quality | Observation | Same-month plan-change invoices vanish from MRR
- **What:** Spreading invoices into months loses €5,588.91 (invoiced €3,901,756.58, spread €3,896,167.67). The cause: 73 `subscription_update` invoices whose period starts and ends in the same month get an empty month list in `int_mrr_monthly` and produce no rows. Plan-change invoices that cross a month boundary are kept.
- **Why it matters:** Candidate finding. The same kind of charge counts or vanishes depending on the calendar alone, so Finance MRR follows no consistent rule for plan changes. Connects to the open MRR definition question. Suggested fix: "Decide whether plan-change charges belong in MRR; then apply the rule to all of them, and add a check that spread totals equal invoiced totals."
- **Evidence:** `sql/qa/13_chain_marts.sql` (Checks 3 and 4); `client_repo/models/intermediate/int_mrr_monthly.sql`.
- **Next action:** Read `mart_finance_mrr_monthly.sql` (how paying customers are counted).

### 2026-12-07 | Trust & Quality | Observation | Finance MRR depends on the run date
- **What:** `mart_finance_mrr_monthly` keeps months up to `current_date()`. `int_mrr_monthly` already holds annual plans spread into future months: Dec 2026 €83,581 falling to Oct 2027 €2,451, with no monthly plans. November 2026 (€217,700) is a half month (snapshot 15 Nov); October was €336,000.
- **Why it matters:** Candidate finding. The current month always looks incomplete, and if loads stop or the table is rebuilt late, the dashboard shows a false collapse (December: about -75%). Results also change by the day the table is rebuilt. Suggested fix: "Report only completed months (or mark the current month as partial), and base the cut-off on the last loaded data date, not today's date."
- **Evidence:** `sql/qa/13_chain_marts.sql` (Check 5); `client_repo/models/marts/mart_finance_mrr_monthly.sql`.
- **Next action:** Finish link 3 with the remaining marts (Product, customer_360, sales pipeline).

### 2026-12-07 | Trust & Quality | Observation | Product dashboard events include duplicates
- **What:** `mart_product_usage_monthly` counts MAU as distinct users (not affected by duplicates), but counts events with count(*) and countif, with no deduplication. Duplicates are 1.8-2.1% of events every month. October 2026 shows fewer events than September (32,555 vs 34,043) despite steady growth: the four missing days.
- **Why it matters:** Candidate finding (amber): every event number on the Product dashboard is about 2% too high, and October is understated. The steady rate points to a systematic resend at the source. Suggested fix: "Remove duplicate events in staging (keep the first received copy per event_id) and add a uniqueness test on event_id."
- **Evidence:** `sql/qa/14_chain_product.sql`; `client_repo/models/marts/mart_product_usage_monthly.sql`.
- **Next action:** Link 3: `mart_customer_360` and `mart_sales_pipeline` (when the practice run resumes).

### 2026-12-15 | Standard 1 | Setup | Branch and pull-request workflow
- **What:** From link 3 on, each piece of audit work is done on its own branch and merged into `main` through a pull request. First branch: `link-3-customer-360` (link 3: marts compared with the layers they are built from, starting with `mart_customer_360`).
- **Why it matters:** `main` stays the reviewed version the client sees. Each pull request gives a dated record of what changed and why, and is where changes are reviewed before they are merged.
- **Evidence:** Branch `link-3-customer-360` created from `main`; pull request opened for it.
- **Next action:** Write `sql/qa/15_chain_customer_360.sql` on this branch, add its NOTES entry, then merge the pull request when link 3 is complete.

### 2026-12-15 | Standard 1 | Link 3 | mart_customer_360 breaks one row per customer

- **What:** `mart_customer_360` has 2,077 rows for 2,000 customers. The 77 extra rows are not created in the mart. They are inherited from `int_customer_crm`, which joins billing customers to CRM companies on `email_domain`. Some domains appear twice in `stg_crm_companies`, so 77 customers match two company records.
- **Why it matters:** The CS team's main customer table lists 77 customers twice (3.85% of rows). A total LTV built on the mart is overstated by €157,829.33 (4.05%). For 60 of these 77 customers, the two company records name different account owners, so the CS team cannot tell who owns the relationship.
- **Evidence:** `sql/qa/15_chain_customer_360.sql`, parts 1 to 7. Subscriptions were tested and cleared (0 extra rows). Part 5 proves the root cause: 77 affected customers, 77 extra rows. Part 6 finds 60 customers with two different account owners. Part 7 measures the LTV double-count.
- **Next action:** Recommend a fix: one company record per domain in the CRM, or a match on a unique key instead of domain. Then continue link 3 with `mart_sales_pipeline`.

### 2026-12-16 | Standard 1 | Link 3 | mart_sales_pipeline passes all three checks

- **What:** `mart_sales_pipeline` keeps its promise of one row per deal. It joins deals to CRM companies on `company_id`, which is unique in `stg_crm_companies`, so the duplicate company records found in `mart_customer_360` do not affect it.
- **Why it matters:** The sales team can trust this table. Deal counts, company details and pipeline value all match staging, so totals by stage or owner are not inflated or missing deals.
- **Evidence:** `sql/qa/16_chain_sales_pipeline.sql`, parts 1 to 3. Grain: 1,263 rows, 1,263 distinct deals, 1,263 in staging. Completeness: 0 deals without a company, 0 pointing to an unknown company. Value: €5,338,494.00 in both mart and staging.
- **Next action:** None for this mart. Link 3 continues with the three remaining marts: `mart_board_kpis_monthly`, `mart_finance_mrr_monthly` and `mart_product_usage_monthly`. Merge PR #1 only after all five are tested.

### 2026-12-16 | Standard 1 | Link 3 | mart_board_kpis_monthly: revenue inflated, customers miscounted

- **What:** Three problems in the board pack. (1) Revenue: the `rev` CTE joins invoices to `int_customer_crm` before grouping by month, so the 77 duplicated customers have every invoice counted twice. (2) Customers: `cust_n` counts subscriptions with status active **or trialing**, so trials are reported as customers. (3) Months: the mart builds its months from revenue, so a month without invoices drops its new customers.
- **Why it matters:** The board sees revenue 4.05% too high in all 24 months (€157,829.33 in total, e.g. +€25,567 in June 2026). 50 of the 906 "customers" (5.5%) are trials. `arpa_x` combines both errors. One subscription (Nov 2024) is missing, so `cust_cum` ends at 905 instead of 906.
- **Evidence:** `sql/qa/17_chain_board_kpis.sql`, parts 1 to 4. Part 2 proves the revenue cause: extra revenue in the mart equals the invoices of the duplicated customers exactly (€157,829.33 / €157,829.33). This is the same amount as the LTV double-count in `mart_customer_360`: one root cause, two marts.
- **Next action:** Recommend: group invoices by customer before any CRM join (or fix the CRM duplicates at the source); define "customer" explicitly and report trials separately; build months from a calendar, not from revenue. Then continue link 3 with `mart_finance_mrr_monthly`.

### 2026-12-17 | Standard 1 | Link 3 | mart_finance_mrr_monthly: correct logic, stale data

- **What:** The mart is a plain monthly sum of `int_mrr_monthly` with no joins, so its logic matches the source. But its filter keeps months up to "the current month" as of the day it was built, and the table was last built on 19 Nov 2026. December 2026 is therefore missing.
- **Why it matters:** The Finance dashboard has been frozen in November for 28 days with no warning: €83,580.88 of December MRR is not shown. The exclusion of future months (€461,918.97 in 2027) is correct by design.
- **Evidence:** `sql/qa/18_chain_finance_mrr.sql`, parts 1 to 3. Source total €3,896,167.67 vs mart €3,350,667.82; the gap of €545,499.85 equals future months (€461,918.97) plus December 2026 (€83,580.88) exactly. BigQuery's own metadata confirms the build date: 2026-11-19 22:42 UTC; latest month in the mart: 2026-11-01.
- **Next action:** Recommend rebuilding the mart on a schedule (at least daily) and showing a "data as of" date on the Finance dashboard. Then continue link 3 with `mart_product_usage_monthly`.
- **Update (part 4):** All 5 marts were built in one run on 2026-11-19 between 22:42:22 and 22:42:28 UTC and never rebuilt. Staleness affects the whole reporting layer, not only Finance.

### 2026-12-17 | Standard 1 | Link 3 | mart_product_usage_monthly: events counted twice

- **What:** `stg_app_events` does not keep its promise of one row per event: 370,206 rows but only 363,079 unique `event_id`s. The 7,127 duplicates (1.96%) are spread evenly across all six event types (1.85% to 2.05%), and the mart counts every row with `count(*)` / `countif`.
- **Why it matters:** The product dashboard overstates usage by about 2%: meetings recorded +1,430, summaries +1,487, shares +608, total events +7,127. MAU is not affected, because it counts distinct users. The even spread points to the event delivery (retries or reloads), not to one broken feature.
- **Evidence:** `sql/qa/19_chain_product_usage.sql`, parts 1 to 3. Mart `events_total` = 370,206 = staging rows; unique events = 363,079.
- **Next action:** Recommend deduplicating on `event_id` in staging (one fix, every mart above it clean) and adding a uniqueness test on the key of every staging table. Link 3 is complete for all 5 marts: update the PR #1 description and merge.

### 2026-12-19 | Standard 1 | Part A | Completeness: required columns are filled

- **What:** Checked 35 required columns in the 8 staging tables for empty values (NULL or blank). Required = a key metric, a join or a date filter depends on it. First run: 2 FAIL, `current_period_start` and `current_period_end` in `stg_subscriptions` (1,144 of 2,000 empty). Diagnosis: the empties are exactly the canceled (1,094) and trialing (50) subscriptions, and raw shows the same split, so nothing was lost. Empty by design: these columns are required for active subscriptions only. After refining the rule: 35 of 35 PASS.
- **Why it matters:** The revenue and customer numbers are not distorted by missing values. The FAIL shows why every FAIL is diagnosed first: reported as-is, it would have claimed 57% of subscription data was incomplete.
- **Evidence:** `sql/qa/20_completeness_staging.sql` (with both diagnosis queries), table `audit_qa.chk_completeness`.
- **Next action:** Part A, validity: values outside the allowed list or range.

### 2026-12-19 | Standard 1 | Part A | Validity: values follow the rules

- **What:** Part 1: listed every value of 12 fixed-list columns (statuses, currencies, deal stages, refund reasons, event names). 41 values, all valid: no spelling variants, no odd values, no nulls. Billing values match Stripe's documented codes. Part 2: smallest and largest value of key amounts, counts and dates. All amounts and counts positive; all dates between Nov 2024 and the build date. `period_end` up to Nov 2027 is valid (annual invoices cover the coming year).
- **Why it matters:** Reports group and filter on these values. One variant spelling (`paid` vs `Paid`) would split a total without any error. None found.
- **Evidence:** `sql/qa/21_validity_staging.sql`, parts 1 and 2, results in the file.
- **Next action:** Part A, consistency: orphan rows, and check that no refund is larger than its own invoice.

### 2026-12-19 | Standard 1 | Part A | Consistency: tables agree with each other

- **What:** Part 1: counted orphan rows on 9 links (invoices to customers, subscriptions and plans; subscriptions to customers and plans; refunds to invoices; app users to customers; events to users; deals to companies). 0 orphans on all 9; child rows equal each table's row count, so no join fan-out (parent keys reduced to distinct values). Part 2: checked the 156 refunds against their own invoices: 0 larger than the invoice, 0 in another currency, 0 dated before the invoice.
- **Why it matters:** No revenue, customer or usage row is lost or unattributed when tables are joined. The 300 invoices removed between raw and staging (query 09) leave no refund orphaned. The validity lead (largest refund close to largest invoice) is closed with proof.
- **Evidence:** `sql/qa/22_consistency_staging.sql`, parts 1 and 2, results in the file.
- **Next action:** Part A, timeliness: latest date in every table compared with today.

### 2026-12-19 | Standard 1 | Part A | Timeliness: staging loaded once, 2 refunds dated after the load

- **What:** Newest records in 7 of 8 staging tables are from 11-15 Nov 2026. All 8 tables were built on 2026-11-19 at 22:42 UTC, in the same run as the marts: data was 4-8 days old at load and is 34-38 days behind today. `stg_refunds` holds 2 refunds dated after the load: `re_000152` (23 Nov, 122.70) and `re_000067` (1 Dec, 168.81), EUR 291.51 in total. Raw has the same dates.
- **Why it matters:** In this practice setup the warehouse was loaded once on purpose, so the staleness comes from the setup; at a real client, no new data since the load date would be a finding. The two refunds are a candidate finding: a table cannot hold refunds dated after it was loaded, so the source sent wrong or future dates. Small amount, but refunds feed net revenue.
- **Evidence:** `sql/qa/23_timeliness_staging.sql`, parts 1 to 4. Query 21 did not include refund dates; part 3 closes that gap.
- **Next action:** Ask the client why the billing export holds refunds dated after the export. Part A, accuracy: compare a sample of records with the source files.

### 2026-12-19 | Standard 1 | Part A | Accuracy: sample matches the source file

- **What:** Took a random but reproducible sample of 5 invoices from `stg_invoices` (sorted by `FARM_FINGERPRINT(invoice_id)`) and compared `customer_id`, `invoice_date`, `amount`, `currency` and `status` with the source file `raw/raw_billing_invoices` in sample_client_package1. 25 of 25 values match. The file was opened read-only and closed without saving.
- **Why it matters:** All other checks compare the warehouse with itself; this is the only one that looks outside it. Values arrived from the source unchanged. Limit: 5 records prove the sample, not every row (row counts for all tables were matched in query 06).
- **Evidence:** `sql/qa/24_accuracy_sample.sql`, result in the file.
- **Next action:** Part A complete. Part B: compare raw with staging for the 6 tables not yet chained (app_users, customers, refunds, subscriptions, crm_companies, crm_deals).

### 2026-12-21 | Standard 1 | Part B | Raw to staging, 6 remaining tables: clean

- **What:** Compared raw with staging for app_users, customers, refunds, subscriptions, crm_companies and crm_deals. Part 1: rows and unique keys match on all 6. Part 2: the same IDs on both sides (0 missing, 0 added). Part 3: 28 report columns compared value by value; 26 match exactly. Part 4: the two differences are deliberate cleaning: emails lowercased (226 of 2,000) and refund amounts converted from cents to euros (156 of 156); each rule explains 100% of its rows.
- **Why it matters:** Nothing is lost, added or changed by mistake between raw and staging for these tables, so problems found in the marts come from later layers. With queries 09-14 (invoices, events), every raw table is now chained to staging.
- **Evidence:** `sql/qa/25_chain_raw_to_staging.sql`, parts 1 to 4, results in the file.
- **Next action:** Standard 2 should check whether the two cleaning rules are documented. Next in Standard 1: Part C (column types, empty or constant columns, rebuild schedule) and the results table in audit_qa.
