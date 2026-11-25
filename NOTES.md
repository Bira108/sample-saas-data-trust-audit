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
