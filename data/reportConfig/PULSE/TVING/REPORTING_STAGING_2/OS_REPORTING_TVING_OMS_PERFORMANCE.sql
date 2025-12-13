SELECT
    program_data.date AS date,
    program_data.agency_id AS agency_id,
    program_data.ad_account AS ad_account,
    program_data.client_id AS client_id,
    program_data.booking_id AS booking_id,
    program_data.package_id AS package_id,
    program_data.campaign_template_id AS campaign_template_id,
    program_data.booking_name AS booking_name,
    program_data.brand_name AS brand_name,
    program_data.package_name AS package_name,
    program_data.campaign_template_name AS campaign_template_name,
    program_data.campaign_template_budget_configurations AS campaign_template_budget_configurations,
    program_data.creative_name AS creative_name,
    program_data.currency AS currency,
    program_data.episode_id AS episode_id,
    program_data.episode_title AS episode_title,
    program_data.channel_id AS channel_id,
    program_data.channel_title AS channel_title,
    program_data.program_id AS program_id,
    program_data.program_title AS program_title,
    program_data.booking_description AS booking_description,
    program_data.booking_type AS booking_type,
    program_data.booking_budget_configuration AS booking_budget_configuration,
    program_data.booking_custom_configuration AS booking_custom_configuration,
    program_data.booking_creation_date AS booking_creation_date,
    program_data.booking_last_update AS booking_last_update,
    program_data.booking_is_deleted AS booking_is_deleted,
    program_data.creative_status AS creative_status,
    program_data.creative_description AS creative_description,
    program_data.creative_configurations AS creative_configurations,
    program_data.vendor_creative_id AS vendor_creative_id,
    program_data.creative_creation_date AS creative_creation_date,
    program_data.creative_last_update AS creative_last_update,
    program_data.creative_is_deleted AS creative_is_deleted,
    program_data.age AS age,
    program_data.gender AS gender,
    program_data.device_os AS device_os,
    JSON_VALUE (
        program_data.campaign_template_budget_configurations,
        '$.costMetric'
    ) AS campaign_template_cost_metric,
    SUM(program_data.spend) AS spend,
    SUM(program_data.spend_prev) AS spend_prev,
    SUM(program_data.impressions) AS impressions,
    SUM(program_data.impressions_prev) AS impressions_prev,
    SUM(program_data.clicks) AS clicks,
    SUM(program_data.clicks_prev) AS clicks_prev,
    SUM(program_data.revenue) AS revenue,
    SUM(program_data.revenue_prev) AS revenue_prev,
    SUM(program_data.conversions) AS conversions,
    SUM(program_data.conversions_prev) AS conversions_prev,
    SUM(program_data.video_play_start) AS video_play_start,
    SUM(program_data.video_play_start_prev) AS video_play_start_prev,
    SUM(program_data.video_play_1q) AS video_play_1_q,
    SUM(program_data.video_play_1q_prev) AS video_play_1_q_prev,
    SUM(program_data.video_play_2q) AS video_play_2_q,
    SUM(program_data.video_play_2q_prev) AS video_play_2_q_prev,
    SUM(program_data.video_play_3q) AS video_play_3_q,
    SUM(program_data.video_play_3q_prev) AS video_play_3_q_prev,
    SUM(program_data.video_play_4q) AS video_play_4_q,
    SUM(program_data.video_play_4q_prev) AS video_play_4_q_prev,
    SUM(program_data.spend) - SUM(program_data.spend_prev) AS spend_change,
    COALESCE(
        SAFE_DIVIDE (
            (
                SUM(program_data.spend) - SUM(program_data.spend_prev)
            ) * 100,
            SUM(program_data.spend)
        ),
        0
    ) AS spend_perc,
    SUM(program_data.impressions) - SUM(program_data.impressions_prev) AS impressions_change,
    COALESCE(
        SAFE_DIVIDE (
            (
                SUM(program_data.impressions) - SUM(program_data.impressions_prev)
            ) * 100,
            SUM(program_data.impressions)
        ),
        0
    ) AS impressions_perc,
    SUM(program_data.clicks) - SUM(program_data.clicks_prev) AS clicks_change,
    COALESCE(
        SAFE_DIVIDE (
            (
                SUM(program_data.clicks) - SUM(program_data.clicks_prev)
            ) * 100,
            SUM(program_data.clicks)
        ),
        0
    ) AS clicks_perc,
    SUM(program_data.revenue) - SUM(program_data.revenue_prev) AS revenue_change,
    COALESCE(
        SAFE_DIVIDE (
            (
                SUM(program_data.revenue) - SUM(program_data.revenue_prev)
            ) * 100,
            SUM(program_data.revenue)
        ),
        0
    ) AS revenue_perc,
    SUM(program_data.conversions) - SUM(program_data.conversions_prev) AS conversions_change,
    COALESCE(
        SAFE_DIVIDE (
            (
                SUM(program_data.conversions) - SUM(program_data.conversions_prev)
            ) * 100,
            SUM(program_data.conversions)
        ),
        0
    ) AS conversions_perc,
    SUM(program_data.video_play_start) - SUM(program_data.video_play_start_prev) AS video_play_start_change,
    COALESCE(
        SAFE_DIVIDE (
            (
                SUM(program_data.video_play_start) - SUM(program_data.video_play_start_prev)
            ) * 100,
            SUM(program_data.video_play_start)
        ),
        0
    ) AS video_play_start_perc,
    SUM(program_data.video_play_1q) - SUM(program_data.video_play_1q_prev) AS video_play_1_q_change,
    COALESCE(
        SAFE_DIVIDE (
            (
                SUM(program_data.video_play_1q) - SUM(program_data.video_play_1q_prev)
            ) * 100,
            SUM(program_data.video_play_1q)
        ),
        0
    ) AS video_play_1_q_perc,
    SUM(program_data.video_play_2q) - SUM(program_data.video_play_2q_prev) AS video_play_2_q_change,
    COALESCE(
        SAFE_DIVIDE (
            (
                SUM(program_data.video_play_2q) - SUM(program_data.video_play_2q_prev)
            ) * 100,
            SUM(program_data.video_play_2q)
        ),
        0
    ) AS video_play_2_q_perc,
    SUM(program_data.video_play_3q) - SUM(program_data.video_play_3q_prev) AS video_play_3_q_change,
    COALESCE(
        SAFE_DIVIDE (
            (
                SUM(program_data.video_play_3q) - SUM(program_data.video_play_3q_prev)
            ) * 100,
            SUM(program_data.video_play_3q)
        ),
        0
    ) AS video_play_3_q_perc,
    SUM(program_data.video_play_4q) - SUM(program_data.video_play_4q_prev) AS video_play_4_q_change,
    COALESCE(
        SAFE_DIVIDE (
            (
                SUM(program_data.video_play_4q) - SUM(program_data.video_play_4q_prev)
            ) * 100,
            SUM(program_data.video_play_4q)
        ),
        0
    ) AS video_play_4_q_perc,
    COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.clicks) * 100,
            SUM(program_data.impressions)
        ),
        0
    ) AS ctr,
    COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.clicks_prev) * 100,
            SUM(program_data.impressions_prev)
        ),
        0
    ) AS ctr_prev,
    (
        COALESCE(
            SAFE_DIVIDE (
                SUM(program_data.clicks),
                SUM(program_data.impressions)
            ),
            0
        ) - COALESCE(
            SAFE_DIVIDE (
                SUM(program_data.clicks_prev),
                SUM(program_data.impressions_prev)
            ),
            0
        )
    ) * 100 AS ctr_change,
    COALESCE(
        SAFE_DIVIDE (
            (
                COALESCE(
                    SAFE_DIVIDE (
                        SUM(program_data.clicks),
                        SUM(program_data.impressions)
                    ),
                    0
                ) - COALESCE(
                    SAFE_DIVIDE (
                        SUM(program_data.clicks_prev),
                        SUM(program_data.impressions_prev)
                    ),
                    0
                )
            ) * 100,
            COALESCE(
                SAFE_DIVIDE (
                    SUM(program_data.clicks),
                    SUM(program_data.impressions)
                ),
                0
            )
        ),
        0
    ) AS ctr_perc,
    COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.spend) * 1000,
            SUM(program_data.impressions)
        ),
        0
    ) AS cpm,
    COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.spend_prev) * 1000,
            SUM(program_data.impressions_prev)
        ),
        0
    ) AS cpm_prev,
    COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.spend) * 1000,
            SUM(program_data.impressions)
        ),
        0
    ) - COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.spend_prev) * 1000,
            SUM(program_data.impressions_prev)
        ),
        0
    ) AS cpm_change,
    COALESCE(
        SAFE_DIVIDE (
            (
                COALESCE(
                    SAFE_DIVIDE (
                        SUM(program_data.spend) * 1000,
                        SUM(program_data.impressions)
                    ),
                    0
                ) - COALESCE(
                    SAFE_DIVIDE (
                        SUM(program_data.spend_prev) * 1000,
                        SUM(program_data.impressions_prev)
                    ),
                    0
                )
            ) * 100,
            COALESCE(
                SAFE_DIVIDE (
                    SUM(program_data.spend) * 1000,
                    SUM(program_data.impressions)
                ),
                0
            )
        ),
        0
    ) AS cpm_perc,
    COALESCE(
        SAFE_DIVIDE (SUM(program_data.spend), SUM(program_data.clicks)),
        0
    ) AS cpc,
    COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.spend_prev),
            SUM(program_data.clicks_prev)
        ),
        0
    ) AS cpc_prev,
    COALESCE(
        SAFE_DIVIDE (SUM(program_data.spend), SUM(program_data.clicks)),
        0
    ) - COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.spend_prev),
            SUM(program_data.clicks_prev)
        ),
        0
    ) AS cpc_change,
    COALESCE(
        SAFE_DIVIDE (
            (
                COALESCE(
                    SAFE_DIVIDE (SUM(program_data.spend), SUM(program_data.clicks)),
                    0
                ) - COALESCE(
                    SAFE_DIVIDE (
                        SUM(program_data.spend_prev),
                        SUM(program_data.clicks_prev)
                    ),
                    0
                )
            ) * 100,
            COALESCE(
                SAFE_DIVIDE (SUM(program_data.spend), SUM(program_data.clicks)),
                0
            )
        ),
        0
    ) AS cpc_perc,
    COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.revenue),
            SUM(program_data.spend)
        ),
        0
    ) AS roi,
    COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.revenue_prev),
            SUM(program_data.spend_prev)
        ),
        0
    ) AS roi_prev,
    COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.revenue),
            SUM(program_data.spend)
        ),
        0
    ) - COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.revenue_prev),
            SUM(program_data.spend_prev)
        ),
        0
    ) AS roi_change,
    COALESCE(
        SAFE_DIVIDE (
            (
                COALESCE(
                    SAFE_DIVIDE (
                        SUM(program_data.revenue),
                        SUM(program_data.spend)
                    ),
                    0
                ) - COALESCE(
                    SAFE_DIVIDE (
                        SUM(program_data.revenue_prev),
                        SUM(program_data.spend_prev)
                    ),
                    0
                )
            ) * 100,
            COALESCE(
                SAFE_DIVIDE (
                    SUM(program_data.revenue),
                    SUM(program_data.spend)
                ),
                0
            )
        ),
        0
    ) AS roi_perc,
    COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.video_play_4q) * 100,
            SUM(program_data.impressions)
        ),
        0
    ) AS vtr,
    COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.video_play_4q_prev) * 100,
            SUM(program_data.impressions_prev)
        ),
        0
    ) AS vtr_prev,
    (
        COALESCE(
            SAFE_DIVIDE (
                SUM(program_data.video_play_4q),
                SUM(program_data.impressions)
            ),
            0
        ) - COALESCE(
            SAFE_DIVIDE (
                SUM(program_data.video_play_4q_prev),
                SUM(program_data.impressions_prev)
            ),
            0
        )
    ) * 100 AS vtr_change,
    COALESCE(
        SAFE_DIVIDE (
            (
                COALESCE(
                    SAFE_DIVIDE (
                        SUM(program_data.video_play_4q),
                        SUM(program_data.impressions)
                    ),
                    0
                ) - COALESCE(
                    SAFE_DIVIDE (
                        SUM(program_data.video_play_4q_prev),
                        SUM(program_data.impressions_prev)
                    ),
                    0
                )
            ) * 100,
            COALESCE(
                SAFE_DIVIDE (
                    SUM(program_data.video_play_4q),
                    SUM(program_data.impressions)
                ),
                0
            )
        ),
        0
    ) AS vtr_perc,
    COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.video_play_4q),
            SUM(program_data.spend)
        ),
        0
    ) AS cpcv,
    COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.video_play_4q_prev),
            SUM(program_data.spend_prev)
        ),
        0
    ) AS cpcv_prev,
    COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.video_play_4q),
            SUM(program_data.spend)
        ),
        0
    ) - COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.video_play_4q_prev),
            SUM(program_data.spend_prev)
        ),
        0
    ) AS cpcv_change,
    COALESCE(
        SAFE_DIVIDE (
            (
                COALESCE(
                    SAFE_DIVIDE (
                        SUM(program_data.conversions),
                        SUM(program_data.spend)
                    ),
                    0
                ) - COALESCE(
                    SAFE_DIVIDE (
                        SUM(program_data.conversions_prev),
                        SUM(program_data.spend_prev)
                    ),
                    0
                )
            ) * 100,
            COALESCE(
                SAFE_DIVIDE (
                    SUM(program_data.conversions),
                    SUM(program_data.spend)
                ),
                0
            )
        ),
        0
    ) AS cpcv_perc,
    COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.conversions),
            SUM(program_data.spend)
        ),
        0
    ) AS cpcov,
    COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.conversions_prev),
            SUM(program_data.spend_prev)
        ),
        0
    ) AS cpcov_prev,
    COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.conversions),
            SUM(program_data.spend)
        ),
        0
    ) - COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.conversions_prev),
            SUM(program_data.spend_prev)
        ),
        0
    ) AS cpcov_change,
    COALESCE(
        SAFE_DIVIDE (
            (
                COALESCE(
                    SAFE_DIVIDE (
                        SUM(program_data.conversions),
                        SUM(program_data.spend)
                    ),
                    0
                ) - COALESCE(
                    SAFE_DIVIDE (
                        SUM(program_data.conversions_prev),
                        SUM(program_data.spend_prev)
                    ),
                    0
                )
            ) * 100,
            COALESCE(
                SAFE_DIVIDE (
                    SUM(program_data.conversions),
                    SUM(program_data.spend)
                ),
                0
            )
        ),
        0
    ) AS cpcov_perc,
    COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.video_play_4q) * 100,
            SUM(program_data.video_play_start)
        ),
        0
    ) AS video_play_completion_rate,
    COALESCE(
        SAFE_DIVIDE (
            SUM(program_data.video_play_4q_prev) * 100,
            SUM(program_data.video_play_start_prev)
        ),
        0
    ) AS video_play_completion_rate_prev,
    (
        COALESCE(
            SAFE_DIVIDE (
                SUM(program_data.video_play_4q),
                SUM(program_data.video_play_start)
            ),
            0
        ) - COALESCE(
            SAFE_DIVIDE (
                SUM(program_data.video_play_4q_prev),
                SUM(program_data.video_play_start_prev)
            ),
            0
        )
    ) * 100 AS video_play_completion_rate_change,
    COALESCE(
        SAFE_DIVIDE (
            (
                COALESCE(
                    SAFE_DIVIDE (
                        SUM(program_data.video_play_4q),
                        SUM(program_data.video_play_start)
                    ),
                    0
                ) - COALESCE(
                    SAFE_DIVIDE (
                        SUM(program_data.video_play_4q_prev),
                        SUM(program_data.video_play_start_prev)
                    ),
                    0
                )
            ) * 100,
            COALESCE(
                SAFE_DIVIDE (
                    SUM(program_data.video_play_4q),
                    SUM(program_data.video_play_start)
                ),
                0
            )
        ),
        0
    ) AS video_play_completion_rate_perc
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
            JSON_VALUE (
                dimensions.booking_custom_configuration,
                '$.brand.title'
            ) AS brand_name,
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
            facts.device_os AS device_os,
            facts.gender AS gender,
            facts.age AS age,
            dimensions.booking_description AS booking_description,
            dimensions.booking_type AS booking_type,
            dimensions.booking_budget_configuration AS booking_budget_configuration,
            dimensions.booking_custom_configuration AS booking_custom_configuration,
            dimensions.booking_creation_date AS booking_creation_date,
            dimensions.booking_last_update AS booking_last_update,
            dimensions.booking_is_deleted AS booking_is_deleted,
            dimensions.booking_status AS booking_status,
            dimensions.delivery_status AS delivery_status,
            dimensions.package_start_date AS package_start_date,
            dimensions.package_end_date AS package_end_date,
            dimensions.booking_package_budget_configurations AS booking_package_budget_configurations,
            dimensions.package_description AS package_description,
            dimensions.package_to_campaign_template_configurations AS package_to_campaign_template_configurations,
            dimensions.campaign_description AS campaign_description,
            dimensions.inventory_type AS inventory_type,
            dimensions.campaign_type AS campaign_type,
            dimensions.campaign_template_budget_configurations AS campaign_template_budget_configurations,
            dimensions.creative_type AS creative_type,
            dimensions.creative_status AS creative_status,
            dimensions.creative_description AS creative_description,
            dimensions.creative_configurations AS creative_configurations,
            dimensions.vendor_creative_id AS vendor_creative_id,
            dimensions.creative_creation_date AS creative_creation_date,
            dimensions.creative_last_update AS creative_last_update,
            dimensions.creative_is_deleted AS creative_is_deleted,
            SUM(
                case
                    when (
                        facts.date >= '2024-07-15'
                        and facts.date <= '2024-07-15'
                    ) then (
                        spend * static_currency_conversion.conversion_factor
                    )
                    else 0
                end
            ) AS spend,
            SUM(
                case
                    when (
                        facts.date >= '2024-07-16'
                        and facts.date <= '2024-07-16'
                    ) then (
                        spend * static_currency_conversion.conversion_factor
                    )
                    else 0
                end
            ) AS spend_prev,
            SUM(
                case
                    when (
                        facts.date >= '2024-07-15'
                        and facts.date <= '2024-07-15'
                    ) then impressions
                    else 0
                end
            ) AS impressions,
            SUM(
                case
                    when (
                        facts.date >= '2024-07-16'
                        and facts.date <= '2024-07-16'
                    ) then impressions
                    else 0
                end
            ) AS impressions_prev,
            SUM(
                case
                    when (
                        facts.date >= '2024-07-15'
                        and facts.date <= '2024-07-15'
                    ) then clicks
                    else 0
                end
            ) AS clicks,
            SUM(
                case
                    when (
                        facts.date >= '2024-07-16'
                        and facts.date <= '2024-07-16'
                    ) then clicks
                    else 0
                end
            ) AS clicks_prev,
            SUM(
                case
                    when (
                        facts.date >= '2024-07-15'
                        and facts.date <= '2024-07-15'
                    ) then conversions
                    else 0
                end
            ) AS conversions,
            SUM(
                case
                    when (
                        facts.date >= '2024-07-16'
                        and facts.date <= '2024-07-16'
                    ) then conversions
                    else 0
                end
            ) AS conversions_prev,
            SUM(
                case
                    when (
                        facts.date >= '2024-07-15'
                        and facts.date <= '2024-07-15'
                    ) then revenue * static_currency_conversion.conversion_factor
                    else 0
                end
            ) AS revenue,
            SUM(
                case
                    when (
                        facts.date >= '2024-07-16'
                        and facts.date <= '2024-07-16'
                    ) then revenue * static_currency_conversion.conversion_factor
                    else 0
                end
            ) AS revenue_prev,
            SUM(
                case
                    when (
                        facts.date >= '2024-07-15'
                        and facts.date <= '2024-07-15'
                    ) then video_play_start
                    else 0
                end
            ) AS video_play_start,
            SUM(
                case
                    when (
                        facts.date >= '2024-07-16'
                        and facts.date <= '2024-07-16'
                    ) then video_play_start
                    else 0
                end
            ) AS video_play_start_prev,
            SUM(
                case
                    when (
                        facts.date >= '2024-07-15'
                        and facts.date <= '2024-07-15'
                    ) then video_play_1q
                    else 0
                end
            ) AS video_play_1q,
            SUM(
                case
                    when (
                        facts.date >= '2024-07-16'
                        and facts.date <= '2024-07-16'
                    ) then video_play_1q
                    else 0
                end
            ) AS video_play_1q_prev,
            SUM(
                case
                    when (
                        facts.date >= '2024-07-15'
                        and facts.date <= '2024-07-15'
                    ) then video_play_2q
                    else 0
                end
            ) AS video_play_2q,
            SUM(
                case
                    when (
                        facts.date >= '2024-07-16'
                        and facts.date <= '2024-07-16'
                    ) then video_play_2q
                    else 0
                end
            ) AS video_play_2q_prev,
            SUM(
                CASE
                    WHEN (
                        facts.date >= '2024-07-15'
                        AND facts.date <= '2024-07-15'
                    ) THEN facts.video_play_3q
                    ELSE 0
                END
            ) AS video_play_3q,
            SUM(
                CASE
                    WHEN (
                        facts.date >= '2024-07-16'
                        AND facts.date <= '2024-07-16'
                    ) THEN facts.video_play_3q
                    ELSE 0
                END
            ) AS video_play_3q_prev,
            SUM(
                CASE
                    WHEN (
                        facts.date >= '2024-07-15'
                        AND facts.date <= '2024-07-15'
                    ) THEN facts.video_play_4q
                    ELSE 0
                END
            ) AS video_play_4q,
            SUM(
                CASE
                    WHEN (
                        facts.date >= '2024-07-16'
                        AND facts.date <= '2024-07-16'
                    ) THEN facts.video_play_4q
                    ELSE 0
                END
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
                    facts.date >= '2024-07-15'
                    and facts.date <= '2024-07-15'
                )
                OR (
                    facts.date >= '2024-07-16'
                    and facts.date <= '2024-07-16'
                )
            )
            AND dimensions.agency_id = '2'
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
            18,
            19,
            20,
            21,
            22,
            23,
            24,
            25,
            26,
            27,
            28,
            29,
            30,
            31,
            32,
            33,
            34,
            35,
            36,
            37,
            38,
            39,
            40,
            41,
            42,
            43,
            44,
            45,
            46,
            47,
            48
    ) AS program_data
WHERE
    program_data.agency_id = '2'
    AND lower(
        JSON_VALUE (
            program_data.campaign_template_budget_configurations,
            '$.costMetric'
        )
    ) IN ("cpm")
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
    18,
    19,
    20,
    21,
    22,
    23,
    24,
    25,
    26,
    27,
    28,
    29,
    30,
    31,
    32,
    33,
    34,
    35,
    36,
    37,
    38
ORDER BY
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
    18,
    19,
    20,
    21,
    22,
    23,
    24,
    25,
    26,
    27,
    28,
    29,
    30,
    31,
    32,
    33,
    34,
    35,
    36,
    37,
    38
LIMIT
    100
offset
    0