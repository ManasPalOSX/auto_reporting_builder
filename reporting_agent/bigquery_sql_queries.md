# BigQuery SQL Queries for Campaign Analytics Agent

## 1. High ROI Campaign Discovery
```sql
-- Find campaigns with ROI > 2x (ROAS > 2) in last 30 days
WITH campaign_metrics AS (
  SELECT 
    cpf.campaign_id,
    cpf.client_id,
    c.name as client_name,
    SUM(cpf.conversion_value) as total_revenue,
    SUM(cpf.cost_usd) as total_cost,
    SAFE_DIVIDE(SUM(cpf.conversion_value), SUM(cpf.cost_usd)) as roas,
    SAFE_DIVIDE(SUM(cpf.conversion_value) - SUM(cpf.cost_usd), SUM(cpf.cost_usd)) * 100 as roi_percentage,
    SUM(cpf.conversions) as total_conversions
  FROM `osmos-ops.reporting.campaign_performance_facts` cpf
  INNER JOIN `osmos-ops.reporting.clients` c ON cpf.client_id = c.client_id
  WHERE c.agency_id = '444'
    AND cpf.date >= DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY)
    AND cpf.cost_usd > 0
    AND cpf.conversion_value > 0
  GROUP BY cpf.campaign_id, cpf.client_id, c.name
  HAVING roas >= 2
)
SELECT * FROM campaign_metrics
ORDER BY roas DESC
LIMIT 20;
```

## 2. Budget Exhaustion Alert
```sql
-- Find campaigns approaching budget limits
WITH campaign_spend AS (
  SELECT 
    mc.marketing_campaign_id,
    mc.marketing_campaign_name,
    mc.client_id,
    c.name as client_name,
    mc.spend_cap as total_budget,
    mc.daily_budget,
    SUM(cpf.cost_usd) as total_spent,
    SAFE_DIVIDE(SUM(cpf.cost_usd), mc.spend_cap) * 100 as budget_utilization_pct,
    mc.spend_cap - SUM(cpf.cost_usd) as remaining_budget,
    AVG(cpf.cost_usd) as avg_daily_spend,
    SAFE_DIVIDE(mc.spend_cap - SUM(cpf.cost_usd), AVG(cpf.cost_usd)) as days_remaining
  FROM `osmos-ops.reporting.marketing_campaign_dimensions` mc
  INNER JOIN `osmos-ops.reporting.campaign_performance_facts` cpf 
    ON mc.marketing_campaign_id = cpf.campaign_id 
    AND mc.client_id = cpf.client_id
  INNER JOIN `osmos-ops.reporting.clients` c 
    ON mc.client_id = c.client_id
  WHERE c.agency_id = '444'
    AND mc.date = CURRENT_DATE()
    AND mc.status = 'ACTIVE'
    AND cpf.date >= DATE_SUB(CURRENT_DATE(), INTERVAL 7 DAY)
  GROUP BY mc.marketing_campaign_id, mc.marketing_campaign_name, 
           mc.client_id, c.name, mc.spend_cap, mc.daily_budget
  HAVING budget_utilization_pct > 80
)
SELECT * FROM campaign_spend
ORDER BY budget_utilization_pct DESC;
```

## 3. Cross-Platform Performance Comparison
```sql
-- Compare performance across different vendors
SELECT 
  cpf.vendor,
  COUNT(DISTINCT cpf.campaign_id) as campaign_count,
  SUM(cpf.cost_usd) as total_spend,
  SUM(cpf.impressions) as total_impressions,
  SUM(cpf.clicks) as total_clicks,
  SAFE_DIVIDE(SUM(cpf.clicks), SUM(cpf.impressions)) * 100 as avg_ctr,
  SAFE_DIVIDE(SUM(cpf.cost_usd), SUM(cpf.clicks)) as avg_cpc,
  SAFE_DIVIDE(SUM(cpf.conversion_value), SUM(cpf.cost_usd)) as avg_roas,
  SUM(cpf.conversions) as total_conversions
FROM `osmos-ops.reporting.campaign_performance_facts` cpf
INNER JOIN `osmos-ops.reporting.clients` c ON cpf.client_id = c.client_id
WHERE c.agency_id = '444'
  AND cpf.date >= DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY)
  AND cpf.vendor IN ('google', 'facebook', 'amazon')
GROUP BY cpf.vendor
ORDER BY total_spend DESC;
```

