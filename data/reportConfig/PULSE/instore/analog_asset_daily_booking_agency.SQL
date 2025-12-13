CREATE OR REPLACE TABLE prj-onlinesales-prod-01.instore_db.analog_asset_daily_booking_474
PARTITION BY calendar_date
CLUSTER BY analog_asset_id
AS
SELECT
  474 AS agency_id, 
  ac.analog_asset_id,
  ac.calendar_date,
  bd.booking_schedule_type,
  bd.booking_type,
  
  ROUND(
    COALESCE(
      bd.actual_cost / NULLIF(bd.booking_days, 0),
      CASE
        WHEN bd.booking_type IS NULL AND ac.booking_schedule_type = 'MONTHLY' THEN ac.price / ac.days_in_month
        WHEN bd.booking_type IS NULL AND ac.booking_schedule_type = 'WEEKLY' THEN ac.price / 7
        WHEN bd.booking_type IS NULL AND ac.booking_schedule_type = 'DAILY' THEN ac.price
        ELSE 0.00
      END
    ), 2
  ) AS actual_cost,

  ROUND(
    COALESCE(
      bd.booked_cost / NULLIF(bd.booking_days, 0),
      0.00
    ), 2
  ) AS booked_cost

FROM (
  SELECT
    a.id AS analog_asset_id,
    a.price,
    a.booking_schedule_type,
    cd.calendar_date,
    cd.days_in_month
  FROM
    prj-onlinesales-prod-01.instore_db.analog_assets a
  CROSS JOIN
    prj-onlinesales-prod-01.instore_db.calendar_date cd
  WHERE
    a.agency_id = 474
) ac
LEFT JOIN (
  SELECT
    analog_asset_id,
    start_date,
    end_date,
    booking_type,
    booking_schedule_type,
    actual_cost,
    booked_cost,
    DATE_DIFF(end_date, start_date, DAY) + 1 AS booking_days
  FROM
    prj-onlinesales-prod-01.instore_db.analog_inventory_booking_calendar_474
  WHERE
    booking_type IN ('BOOKED', 'HOLD')
) bd
ON ac.analog_asset_id = bd.analog_asset_id
AND ac.calendar_date BETWEEN bd.start_date AND bd.end_date