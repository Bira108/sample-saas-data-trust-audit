# Client brief: SampleSaaS GmbH (fictional sample client)

All names, numbers and data in this sample are invented. Any resemblance to a real company is accidental.

## The company
- Berlin, 40 people, Series A
- Sells an AI meeting-notes tool to small businesses
- Monthly and annual plans, priced per seat (Starter, Team, Business)
- Customers pay in EUR, USD and GBP
- Billing since November 2024; data snapshot taken on 15 Nov 2026

## Why they called you (in their words)
"Our finance dashboard and our board pack show different monthly revenue, and our Series B investors start due diligence in six weeks. The freelancer who built our data setup left in the summer. We don't know which number is right, or what else is wrong."

## Their 10 key metrics (as the CEO named them at kickoff)
1. MRR
2. ARR
3. Paying customers
4. New customers per month
5. Churned customers per month
6. Monthly churn rate
7. ARPA (average revenue per account)
8. Net revenue (after refunds)
9. Trial-to-paid conversion rate
10. Monthly active users

## Data sources
- Billing system (Stripe-like): customers, subscriptions, invoices, refunds
- CRM (HubSpot-like): companies, deals
- Product app: users, activity events
- Reference files: plan price list, daily exchange rates
- Loaded into BigQuery by a loading tool every night

## What you receive at kickoff
- Read access to the BigQuery project (datasets raw, staging, intermediate, marts)
- One empty dataset, audit_qa, for your results
- The previous freelancer's repository (README and SQL)
- An export of who has access to what (access_export.csv)

## Dashboards (described by the client)
- Finance dashboard: reads marts.mart_finance_mrr_monthly
- Board pack: reads marts.mart_board_kpis_monthly
- Product dashboard: reads marts.mart_product_usage_monthly