## 4. Top Pareto Merchants by Revenue
```sql
-- Find top 5 Pareto merchants
SELECT 
  mmd.merchant_id,
  mmd.merchant_name,
  c.name as client_name,
  mmd.quality_score,
  mmd.total_spend,
  mmd.program_revenue_last_30_days_usd as revenue_30d,
  COUNT(DISTINCT cpf.campaign_id) as active_campaigns,
  CASE 
    WHEN mmd.is_seller_pareto = true THEN 'Top Performer ⭐'
    ELSE 'Regular'
  END as merchant_tier
FROM `osmos-ops.reporting.monetize_merchant_dimensions` mmd
INNER JOIN `osmos-ops.reporting.clients` c 
  ON mmd.client_id = c.client_id AND mmd.agency_id = c.agency_id
LEFT JOIN `osmos-ops.reporting.campaign_performance_facts` cpf
  ON c.client_id = cpf.client_id 
  AND cpf.date >= DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY)
WHERE mmd.agency_id = '444'
  AND mmd.is_seller_pareto = true
  AND mmd.merchant_status = 'ACTIVE'
GROUP BY mmd.merchant_id, mmd.merchant_name, c.name, 
         mmd.quality_score, mmd.total_spend, 
         mmd.program_revenue_last_30_days_usd, mmd.is_seller_pareto
ORDER BY revenue_30d DESC
LIMIT 5;
```

## 5. Week-over-Week Campaign Trend Analysis
```sql
-- Compare this week vs last week performance
WITH weekly_metrics AS (
  SELECT 
    CASE 
      WHEN cpf.date >= DATE_SUB(CURRENT_DATE(), INTERVAL 7 DAY) THEN 'This Week'
      ELSE 'Last Week'
    END as week_period,
    COUNT(DISTINCT cpf.campaign_id) as active_campaigns,
    SUM(cpf.cost_usd) as total_spend,
    SUM(cpf.conversion_value) as total_revenue,
    SAFE_DIVIDE(SUM(cpf.conversion_value), SUM(cpf.cost_usd)) as roas,
    SUM(cpf.conversions) as total_conversions
  FROM `osmos-ops.reporting.campaign_performance_facts` cpf
  INNER JOIN `osmos-ops.reporting.clients` c ON cpf.client_id = c.client_id
  WHERE c.agency_id = '444'
    AND cpf.date >= DATE_SUB(CURRENT_DATE(), INTERVAL 14 DAY)
  GROUP BY week_period
)
SELECT * FROM weekly_metrics
ORDER BY week_period DESC;
```

## 6. Best Conversion Rate Campaigns
```sql
-- Find campaigns with best conversion rates
WITH campaign_conversion AS (
  SELECT 
    cpf.campaign_id,
    mc.marketing_campaign_name,
    c.name as client_name,
    SUM(cpf.clicks) as total_clicks,
    SUM(cpf.conversions) as total_conversions,
    SAFE_DIVIDE(SUM(cpf.conversions), SUM(cpf.clicks)) * 100 as conversion_rate,
    SAFE_DIVIDE(SUM(cpf.cost_usd), SUM(cpf.conversions)) as cost_per_conversion
  FROM `osmos-ops.reporting.campaign_performance_facts` cpf
  INNER JOIN `osmos-ops.reporting.clients` c ON cpf.client_id = c.client_id
  LEFT JOIN `osmos-ops.reporting.marketing_campaign_dimensions` mc
    ON cpf.campaign_id = mc.marketing_campaign_id 
    AND cpf.client_id = mc.client_id
    AND mc.date = CURRENT_DATE()
  WHERE c.agency_id = '444'
    AND cpf.date >= DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY)
    AND cpf.clicks > 100  -- Minimum clicks for statistical significance
  GROUP BY cpf.campaign_id, mc.marketing_campaign_name, c.name
  HAVING conversion_rate > 5  -- Above average conversion rates
)
SELECT * FROM campaign_conversion
ORDER BY conversion_rate DESC
LIMIT 10;
```

