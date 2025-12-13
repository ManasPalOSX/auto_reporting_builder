-- Alternative approach using analog_asset_daily_booking_474 table with aggregation
-- This is simpler but requires the daily table to exist first



CREATE OR REPLACE TABLE prj-onlinesales-prod-01.instore_db.analog_asset_monthly_booking_474
PARTITION BY month_start
CLUSTER BY analog_asset_id
AS
SELECT
  agency_id,
  analog_asset_id,
  DATE_TRUNC(calendar_date, MONTH) AS month_start,
  
  -- Aggregate monthly metrics from daily data
  ROUND(SUM(actual_cost), 2) AS total_actual_cost,
  ROUND(SUM(booked_cost), 2) AS total_booked_cost,
  
  -- Count booked days in the month
  COUNT(CASE WHEN booking_type IN ('BOOKED', 'HOLD') THEN 1 ELSE NULL END) AS booked_asset_count,
  
  -- Total days in the month for this asset
  COUNT(*) AS total_asset_count,
  
  -- Additional useful metrics
  COUNT(DISTINCT CASE WHEN booking_type IN ('BOOKED', 'HOLD') THEN calendar_date END) AS unique_booked_days,
  
  -- Safe division to prevent division by zero errors
  ROUND(SAFE_DIVIDE(SUM(actual_cost), COUNT(*)), 2) AS avg_daily_actual_cost,
  ROUND(SAFE_DIVIDE(SUM(booked_cost), COUNT(CASE WHEN booking_type IN ('BOOKED', 'HOLD') THEN 1 ELSE NULL END)), 2) AS avg_daily_booked_cost,
  
  -- Booking utilization percentage with safe division
  ROUND(SAFE_DIVIDE(COUNT(CASE WHEN booking_type IN ('BOOKED', 'HOLD') THEN 1 ELSE NULL END) * 100.0, COUNT(*)), 2) AS booking_utilization_percent

FROM 
  prj-onlinesales-prod-01.instore_db.analog_asset_daily_booking_474
WHERE 
  -- Filter for recent data (last 24 months)
  calendar_date >= DATE_SUB(DATE_TRUNC(CURRENT_DATE(), MONTH), INTERVAL 24 MONTH)
  AND calendar_date <= CURRENT_DATE()
  
GROUP BY 
  agency_id,
  analog_asset_id,
  DATE_TRUNC(calendar_date, MONTH);

-- BigQuery uses automatic optimization via partitioning and clustering
-- PARTITION BY month_start provides efficient date-based filtering
-- CLUSTER BY analog_asset_id provides efficient asset-based grouping