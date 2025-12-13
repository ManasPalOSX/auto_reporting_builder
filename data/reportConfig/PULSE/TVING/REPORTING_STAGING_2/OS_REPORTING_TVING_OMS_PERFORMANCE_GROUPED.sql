SELECT 
  SUM(program_data.spend) AS spend, 
  SUM(program_data.spend_prev) AS spend_prev, 
  SUM(program_data.spend) - SUM(program_data.spend_prev) AS spend_change, 
  COALESCE(
    SAFE_DIVIDE(
      (
        SUM(program_data.spend) - SUM(program_data.spend_prev)
      ) * 100, 
      SUM(program_data.spend)
    ), 
    0
  ) AS spend_perc, 
  SUM(program_data.impressions) AS impressions, 
  SUM(program_data.impressions_prev) AS impressions_prev, 
  SUM(program_data.impressions) - SUM(program_data.impressions_prev) AS impressions_change, 
  COALESCE(
    SAFE_DIVIDE(
      (
        SUM(program_data.impressions) - SUM(program_data.impressions_prev)
      ) * 100, 
      SUM(program_data.impressions)
    ), 
    0
  ) AS impressions_perc, 
  SUM(program_data.clicks) AS clicks, 
  SUM(program_data.clicks_prev) AS clicks_prev, 
  SUM(program_data.clicks) - SUM(program_data.clicks_prev) AS clicks_change, 
  COALESCE(
    SAFE_DIVIDE(
      (
        SUM(program_data.clicks) - SUM(program_data.clicks_prev)
      ) * 100, 
      SUM(program_data.clicks)
    ), 
    0
  ) AS clicks_perc, 
  COALESCE(
    SAFE_DIVIDE(
      SUM(program_data.clicks), 
      SUM(program_data.impressions)
    ), 
    0
  ) AS ctr, 
  COALESCE(
    SAFE_DIVIDE(
      SUM(program_data.clicks_prev), 
      SUM(program_data.impressions_prev)
    ), 
    0
  ) AS ctr_prev, 
  COALESCE(
    SAFE_DIVIDE(
      SUM(program_data.clicks), 
      SUM(program_data.impressions)
    ), 
    0
  ) - COALESCE(
    SAFE_DIVIDE(
      SUM(program_data.clicks_prev), 
      SUM(program_data.impressions_prev)
    ), 
    0
  ) AS ctr_change, 
  COALESCE(
    SAFE_DIVIDE(
      (
        COALESCE(
          SAFE_DIVIDE(
            SUM(program_data.clicks), 
            SUM(program_data.impressions)
          ), 
          0
        ) - COALESCE(
          SAFE_DIVIDE(
            SUM(program_data.clicks_prev), 
            SUM(program_data.impressions_prev)
          ), 
          0
        )
      ) * 100, 
      COALESCE(
        SAFE_DIVIDE(
          SUM(program_data.clicks), 
          SUM(program_data.impressions)
        ), 
        0
      )
    ), 
    0
  ) AS ctr_perc 