## 7. Exhausted Client Accounts
```sql
-- Find exhausted and low-balance client accounts
SELECT 
  c.client_id,
  c.name as client_name,
  c.persona as client_tier,
  c.status,
  c.client_status_on_ui,
  c.total_spend_amount_usd,
  c.remaining_budget_amount_usd,
  COUNT(DISTINCT mc.marketing_campaign_id) as active_campaigns,
  MAX(cpf.date) as last_active_date,
  CASE 
    WHEN c.remaining_budget_amount_usd <= 0 THEN 'Immediate Action Required'
    WHEN c.remaining_budget_amount_usd < 1000 THEN 'Low Balance Warning'
    ELSE 'OK'
  END as urgency_level
FROM `osmos-ops.reporting.clients` c
LEFT JOIN `osmos-ops.reporting.marketing_campaign_dimensions` mc
  ON c.client_id = mc.client_id
  AND mc.date = CURRENT_DATE()
  AND mc.status = 'ACTIVE'
LEFT JOIN `osmos-ops.reporting.campaign_performance_facts` cpf
  ON c.client_id = cpf.client_id
  AND cpf.date >= DATE_SUB(CURRENT_DATE(), INTERVAL 7 DAY)
WHERE c.agency_id = '444'
  AND (c.client_status_on_ui = 'EXHAUSTED' OR c.remaining_budget_amount_usd < 1000)
GROUP BY c.client_id, c.name, c.persona, c.status, 
         c.client_status_on_ui, c.total_spend_amount_usd, 
         c.remaining_budget_amount_usd
ORDER BY c.remaining_budget_amount_usd ASC;
```

## 8. Performance by Hour of Day
```sql
-- Analyze performance by hour of day
SELECT 
  EXTRACT(HOUR FROM rccpf.date_hour) as hour_of_day,
  COUNT(DISTINCT rccpf.campaign_id) as active_campaigns,
  SUM(rccpf.impressions) as total_impressions,
  SUM(rccpf.clicks) as total_clicks,
  SAFE_DIVIDE(SUM(rccpf.clicks), SUM(rccpf.impressions)) * 100 as ctr,
  SAFE_DIVIDE(SUM(rccpf.cost_usd), SUM(rccpf.clicks)) as avg_cpc,
  SAFE_DIVIDE(SUM(cpf.conversions), SUM(rccpf.clicks)) * 100 as conversion_rate
FROM `osmos-ops.reporting.realtime_client_campaign_performance_facts` rccpf
INNER JOIN `osmos-ops.reporting.clients` c ON rccpf.client_id = c.client_id
LEFT JOIN `osmos-ops.reporting.campaign_performance_facts` cpf
  ON rccpf.campaign_id = cpf.campaign_id 
  AND rccpf.client_id = cpf.client_id
  AND DATE(rccpf.date_hour) = cpf.date
WHERE c.agency_id = '444'
  AND rccpf.date_hour >= DATETIME_SUB(CURRENT_DATETIME(), INTERVAL 7 DAY)
GROUP BY hour_of_day
ORDER BY hour_of_day;
```

## 9. Lowest Cost Per Acquisition Campaigns
```sql
-- Find most efficient campaigns by CPA
WITH campaign_efficiency AS (
  SELECT 
    cpf.campaign_id,
    mc.marketing_campaign_name,
    c.name as client_name,
    SUM(cpf.cost_usd) as total_cost,
    SUM(cpf.conversions) as total_conversions,
    SAFE_DIVIDE(SUM(cpf.cost_usd), SUM(cpf.conversions)) as cpa,
    SAFE_DIVIDE(SUM(cpf.conversion_value), SUM(cpf.cost_usd)) as roas
  FROM `osmos-ops.reporting.campaign_performance_facts` cpf
  INNER JOIN `osmos-ops.reporting.clients` c ON cpf.client_id = c.client_id
  LEFT JOIN `osmos-ops.reporting.marketing_campaign_dimensions` mc
    ON cpf.campaign_id = mc.marketing_campaign_id 
    AND cpf.client_id = mc.client_id
    AND mc.date = CURRENT_DATE()
  WHERE c.agency_id = '444'
    AND cpf.date >= DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY)
    AND cpf.conversions > 10  -- Minimum conversions for relevance
  GROUP BY cpf.campaign_id, mc.marketing_campaign_name, c.name
  HAVING cpa > 0
)
SELECT * FROM campaign_efficiency
ORDER BY cpa ASC
LIMIT 10;
```

