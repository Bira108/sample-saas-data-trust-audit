# Lineage: SampleSaaS GmbH

Built from BigQuery query history (`sql/qa/04_lineage.sql`). Dashboards from the client brief, not verified in a BI tool.

```mermaid
flowchart LR
  subgraph RAW[raw]
    raw_billing_customers
    raw_billing_subscriptions
    raw_billing_invoices
    raw_billing_refunds
    raw_crm_companies
    raw_crm_deals
    raw_app_users
    raw_app_events
    ref_plans
    ref_fx_rates
  end
  subgraph STG[staging]
    stg_customers
    stg_subscriptions
    stg_invoices
    stg_refunds
    stg_crm_companies
    stg_crm_deals
    stg_app_users
    stg_app_events
  end
  subgraph INT[intermediate]
    int_customer_crm
    int_invoices_eur
    int_mrr_monthly
    int_daily_active_users
  end
  subgraph MART[marts]
    mart_finance_mrr_monthly
    mart_board_kpis_monthly
    mart_product_usage_monthly
    mart_customer_360
    mart_sales_pipeline
  end
  subgraph DASH[dashboards]
    D1[Finance dashboard]
    D2[Board pack]
    D3[Product dashboard]
  end

  raw_billing_customers --> stg_customers
  raw_billing_subscriptions --> stg_subscriptions
  raw_billing_invoices --> stg_invoices
  raw_billing_refunds --> stg_refunds
  raw_crm_companies --> stg_crm_companies
  raw_crm_deals --> stg_crm_deals
  raw_app_users --> stg_app_users
  raw_app_events --> stg_app_events

  stg_crm_companies --> int_customer_crm
  stg_customers --> int_customer_crm
  stg_app_events --> int_daily_active_users
  ref_fx_rates --> int_invoices_eur
  stg_invoices --> int_invoices_eur
  int_invoices_eur --> int_mrr_monthly

  int_mrr_monthly --> mart_finance_mrr_monthly
  int_invoices_eur --> mart_board_kpis_monthly
  int_customer_crm --> mart_board_kpis_monthly
  stg_subscriptions --> mart_board_kpis_monthly
  stg_app_users --> mart_customer_360
  int_customer_crm --> mart_customer_360
  int_invoices_eur --> mart_customer_360
  stg_app_events --> mart_customer_360
  stg_subscriptions --> mart_customer_360
  stg_app_events --> mart_product_usage_monthly
  stg_crm_companies --> mart_sales_pipeline
  stg_crm_deals --> mart_sales_pipeline

  mart_finance_mrr_monthly --> D1
  mart_board_kpis_monthly --> D2
  mart_product_usage_monthly --> D3
```
