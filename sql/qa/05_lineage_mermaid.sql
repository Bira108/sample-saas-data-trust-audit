line
flowchart LR
  subgraph raw
    raw_app_events
    raw_app_users
    raw_billing_customers
    raw_billing_invoices
    raw_billing_refunds
    raw_billing_subscriptions
    raw_crm_companies
    raw_crm_deals
    ref_fx_rates
    ref_plans
  end
  subgraph staging
    stg_app_events
    stg_app_users
    stg_crm_companies
    stg_crm_deals
    stg_customers
    stg_invoices
    stg_refunds
    stg_subscriptions
  end
  subgraph intermediate
    int_customer_crm
    int_daily_active_users
    int_invoices_eur
    int_mrr_monthly
  end
  subgraph marts
    mart_board_kpis_monthly
    mart_customer_360
    mart_finance_mrr_monthly
    mart_product_usage_monthly
    mart_sales_pipeline
  end
  subgraph dashboards
    Board_pack[Board pack]
    Finance_dashboard[Finance dashboard]
    Product_dashboard[Product dashboard]
  end
  stg_crm_companies --> int_customer_crm
  stg_customers --> int_customer_crm
  stg_app_events --> int_daily_active_users
  ref_fx_rates --> int_invoices_eur
  stg_invoices --> int_invoices_eur
  int_invoices_eur --> int_mrr_monthly
  int_customer_crm --> mart_board_kpis_monthly
  int_invoices_eur --> mart_board_kpis_monthly
  stg_subscriptions --> mart_board_kpis_monthly
  int_customer_crm --> mart_customer_360
  int_invoices_eur --> mart_customer_360
  stg_app_events --> mart_customer_360
  stg_app_users --> mart_customer_360
  stg_subscriptions --> mart_customer_360
  int_mrr_monthly --> mart_finance_mrr_monthly
  stg_app_events --> mart_product_usage_monthly
  stg_crm_companies --> mart_sales_pipeline
  stg_crm_deals --> mart_sales_pipeline
  raw_app_events --> stg_app_events
  raw_app_users --> stg_app_users
  raw_crm_companies --> stg_crm_companies
  raw_crm_deals --> stg_crm_deals
  raw_billing_customers --> stg_customers
  raw_billing_invoices --> stg_invoices
  raw_billing_refunds --> stg_refunds
  raw_billing_subscriptions --> stg_subscriptions
  mart_board_kpis_monthly --> Board_pack
  mart_finance_mrr_monthly --> Finance_dashboard
  mart_product_usage_monthly --> Product_dashboard