## 10. Monthly Budget Forecast
```sql
-- Project monthly spend based on current pace
WITH daily_spend AS (
  SELECT 
    DATE(cpf.date) as spend_date,
    SUM(cpf.cost_usd) as daily_cost
  FROM `osmos-ops.reporting.campaign_performance_facts` cpf
  INNER JOIN `osmos-ops.reporting.clients` c ON cpf.client_id = c.client_id
  WHERE c.agency_id = '444'
    AND cpf.date >= DATE_TRUNC(CURRENT_DATE(), MONTH)
  GROUP BY spend_date
),
budget_projection AS (
  SELECT 
    COUNT(DISTINCT spend_date) as days_elapsed,
    DATE_DIFF(LAST_DAY(CURRENT_DATE()), DATE_TRUNC(CURRENT_DATE(), MONTH), DAY) + 1 as total_month_days,
    SUM(daily_cost) as spent_to_date,
    AVG(daily_cost) as avg_daily_spend,
    AVG(daily_cost) * (DATE_DIFF(LAST_DAY(CURRENT_DATE()), DATE_TRUNC(CURRENT_DATE(), MONTH), DAY) + 1) as projected_monthly_spend
  FROM daily_spend
)
SELECT 
  *,
  1200000 as monthly_budget,  -- Example budget
  projected_monthly_spend - 1200000 as projected_overage,
  SAFE_DIVIDE(projected_monthly_spend - 1200000, 1200000) * 100 as overage_percentage
FROM budget_projection;
```

## 11. Smart Shopping vs Performance Max Comparison
```sql
-- Compare campaign types performance
SELECT 
  ctd.objective_type as campaign_type,
  COUNT(DISTINCT cpf.campaign_id) as campaign_count,
  SUM(cpf.cost_usd) as total_spend,
  SUM(cpf.conversion_value) as total_revenue,
  SAFE_DIVIDE(SUM(cpf.conversion_value), SUM(cpf.cost_usd)) as avg_roas,
  SAFE_DIVIDE(SUM(cpf.conversions), SUM(cpf.clicks)) * 100 as avg_conversion_rate,
  SAFE_DIVIDE(SUM(cpf.cost_usd), SUM(cpf.clicks)) as avg_cpc
FROM `osmos-ops.reporting.campaign_performance_facts` cpf
INNER JOIN `osmos-ops.reporting.clients` c ON cpf.client_id = c.client_id
INNER JOIN `osmos-ops.reporting.campaign_tagging_data` ctd
  ON cpf.campaign_id = ctd.campaign_id
  AND cpf.client_id = ctd.client_id
WHERE c.agency_id = '444'
  AND cpf.date >= DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY)
  AND ctd.objective_type IN ('SMART_SHOPPING', 'PERFORMANCE_MAX')
GROUP BY ctd.objective_type;
```

## 12. Geographic Performance Analysis
```sql
-- Regional performance analysis (using mock geo data as example)
-- Note: This assumes a geo_performance table exists
WITH geo_metrics AS (
  SELECT 
    geo.region,
    geo.state,
    geo.city,
    SUM(cpf.conversion_value) as revenue,
    SUM(cpf.cost_usd) as spend,
    SAFE_DIVIDE(SUM(cpf.conversion_value), SUM(cpf.cost_usd)) as roas,
    SUM(cpf.conversions) as conversions
  FROM `osmos-ops.reporting.campaign_performance_facts` cpf
  INNER JOIN `osmos-ops.reporting.clients` c ON cpf.client_id = c.client_id
  -- This would need a geo dimension table in practice
  LEFT JOIN `osmos-ops.reporting.campaign_geo_dimensions` geo
    ON cpf.campaign_id = geo.campaign_id
    AND cpf.date = geo.date
  WHERE c.agency_id = '444'
    AND cpf.date >= DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY)
  GROUP BY geo.region, geo.state, geo.city
)
SELECT 
  region,
  state,
  MAX(city) as top_city,
  SUM(revenue) as total_revenue,
  SUM(spend) as total_spend,
  AVG(roas) as avg_roas
FROM geo_metrics
GROUP BY region, state
ORDER BY total_revenue DESC
LIMIT 5;
```