FROM 
  (
    SELECT 
      facts.date AS date, 
      dimensions.agency_id AS agency_id, 
      clients.alias AS ad_account, 
      dimensions.client_id AS client_id, 
      dimensions.booking_id AS booking_id, 
      dimensions.package_id AS package_id, 
      dimensions.campaign_template_id AS campaign_template_id, 
      dimensions.booking_name AS booking_name, 
      dimensions.package_name AS package_name, 
      dimensions.campaign_template_name AS campaign_template_name, 
      dimensions.creative_name AS creative_name, 
      dimensions.currency AS currency, 
      facts.episode_id as episode_id, 
      facts.episode_title AS episode_title, 
      facts.channel_id AS channel_id, 
      facts.channel_title AS channel_title, 
      facts.program_id AS program_id, 
      facts.program_title AS program_title, 
      SUM(
        case when (
          facts.date >= '2024-05-29' 
          and facts.date <= '2024-06-24'
        ) then (
          spend * static_currency_conversion.conversion_factor
        ) else 0 end
      ) AS spend, 
      SUM(
        case when (
          facts.date >= '2024-06-25' 
          and facts.date <= '2024-06-28'
        ) then (
          spend * static_currency_conversion.conversion_factor
        ) else 0 end
      ) AS spend_prev, 
      SUM(
        case when (
          facts.date >= '2024-05-29' 
          and facts.date <= '2024-06-24'
        ) then impressions else 0 end
      ) AS impressions, 
      SUM(
        case when (
          facts.date >= '2024-06-25' 
          and facts.date <= '2024-06-28'
        ) then impressions else 0 end
      ) AS impressions_prev, 
      SUM(
        case when (
          facts.date >= '2024-05-29' 
          and facts.date <= '2024-06-24'
        ) then clicks else 0 end
      ) AS clicks, 
      SUM(
        case when (
          facts.date >= '2024-06-25' 
          and facts.date <= '2024-06-28'
        ) then clicks else 0 end
      ) AS clicks_prev, 
      SUM(
        case when (
          facts.date >= '2024-05-29' 
          and facts.date <= '2024-06-24'
        ) then conversions else 0 end
      ) AS conversions, 
      SUM(
        case when (
          facts.date >= '2024-06-25' 
          and facts.date <= '2024-06-28'
        ) then conversions else 0 end
      ) AS conversions_prev, 
      SUM(
        case when (
          facts.date >= '2024-05-29' 
          and facts.date <= '2024-06-24'
        ) then revenue * static_currency_conversion.conversion_factor else 0 end
      ) AS revenue, 
      SUM(
        case when (
          facts.date >= '2024-06-25' 
          and facts.date <= '2024-06-28'
        ) then revenue * static_currency_conversion.conversion_factor else 0 end
      ) AS revenue_prev, 
      SUM(
        case when (
          facts.date >= '2024-05-29' 
          and facts.date <= '2024-06-24'
        ) then video_play_start else 0 end
      ) AS video_play_start, 
      SUM(
        case when (
          facts.date >= '2024-06-25' 
          and facts.date <= '2024-06-28'
        ) then video_play_start else 0 end
      ) AS video_play_start_prev, 
      SUM(
        case when (
          facts.date >= '2024-05-29' 
          and facts.date <= '2024-06-24'
        ) then video_play_1q else 0 end
      ) AS video_play_1q, 
      SUM(
        case when (
          facts.date >= '2024-06-25' 
          and facts.date <= '2024-06-28'
        ) then video_play_1q else 0 end
      ) AS video_play_1q_prev, 
      SUM(
        case when (
          facts.date >= '2024-05-29' 
          and facts.date <= '2024-06-24'
        ) then video_play_2q else 0 end
      ) AS video_play_2q, 
      SUM(
        case when (
          facts.date >= '2024-06-25' 
          and facts.date <= '2024-06-28'
        ) then video_play_2q else 0 end
      ) AS video_play_2q_prev, 
      SUM(
        CASE WHEN (
          facts.date >= '2024-05-29' 
          AND facts.date <= '2024-06-24'
        ) THEN facts.video_play_3q ELSE 0 END
      ) AS video_play_3q, 
      SUM(
        CASE WHEN (
          facts.date >= '2024-06-25' 
          AND facts.date <= '2024-06-28'
        ) THEN facts.video_play_3q ELSE 0 END
      ) AS video_play_3q_prev, 
      SUM(
        CASE WHEN (
          facts.date >= '2024-05-29' 
          AND facts.date <= '2024-06-24'
        ) THEN facts.video_play_4q ELSE 0 END
      ) AS video_play_4q, 
      SUM(
        CASE WHEN (
          facts.date >= '2024-06-25' 
          AND facts.date <= '2024-06-28'
        ) THEN facts.video_play_4q ELSE 0 END
      ) AS video_play_4q_prev 
    FROM 
      `prj-onlinesales-prod-01.reporting.tving_oms_dimensions_staging_2` dimensions, 
      `prj-onlinesales-prod-01.reporting.tving_oms_facts_staging_2` facts, 
      `prj-onlinesales-prod-01.reporting.static_currency_conversion` static_currency_conversion, 
      `prj-onlinesales-prod-01.reporting.clients_staging_2` clients 
    WHERE 
      facts.client_id = dimensions.client_id 
      AND facts.booking_id = dimensions.booking_id 
      AND facts.creative_id = dimensions.creative_id 
      AND facts.package_id = dimensions.package_id 
      AND clients.client_id = facts.client_id 
      AND clients.client_id = dimensions.client_id 
      AND facts.campaign_template_id = dimensions.campaign_template_id 
      AND static_currency_conversion.from_currency = facts.currency 
      AND static_currency_conversion.to_currency = dimensions.currency 
      AND (
        (
          facts.date >= '2024-05-29' 
          and facts.date <= '2024-06-28'
        ) 
        OR (
          facts.date >= '2024-06-25' 
          and facts.date <= '2024-06-28'
        )
      ) 
      AND dimensions.agency_id = '1' 
    GROUP BY 
      1, 
      2, 
      3, 
      4, 
      5, 
      6, 
      7, 
      8, 
      9, 
      10, 
      11, 
      12, 
      13, 
      14, 
      15, 
      16, 
      17, 
      18
  ) AS program_data 
WHERE 
  program_data.agency_id = '1' 
  AND lower(program_data.booking_name) LIKE \ "%orde%\"
