CREATE OR REPLACE TABLE prj-onlinesales-prod-01.instore_db.analog_asset_monthly_booking_474
PARTITION BY month_start
CLUSTER BY analog_asset_id
AS
WITH monthly_calendar AS (
  SELECT DISTINCT
    DATE_TRUNC(cd.calendar_date, MONTH) AS month_start,
    DATE_SUB(DATE_ADD(DATE_TRUNC(cd.calendar_date, MONTH), INTERVAL 1 MONTH), INTERVAL 1 DAY) AS month_end,
    EXTRACT(DAY FROM DATE_SUB(DATE_ADD(DATE_TRUNC(cd.calendar_date, MONTH), INTERVAL 1 MONTH), INTERVAL 1 DAY)) AS days_in_month
  FROM prj-onlinesales-prod-01.instore_db.calendar_date cd
  WHERE cd.calendar_date >= DATE_SUB(DATE_TRUNC(CURRENT_DATE(), MONTH), INTERVAL 24 MONTH)
),
monthly_bookings AS (
  SELECT
    analog_asset_id,
    DATE_TRUNC(start_date, MONTH) AS booking_month,
    DATE_TRUNC(end_date, MONTH) AS booking_end_month,
    booking_type,
    booking_schedule_type,
    actual_cost,
    booked_cost,
    start_date,
    end_date
  FROM prj-onlinesales-prod-01.instore_db.analog_inventory_booking_calendar_474
  WHERE booking_type IN ('BOOKED', 'HOLD')
    AND start_date >= DATE_SUB(DATE_TRUNC(CURRENT_DATE(), MONTH), INTERVAL 24 MONTH)
)
SELECT
  474 AS agency_id,
  a.id AS analog_asset_id,
  mc.month_start,
  
  -- Calculate monthly actual cost
  ROUND(SUM(
    CASE 
      WHEN mb.analog_asset_id IS NOT NULL THEN
        CASE 
          WHEN mb.booking_month = mb.booking_end_month THEN
            -- Booking within single month
            mb.actual_cost * 
            (DATE_DIFF(LEAST(mb.end_date, mc.month_end), GREATEST(mb.start_date, mc.month_start), DAY) + 1) /
            (DATE_DIFF(mb.end_date, mb.start_date, DAY) + 1)
          ELSE
            -- Booking spans multiple months
            mb.actual_cost * 
            (DATE_DIFF(LEAST(mb.end_date, mc.month_end), GREATEST(mb.start_date, mc.month_start), DAY) + 1) /
            (DATE_DIFF(mb.end_date, mb.start_date, DAY) + 1)
        END
      ELSE
        -- No booking, use base price
        CASE
          WHEN a.booking_schedule_type = 'MONTHLY' THEN a.price
          WHEN a.booking_schedule_type = 'WEEKLY' THEN a.price * 4.33 -- avg weeks per month
          WHEN a.booking_schedule_type = 'DAILY' THEN a.price * mc.days_in_month
          ELSE 0
        END
    END
  ), 2) AS total_actual_cost,
  
  -- Calculate monthly booked cost
  ROUND(SUM(
    CASE 
      WHEN mb.analog_asset_id IS NOT NULL THEN
        CASE 
          WHEN mb.booking_month = mb.booking_end_month THEN
            mb.booked_cost * 
            (DATE_DIFF(LEAST(mb.end_date, mc.month_end), GREATEST(mb.start_date, mc.month_start), DAY) + 1) /
            (DATE_DIFF(mb.end_date, mb.start_date, DAY) + 1)
          ELSE
            mb.booked_cost * 
            (DATE_DIFF(LEAST(mb.end_date, mc.month_end), GREATEST(mb.start_date, mc.month_start), DAY) + 1) /
            (DATE_DIFF(mb.end_date, mb.start_date, DAY) + 1)
        END
      ELSE 0
    END
  ), 2) AS total_booked_cost,
  
  -- Count booked days in month
  SUM(
    CASE 
      WHEN mb.analog_asset_id IS NOT NULL THEN
        DATE_DIFF(LEAST(mb.end_date, mc.month_end), GREATEST(mb.start_date, mc.month_start), DAY) + 1
      ELSE 0
    END
  ) AS booked_asset_count,
  
  -- Total days in month
  mc.days_in_month AS total_asset_count

FROM prj-onlinesales-prod-01.instore_db.analog_assets a
CROSS JOIN monthly_calendar mc
LEFT JOIN monthly_bookings mb ON a.id = mb.analog_asset_id
  AND mc.month_start <= DATE_TRUNC(mb.end_date, MONTH)
  AND mc.month_start >= DATE_TRUNC(mb.start_date, MONTH)
WHERE a.agency_id = 474
GROUP BY 
  a.id, 
  mc.month_start,
  mc.days_in_month
ORDER BY 
  mc.month_start DESC, 
  a.id;


-- Elapsed time
-- 8 sec
-- Slot time consumed 
-- 52 sec