## 13. Underperforming Campaign Alert
```sql
-- Find campaigns losing money or with poor ROAS
WITH campaign_performance AS (
  SELECT 
    cpf.campaign_id,
    mc.marketing_campaign_name,
    c.name as client_name,
    SUM(cpf.cost_usd) as total_spend,
    SUM(cpf.conversion_value) as total_revenue,
    SAFE_DIVIDE(SUM(cpf.conversion_value), SUM(cpf.cost_usd)) as roas,
    SUM(cpf.conversion_value) - SUM(cpf.cost_usd) as profit_loss,
    CASE 
      WHEN SAFE_DIVIDE(SUM(cpf.conversion_value), SUM(cpf.cost_usd)) < 1 THEN 'Critical - Negative ROI'
      WHEN SAFE_DIVIDE(SUM(cpf.conversion_value), SUM(cpf.cost_usd)) < 1.5 THEN 'Poor Performance'
      ELSE 'OK'
    END as performance_status
  FROM `osmos-ops.reporting.campaign_performance_facts` cpf
  INNER JOIN `osmos-ops.reporting.clients` c ON cpf.client_id = c.client_id
  LEFT JOIN `osmos-ops.reporting.marketing_campaign_dimensions` mc
    ON cpf.campaign_id = mc.marketing_campaign_id 
    AND cpf.client_id = mc.client_id
    AND mc.date = CURRENT_DATE()
  WHERE c.agency_id = '444'
    AND cpf.date >= DATE_SUB(CURRENT_DATE(), INTERVAL 7 DAY)
  GROUP BY cpf.campaign_id, mc.marketing_campaign_name, c.name
  HAVING roas < 1.5 OR roas IS NULL
)
SELECT * FROM campaign_performance
WHERE performance_status != 'OK'
ORDER BY profit_loss ASC;
```

## 14. Best Performing Ad Creatives
```sql
-- Analyze creative performance (assumes creative dimension table)
-- This is a simplified version as creative data structure varies
SELECT 
  creative.creative_type,
  creative.creative_name,
  COUNT(DISTINCT cpf.campaign_id) as campaigns_using,
  SUM(cpf.impressions) as total_impressions,
  SUM(cpf.clicks) as total_clicks,
  SAFE_DIVIDE(SUM(cpf.clicks), SUM(cpf.impressions)) * 100 as ctr,
  SUM(cpf.conversions) as total_conversions,
  SAFE_DIVIDE(SUM(cpf.conversions), SUM(cpf.clicks)) * 100 as conversion_rate,
  SAFE_DIVIDE(SUM(cpf.cost_usd), SUM(cpf.conversions)) as cpa
FROM `osmos-ops.reporting.campaign_performance_facts` cpf
INNER JOIN `osmos-ops.reporting.clients` c ON cpf.client_id = c.client_id
-- This assumes a creative performance table exists
LEFT JOIN `osmos-ops.reporting.creative_performance` creative
  ON cpf.campaign_id = creative.campaign_id
  AND cpf.date = creative.date
WHERE c.agency_id = '444'
  AND cpf.date >= DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY)
  AND creative.creative_type IN ('VIDEO', 'CAROUSEL', 'STATIC_IMAGE')
GROUP BY creative.creative_type, creative.creative_name
ORDER BY conversion_rate DESC
LIMIT 10;
```

## 15. Campaign Optimization Opportunities
```sql
-- Find optimization opportunities
WITH opportunity_analysis AS (
  -- High performers that are budget limited
  SELECT 
    'Increase Budget' as opportunity_type,
    cpf.campaign_id,
    mc.marketing_campaign_name,
    SAFE_DIVIDE(SUM(cpf.conversion_value), SUM(cpf.cost_usd)) as roas,
    mc.daily_budget,
    SUM(cpf.cost_usd) / COUNT(DISTINCT cpf.date) as avg_daily_spend,
    'Budget limited high performer' as reason
  FROM `osmos-ops.reporting.campaign_performance_facts` cpf
  INNER JOIN `osmos-ops.reporting.clients` c ON cpf.client_id = c.client_id
  INNER JOIN `osmos-ops.reporting.marketing_campaign_dimensions` mc
    ON cpf.campaign_id = mc.marketing_campaign_id 
    AND cpf.client_id = mc.client_id
    AND mc.date = CURRENT_DATE()
  WHERE c.agency_id = '444'
    AND cpf.date >= DATE_SUB(CURRENT_DATE(), INTERVAL 7 DAY)
  GROUP BY cpf.campaign_id, mc.marketing_campaign_name, mc.daily_budget
  HAVING roas > 5 
    AND avg_daily_spend >= mc.daily_budget * 0.95
  
  UNION ALL
  
  -- Poor performers to pause
  SELECT 
    'Pause Campaign' as opportunity_type,
    cpf.campaign_id,
    mc.marketing_campaign_name,
    SAFE_DIVIDE(SUM(cpf.conversion_value), SUM(cpf.cost_usd)) as roas,
    mc.daily_budget,
    SUM(cpf.cost_usd) / COUNT(DISTINCT cpf.date) as avg_daily_spend,
    'Poor performance' as reason
  FROM `osmos-ops.reporting.campaign_performance_facts` cpf
  INNER JOIN `osmos-ops.reporting.clients` c ON cpf.client_id = c.client_id
  LEFT JOIN `osmos-ops.reporting.marketing_campaign_dimensions` mc
    ON cpf.campaign_id = mc.marketing_campaign_id 
    AND cpf.client_id = mc.client_id
    AND mc.date = CURRENT_DATE()
  WHERE c.agency_id = '444'
    AND cpf.date >= DATE_SUB(CURRENT_DATE(), INTERVAL 7 DAY)
  GROUP BY cpf.campaign_id, mc.marketing_campaign_name, mc.daily_budget
  HAVING roas < 1
)
SELECT * FROM opportunity_analysis
ORDER BY opportunity_type, roas DESC;
```

## 16. Client Tier Performance Comparison
```sql
-- Compare Gold vs Silver tier client performance
SELECT 
  c.persona as client_tier,
  COUNT(DISTINCT c.client_id) as client_count,
  SUM(cpf.cost_usd) as total_spend,
  SUM(cpf.conversion_value) as total_revenue,
  SAFE_DIVIDE(SUM(cpf.conversion_value), SUM(cpf.cost_usd)) as avg_roas,
  COUNT(DISTINCT cpf.campaign_id) as total_campaigns,
  AVG(c.remaining_budget_amount_usd / NULLIF(c.aggregated_topup_amount, 0)) * 100 as avg_budget_utilization
FROM `osmos-ops.reporting.clients` c
INNER JOIN `osmos-ops.reporting.campaign_performance_facts` cpf
  ON c.client_id = cpf.client_id
WHERE c.agency_id = '444'
  AND cpf.date >= DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY)
  AND c.persona IN ('GOLD', 'SILVER', 'PLATINUM')
GROUP BY c.persona
ORDER BY avg_roas DESC;
```

## 17. Black Friday vs Regular Days Performance
```sql
-- Compare special event performance
WITH performance_comparison AS (
  SELECT 
    CASE 
      WHEN cpf.date BETWEEN '2024-11-24' AND '2024-11-30' THEN 'Black Friday Week'
      WHEN cpf.date BETWEEN '2024-11-01' AND '2024-11-23' THEN 'Regular November Days'
      ELSE 'Other'
    END as period_type,
    COUNT(DISTINCT cpf.date) as days_count,
    SUM(cpf.conversion_value) as total_revenue,
    SUM(cpf.cost_usd) as total_spend,
    SAFE_DIVIDE(SUM(cpf.conversion_value), SUM(cpf.cost_usd)) as roas,
    SAFE_DIVIDE(SUM(cpf.conversions), SUM(cpf.clicks)) * 100 as conversion_rate,
    SAFE_DIVIDE(SUM(cpf.conversion_value), SUM(cpf.conversions)) as aov
  FROM `osmos-ops.reporting.campaign_performance_facts` cpf
  INNER JOIN `osmos-ops.reporting.clients` c ON cpf.client_id = c.client_id
  WHERE c.agency_id = '444'
    AND cpf.date BETWEEN '2024-11-01' AND '2024-11-30'
  GROUP BY period_type
)
SELECT 
  period_type,
  total_revenue,
  total_revenue / NULLIF(days_count, 0) as avg_daily_revenue,
  total_spend,
  roas,
  conversion_rate,
  aov
FROM performance_comparison
WHERE period_type != 'Other';
```

## 18. Direct vs Indirect Sales Attribution
```sql
-- Analyze multi-touch attribution impact
WITH attribution_analysis AS (
  SELECT 
    SUM(cpf.direct_sales) as total_direct_sales,
    SUM(cpf.indirect_sales) as total_indirect_sales,
    SUM(cpf.direct_sales + cpf.indirect_sales) as total_sales,
    SAFE_DIVIDE(SUM(cpf.direct_sales), SUM(cpf.direct_sales + cpf.indirect_sales)) * 100 as direct_sales_pct,
    SAFE_DIVIDE(SUM(cpf.indirect_sales), SUM(cpf.direct_sales + cpf.indirect_sales)) * 100 as indirect_sales_pct,
    COUNT(DISTINCT CASE WHEN cpf.direct_sales > 0 THEN cpf.campaign_id END) as campaigns_with_direct,
    COUNT(DISTINCT CASE WHEN cpf.indirect_sales > 0 THEN cpf.campaign_id END) as campaigns_with_indirect
  FROM `osmos-ops.reporting.campaign_performance_facts` cpf
  INNER JOIN `osmos-ops.reporting.clients` c ON cpf.client_id = c.client_id
  WHERE c.agency_id = '444'
    AND cpf.date >= DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY)
)
SELECT * FROM attribution_analysis;

-- Top multi-touch paths (simplified - actual implementation would need path data)
SELECT 
  'Google Search → Facebook Retargeting' as conversion_path,
  0.23 as path_percentage
UNION ALL
SELECT 'Facebook Discovery → Google Shopping', 0.18
UNION ALL
SELECT 'Display Awareness → Search → Shopping', 0.15
ORDER BY path_percentage DESC;
```

## 19. Campaign Success Prediction
```sql
-- Predict draft campaign success based on historical patterns
WITH historical_patterns AS (
  SELECT 
    ctd.objective_type,
    mc.bidding_strategy,
    AVG(SAFE_DIVIDE(cpf.conversion_value, cpf.cost_usd)) as avg_historical_roas,
    AVG(SAFE_DIVIDE(cpf.conversions, cpf.clicks)) * 100 as avg_conversion_rate,
    COUNT(DISTINCT cpf.campaign_id) as similar_campaigns_count
  FROM `osmos-ops.reporting.campaign_performance_facts` cpf
  INNER JOIN `osmos-ops.reporting.clients` c ON cpf.client_id = c.client_id
  LEFT JOIN `osmos-ops.reporting.marketing_campaign_dimensions` mc
    ON cpf.campaign_id = mc.marketing_campaign_id 
    AND cpf.client_id = mc.client_id
  LEFT JOIN `osmos-ops.reporting.campaign_tagging_data` ctd
    ON cpf.campaign_id = ctd.campaign_id
  WHERE c.agency_id = '444'
    AND cpf.date >= DATE_SUB(CURRENT_DATE(), INTERVAL 90 DAY)
  GROUP BY ctd.objective_type, mc.bidding_strategy
),
draft_campaigns AS (
  SELECT 
    mc.marketing_campaign_id,
    mc.marketing_campaign_name,
    ctd.objective_type,
    mc.bidding_strategy,
    mc.daily_budget
  FROM `osmos-ops.reporting.marketing_campaign_dimensions` mc
  INNER JOIN `osmos-ops.reporting.clients` c ON mc.client_id = c.client_id
  LEFT JOIN `osmos-ops.reporting.campaign_tagging_data` ctd
    ON mc.marketing_campaign_id = ctd.marketing_campaign_id
  WHERE c.agency_id = '444'
    AND mc.status = 'DRAFT'
    AND mc.date = CURRENT_DATE()
)
SELECT 
  dc.*,
  hp.avg_historical_roas as predicted_roas,
  hp.avg_conversion_rate as predicted_conversion_rate,
  hp.similar_campaigns_count,
  CASE 
    WHEN hp.avg_historical_roas > 3.5 AND hp.similar_campaigns_count > 10 THEN 'High Success Probability'
    WHEN hp.avg_historical_roas > 2 AND hp.similar_campaigns_count > 5 THEN 'Medium Success Probability'
    ELSE 'Low Success Probability'
  END as success_prediction
FROM draft_campaigns dc
LEFT JOIN historical_patterns hp
  ON dc.objective_type = hp.objective_type
  AND dc.bidding_strategy = hp.bidding_strategy;
```

## 20. Executive Summary Query
```sql
-- Generate executive summary data
WITH summary_metrics AS (
  SELECT 
    -- Overall metrics
    SUM(cpf.cost_usd) as total_spend,
    SUM(cpf.conversion_value) as total_revenue,
    SAFE_DIVIDE(SUM(cpf.conversion_value), SUM(cpf.cost_usd)) as overall_roas,
    SUM(cpf.conversions) as total_conversions,
    
    -- Month-over-month comparison
    SUM(CASE WHEN cpf.date >= DATE_TRUNC(CURRENT_DATE(), MONTH) THEN cpf.conversion_value END) as mtd_revenue,
    SUM(CASE WHEN cpf.date >= DATE_SUB(DATE_TRUNC(CURRENT_DATE(), MONTH), INTERVAL 1 MONTH) 
             AND cpf.date < DATE_TRUNC(CURRENT_DATE(), MONTH) THEN cpf.conversion_value END) as last_month_revenue,
    
    -- Channel breakdown
    SUM(CASE WHEN cpf.vendor = 'google' THEN cpf.conversion_value END) as google_revenue,
    SUM(CASE WHEN cpf.vendor = 'google' THEN cpf.cost_usd END) as google_spend,
    SUM(CASE WHEN cpf.vendor = 'facebook' THEN cpf.conversion_value END) as facebook_revenue,
    SUM(CASE WHEN cpf.vendor = 'facebook' THEN cpf.cost_usd END) as facebook_spend,
    SUM(CASE WHEN cpf.vendor = 'amazon' THEN cpf.conversion_value END) as amazon_revenue,
    SUM(CASE WHEN cpf.vendor = 'amazon' THEN cpf.cost_usd END) as amazon_spend
    
  FROM `osmos-ops.reporting.campaign_performance_facts` cpf
  INNER JOIN `osmos-ops.reporting.clients` c ON cpf.client_id = c.client_id
  WHERE c.agency_id = '444'
    AND cpf.date >= DATE_SUB(DATE_TRUNC(CURRENT_DATE(), MONTH), INTERVAL 1 MONTH)
),
account_risks AS (
  SELECT 
    COUNT(CASE WHEN remaining_budget_amount_usd < 1000 THEN 1 END) as low_balance_accounts,
    COUNT(CASE WHEN remaining_budget_amount_usd <= 0 THEN 1 END) as exhausted_accounts
  FROM `osmos-ops.reporting.clients`
  WHERE agency_id = '444'
    AND status = 'ACTIVE'
),
opportunities AS (
  SELECT 
    COUNT(DISTINCT campaign_id) as high_roas_campaigns
  FROM (
    SELECT 
      campaign_id,
      SAFE_DIVIDE(SUM(conversion_value), SUM(cost_usd)) as roas
    FROM `osmos-ops.reporting.campaign_performance_facts` cpf
    INNER JOIN `osmos-ops.reporting.clients` c ON cpf.client_id = c.client_id
    WHERE c.agency_id = '444'
      AND cpf.date >= DATE_SUB(CURRENT_DATE(), INTERVAL 7 DAY)
    GROUP BY campaign_id
    HAVING roas > 5
  )
)
SELECT 
  sm.*,
  ar.*,
  op.*,
  -- Calculate channel ROAS
  SAFE_DIVIDE(google_revenue, google_spend) as google_roas,
  SAFE_DIVIDE(facebook_revenue, facebook_spend) as facebook_roas,
  SAFE_DIVIDE(amazon_revenue, amazon_spend) as amazon_roas,
  -- Calculate growth
  SAFE_DIVIDE(mtd_revenue - last_month_revenue, last_month_revenue) * 100 as revenue_growth_pct
FROM summary_metrics sm
CROSS JOIN account_risks ar
CROSS JOIN opportunities op;
```