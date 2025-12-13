WITH 
    filtered_atr AS (
        SELECT
            date AS date,
            marketplace_client_id AS marketplace_client_id,
            merchant_id AS merchant_id,
            client_id AS client_id,
            campaign_id AS campaign_id,
            audience_cluster_id AS audience_cluster_id,
            currency AS currency,
            cpc_cost AS cpc_cost,
            cpc_cost_usd AS cpc_cost_usd,
            cpm_cost AS cpm_cost,
            cpm_cost_usd AS cpm_cost_usd,
            COALESCE(clicks, 0) AS clicks_coalesced,
            COALESCE(cost, 0) AS cost_coalesced,
            COALESCE(cost_usd, 0) AS cost_usd_coalesced,
            COALESCE(impressions, 0) AS impressions_coalesced,
            COALESCE(program_per_aet_add_to_cart, 0) AS program_per_aet_add_to_cart_coalesced,
            COALESCE(program_per_aet_conversions, 0) AS program_per_aet_conversions_coalesced,
            COALESCE(program_per_aet_sales, 0) AS program_per_aet_sales_coalesced,
            COALESCE(program_per_aet_sales_usd, 0) AS program_per_aet_sales_usd_coalesced,
            COALESCE(program_per_aet_viewproduct, 0) AS program_per_aet_viewproduct_coalesced,
            COALESCE(program_per_lead_timestamp_add_to_cart, 0) AS program_per_lead_timestamp_add_to_cart_coalesced,
            COALESCE(program_per_lead_timestamp_conversions, 0) AS program_per_lead_timestamp_conversions_coalesced,
            COALESCE(program_per_lead_timestamp_sales, 0) AS program_per_lead_timestamp_sales_coalesced,
            COALESCE(program_per_lead_timestamp_sales_usd, 0) AS program_per_lead_timestamp_sales_usd_coalesced,
            COALESCE(program_per_lead_timestamp_viewproduct, 0) AS program_per_lead_timestamp_viewproduct_coalesced
        FROM
            reporting.os_audience_targeting_report AS atr
        WHERE
            atr.client_id = '__CLIENT_ID__'
            AND (
            (atr.date) BETWEEN '__START_DATE_1__' AND '__END_DATE_1__'
            OR (atr.date) BETWEEN '__START_DATE_2__' AND '__END_DATE_2__'
            )
    ),
    atr_data AS (
        SELECT
            mcd.marketing_campaign_id AS marketing_campaign_id,
            mcd.alias AS campaign_name,
            ctm.target_name AS audience_name,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_1__' AND '__END_DATE_1__' THEN atr.clicks_coalesced ELSE 0 END) AS clicks,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_1__' AND '__END_DATE_1__' THEN atr.cost_coalesced ELSE 0 END) AS cost,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_1__' AND '__END_DATE_1__' THEN atr.cost_usd_coalesced ELSE 0 END) AS cost_usd,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_1__' AND '__END_DATE_1__' THEN atr.impressions_coalesced ELSE 0 END) AS impressions,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_1__' AND '__END_DATE_1__' THEN atr.program_per_aet_add_to_cart_coalesced ELSE 0 END) AS program_per_aet_add_to_cart,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_1__' AND '__END_DATE_1__' THEN atr.program_per_aet_conversions_coalesced ELSE 0 END) AS program_per_aet_conversions,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_1__' AND '__END_DATE_1__' THEN atr.program_per_aet_sales_coalesced ELSE 0 END) AS program_per_aet_sales,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_1__' AND '__END_DATE_1__' THEN atr.program_per_aet_sales_usd_coalesced ELSE 0 END) AS program_per_aet_sales_usd,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_1__' AND '__END_DATE_1__' THEN atr.program_per_aet_viewproduct_coalesced ELSE 0 END) AS program_per_aet_viewproduct,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_1__' AND '__END_DATE_1__' THEN atr.program_per_lead_timestamp_add_to_cart_coalesced ELSE 0 END) AS program_per_lead_timestamp_add_to_cart,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_1__' AND '__END_DATE_1__' THEN atr.program_per_lead_timestamp_conversions_coalesced ELSE 0 END) AS program_per_lead_timestamp_conversions,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_1__' AND '__END_DATE_1__' THEN atr.program_per_lead_timestamp_sales_coalesced ELSE 0 END) AS program_per_lead_timestamp_sales,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_1__' AND '__END_DATE_1__' THEN atr.program_per_lead_timestamp_sales_usd_coalesced ELSE 0 END) AS program_per_lead_timestamp_sales_usd,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_1__' AND '__END_DATE_1__' THEN atr.program_per_lead_timestamp_viewproduct_coalesced ELSE 0 END) AS program_per_lead_timestamp_viewproduct,
            COUNT(DISTINCT CASE WHEN (atr.date) BETWEEN '__START_DATE_1__' AND '__END_DATE_1__' THEN atr.campaign_id END) AS campaign_count,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_2__' AND '__END_DATE_2__' THEN atr.clicks_coalesced ELSE 0 END) AS clicks_prev,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_2__' AND '__END_DATE_2__' THEN atr.cost_coalesced ELSE 0 END) AS cost_prev,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_2__' AND '__END_DATE_2__' THEN atr.cost_usd_coalesced ELSE 0 END) AS cost_usd_prev,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_2__' AND '__END_DATE_2__' THEN atr.impressions_coalesced ELSE 0 END) AS impressions_prev,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_2__' AND '__END_DATE_2__' THEN atr.program_per_aet_add_to_cart_coalesced ELSE 0 END) AS program_per_aet_add_to_cart_prev,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_2__' AND '__END_DATE_2__' THEN atr.program_per_aet_conversions_coalesced ELSE 0 END) AS program_per_aet_conversions_prev,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_2__' AND '__END_DATE_2__' THEN atr.program_per_aet_sales_coalesced ELSE 0 END) AS program_per_aet_sales_prev,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_2__' AND '__END_DATE_2__' THEN atr.program_per_aet_sales_usd_coalesced ELSE 0 END) AS program_per_aet_sales_usd_prev,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_2__' AND '__END_DATE_2__' THEN atr.program_per_aet_viewproduct_coalesced ELSE 0 END) AS program_per_aet_viewproduct_prev,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_2__' AND '__END_DATE_2__' THEN atr.program_per_lead_timestamp_add_to_cart_coalesced ELSE 0 END) AS program_per_lead_timestamp_add_to_cart_prev,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_2__' AND '__END_DATE_2__' THEN atr.program_per_lead_timestamp_conversions_coalesced ELSE 0 END) AS program_per_lead_timestamp_conversions_prev,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_2__' AND '__END_DATE_2__' THEN atr.program_per_lead_timestamp_sales_coalesced ELSE 0 END) AS program_per_lead_timestamp_sales_prev,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_2__' AND '__END_DATE_2__' THEN atr.program_per_lead_timestamp_sales_usd_coalesced ELSE 0 END) AS program_per_lead_timestamp_sales_usd_prev,
            SUM(CASE WHEN (atr.date) BETWEEN '__START_DATE_2__' AND '__END_DATE_2__' THEN atr.program_per_lead_timestamp_viewproduct_coalesced ELSE 0 END) AS program_per_lead_timestamp_viewproduct_prev,
            COUNT(DISTINCT CASE WHEN (atr.date) BETWEEN '__START_DATE_2__' AND '__END_DATE_2__' THEN atr.campaign_id END) AS campaign_count_prev
        FROM
        filtered_atr AS atr
        JOIN
        reporting.agencies AS ag
        ON atr.marketplace_client_id = ag.marketplace_client_id
        JOIN
        reporting.os_ads_db_campaign_targeting_mapping AS ctm
        ON atr.campaign_id = SAFE_CAST(ctm.campaign_id AS STRING)
            AND atr.audience_cluster_id = ctm.target_value
            AND atr.client_id = SAFE_CAST(ctm.client_id AS STRING)
            AND ctm.target_type = 'AUDIENCE'
        JOIN
        reporting.campaign_tagging_data AS ctd
        ON atr.campaign_id = ctd.campaign_id
            AND atr.client_id = ctd.client_id
        JOIN
        reporting.marketing_campaign_dimensions AS mcd
        ON ctd.marketing_campaign_id = mcd.marketing_campaign_id
            AND atr.client_id = mcd.client_id
        WHERE
        ag.agency_id = '__AGENCY_ID__'
        GROUP BY
        marketing_campaign_id,
        campaign_name,
        audience_name
        ORDER BY
        marketing_campaign_id,
        campaign_name,
        audience_name
    )
SELECT 
    atr_data.marketing_campaign_id,
    atr_data.campaign_name,
    atr_data.audience_name,
    SUM(atr_data.clicks) AS clicks,
    SUM(atr_data.cost) AS cost,
    SUM(atr_data.cost_usd) AS cost_usd,
    SUM(atr_data.impressions) AS impressions,
    SUM(atr_data.program_per_aet_add_to_cart) AS program_per_aet_add_to_cart,
    SUM(atr_data.program_per_aet_conversions) AS program_per_aet_conversions,
    SUM(atr_data.program_per_aet_sales) AS program_per_aet_sales,
    SUM(atr_data.program_per_aet_sales_usd) AS program_per_aet_sales_usd,
    SUM(atr_data.program_per_aet_viewproduct) AS program_per_aet_viewproduct,
    SUM(atr_data.program_per_lead_timestamp_add_to_cart) AS program_per_lead_timestamp_add_to_cart,
    SUM(atr_data.program_per_lead_timestamp_conversions) AS program_per_lead_timestamp_conversions,
    SUM(atr_data.program_per_lead_timestamp_sales) AS program_per_lead_timestamp_sales,
    SUM(atr_data.program_per_lead_timestamp_sales_usd) AS program_per_lead_timestamp_sales_usd,
    SUM(atr_data.program_per_lead_timestamp_viewproduct) AS program_per_lead_timestamp_viewproduct,
    SUM(atr_data.campaign_count) AS campaign_count,
    COALESCE(SAFE_DIVIDE(SUM(atr_data.clicks), SUM(atr_data.impressions)) * 100, 0) AS ctr,
    COALESCE(SAFE_DIVIDE(SUM(atr_data.cost), SUM(atr_data.clicks)), 0) AS cpc,
    COALESCE(SAFE_DIVIDE(SUM(atr_data.cost), SUM(atr_data.impressions)) * 1000, 0) AS cpm,
    COALESCE(SAFE_DIVIDE(SUM(atr_data.program_per_aet_sales), SUM(atr_data.cost)), 0) AS program_per_aet_roi,
    COALESCE(SAFE_DIVIDE(SUM(atr_data.program_per_lead_timestamp_sales), SUM(atr_data.cost)), 0) AS program_per_lead_timestamp_roi,
    SUM(atr_data.clicks_prev) AS clicks_prev,
    SUM(atr_data.cost_prev) AS cost_prev,
    SUM(atr_data.cost_usd_prev) AS cost_usd_prev,
    SUM(atr_data.impressions_prev) AS impressions_prev,
    SUM(atr_data.program_per_aet_add_to_cart_prev) AS program_per_aet_add_to_cart_prev,
    SUM(atr_data.program_per_aet_conversions_prev) AS program_per_aet_conversions_prev,
    SUM(atr_data.program_per_aet_sales_prev) AS program_per_aet_sales_prev,
    SUM(atr_data.program_per_aet_sales_usd_prev) AS program_per_aet_sales_usd_prev,
    SUM(atr_data.program_per_aet_viewproduct_prev) AS program_per_aet_viewproduct_prev,
    SUM(atr_data.program_per_lead_timestamp_add_to_cart_prev) AS program_per_lead_timestamp_add_to_cart_prev,
    SUM(atr_data.program_per_lead_timestamp_conversions_prev) AS program_per_lead_timestamp_conversions_prev,
    SUM(atr_data.program_per_lead_timestamp_sales_prev) AS program_per_lead_timestamp_sales_prev,
    SUM(atr_data.program_per_lead_timestamp_sales_usd_prev) AS program_per_lead_timestamp_sales_usd_prev,
    SUM(atr_data.program_per_lead_timestamp_viewproduct_prev) AS program_per_lead_timestamp_viewproduct_prev,
    SUM(atr_data.campaign_count_prev) AS campaign_count_prev,
    COALESCE(SAFE_DIVIDE(SUM(atr_data.clicks_prev), SUM(atr_data.impressions_prev)) * 100, 0) AS ctr_prev,
    COALESCE(SAFE_DIVIDE(SUM(atr_data.cost_prev), SUM(atr_data.clicks_prev)), 0) AS cpc_prev,
    COALESCE(SAFE_DIVIDE(SUM(atr_data.cost_prev), SUM(atr_data.impressions_prev)) * 1000, 0) AS cpm_prev,
    COALESCE(SAFE_DIVIDE(SUM(atr_data.program_per_aet_sales_prev), SUM(atr_data.cost_prev)), 0) AS program_per_aet_roi_prev,
    COALESCE(SAFE_DIVIDE(SUM(atr_data.program_per_lead_timestamp_sales_prev), SUM(atr_data.cost_prev)), 0) AS program_per_lead_timestamp_roi_prev,
    (SUM(atr_data.clicks) - SUM(atr_data.clicks_prev)) AS clicks_change,
    (SUM(atr_data.cost) - SUM(atr_data.cost_prev)) AS cost_change,
    (SUM(atr_data.cost_usd) - SUM(atr_data.cost_usd_prev)) AS cost_usd_change,
    (SUM(atr_data.impressions) - SUM(atr_data.impressions_prev)) AS impressions_change,
    (SUM(atr_data.program_per_aet_add_to_cart) - SUM(atr_data.program_per_aet_add_to_cart_prev)) AS program_per_aet_add_to_cart_change,
    (SUM(atr_data.program_per_aet_conversions) - SUM(atr_data.program_per_aet_conversions_prev)) AS program_per_aet_conversions_change,
    (SUM(atr_data.program_per_aet_sales) - SUM(atr_data.program_per_aet_sales_prev)) AS program_per_aet_sales_change,
    (SUM(atr_data.program_per_aet_sales_usd) - SUM(atr_data.program_per_aet_sales_usd_prev)) AS program_per_aet_sales_usd_change,
    (SUM(atr_data.program_per_aet_viewproduct) - SUM(atr_data.program_per_aet_viewproduct_prev)) AS program_per_aet_viewproduct_change,
    (SUM(atr_data.program_per_lead_timestamp_add_to_cart) - SUM(atr_data.program_per_lead_timestamp_add_to_cart_prev)) AS program_per_lead_timestamp_add_to_cart_change,
    (SUM(atr_data.program_per_lead_timestamp_conversions) - SUM(atr_data.program_per_lead_timestamp_conversions_prev)) AS program_per_lead_timestamp_conversions_change,
    (SUM(atr_data.program_per_lead_timestamp_sales) - SUM(atr_data.program_per_lead_timestamp_sales_prev)) AS program_per_lead_timestamp_sales_change,
    (SUM(atr_data.program_per_lead_timestamp_sales_usd) - SUM(atr_data.program_per_lead_timestamp_sales_usd_prev)) AS program_per_lead_timestamp_sales_usd_change,
    (SUM(atr_data.program_per_lead_timestamp_viewproduct) - SUM(atr_data.program_per_lead_timestamp_viewproduct_prev)) AS program_per_lead_timestamp_viewproduct_change,
    (SUM(atr_data.campaign_count) - SUM(atr_data.campaign_count_prev)) AS campaign_count_change,
    COALESCE(
        (COALESCE(SAFE_DIVIDE(SUM(atr_data.clicks), SUM(atr_data.impressions)) * 100, 0) - COALESCE(SAFE_DIVIDE(SUM(atr_data.clicks_prev), SUM(atr_data.impressions_prev)) * 100, 0)),
        0
    ) AS ctr_change,
    COALESCE(
        (COALESCE(SAFE_DIVIDE(SUM(atr_data.cost), SUM(atr_data.clicks)), 0) - COALESCE(SAFE_DIVIDE(SUM(atr_data.cost_prev), SUM(atr_data.clicks_prev)), 0)),
        0
    ) AS cpc_change,
    COALESCE(
        (COALESCE(SAFE_DIVIDE(SUM(atr_data.cost), SUM(atr_data.impressions)) * 1000, 0) - COALESCE(SAFE_DIVIDE(SUM(atr_data.cost_prev), SUM(atr_data.impressions_prev)) * 1000, 0)),
        0
    ) AS cpm_change,
    COALESCE(
        (COALESCE(SAFE_DIVIDE(SUM(atr_data.program_per_aet_sales), SUM(atr_data.cost)), 0) - COALESCE(SAFE_DIVIDE(SUM(atr_data.program_per_aet_sales_prev), SUM(atr_data.cost_prev)), 0)),
        0
    ) AS program_per_aet_roi_change,
    COALESCE(
        (COALESCE(SAFE_DIVIDE(SUM(atr_data.program_per_lead_timestamp_sales), SUM(atr_data.cost)), 0) - COALESCE(SAFE_DIVIDE(SUM(atr_data.program_per_lead_timestamp_sales_prev), SUM(atr_data.cost_prev)), 0)),
        0
    ) AS program_per_lead_timestamp_roi_change,
    COALESCE(
        SAFE_DIVIDE(
            (SUM(atr_data.clicks) - SUM(atr_data.clicks_prev)) * 100.0,
            COALESCE(NULLIF(SUM(atr_data.clicks_prev), 0), 0)
        ),
        0
    ) AS clicks_pct_change,
    COALESCE(
        SAFE_DIVIDE(
            (SUM(atr_data.cost) - SUM(atr_data.cost_prev)) * 100.0,
            COALESCE(NULLIF(SUM(atr_data.cost_prev), 0), 0)
        ),
        0
    ) AS cost_pct_change,
    COALESCE(
        SAFE_DIVIDE(
            (SUM(atr_data.cost_usd) - SUM(atr_data.cost_usd_prev)) * 100.0,
            COALESCE(NULLIF(SUM(atr_data.cost_usd_prev), 0), 0)
        ),
        0
    ) AS cost_usd_pct_change,
    COALESCE(
        SAFE_DIVIDE(
            (SUM(atr_data.impressions) - SUM(atr_data.impressions_prev)) * 100.0,
            COALESCE(NULLIF(SUM(atr_data.impressions_prev), 0), 0)
        ),
        0
    ) AS impressions_pct_change,
    COALESCE(
        SAFE_DIVIDE(
            (SUM(atr_data.program_per_aet_add_to_cart) - SUM(atr_data.program_per_aet_add_to_cart_prev)) * 100.0,
            COALESCE(NULLIF(SUM(atr_data.program_per_aet_add_to_cart_prev), 0), 0)
        ),
        0
    ) AS program_per_aet_add_to_cart_pct_change,
    COALESCE(
        SAFE_DIVIDE(
            (SUM(atr_data.program_per_aet_conversions) - SUM(atr_data.program_per_aet_conversions_prev)) * 100.0,
            COALESCE(NULLIF(SUM(atr_data.program_per_aet_conversions_prev), 0), 0)
        ),
        0
    ) AS program_per_aet_conversions_pct_change,
    COALESCE(
        SAFE_DIVIDE(
            (SUM(atr_data.program_per_aet_sales) - SUM(atr_data.program_per_aet_sales_prev)) * 100.0,
            COALESCE(NULLIF(SUM(atr_data.program_per_aet_sales_prev), 0), 0)
        ),
        0
    ) AS program_per_aet_sales_pct_change,
    COALESCE(
        SAFE_DIVIDE(
            (SUM(atr_data.program_per_aet_sales_usd) - SUM(atr_data.program_per_aet_sales_usd_prev)) * 100.0,
            COALESCE(NULLIF(SUM(atr_data.program_per_aet_sales_usd_prev), 0), 0)
        ),
        0
    ) AS program_per_aet_sales_usd_pct_change,
    COALESCE(
        SAFE_DIVIDE(
            (SUM(atr_data.program_per_aet_viewproduct) - SUM(atr_data.program_per_aet_viewproduct_prev)) * 100.0,
            COALESCE(NULLIF(SUM(atr_data.program_per_aet_viewproduct_prev), 0), 0)
        ),
        0
    ) AS program_per_aet_viewproduct_pct_change,
    COALESCE(
        SAFE_DIVIDE(
            (SUM(atr_data.program_per_lead_timestamp_add_to_cart) - SUM(atr_data.program_per_lead_timestamp_add_to_cart_prev)) * 100.0,
            COALESCE(NULLIF(SUM(atr_data.program_per_lead_timestamp_add_to_cart_prev), 0), 0)
        ),
        0
    ) AS program_per_lead_timestamp_add_to_cart_pct_change,
    COALESCE(
        SAFE_DIVIDE(
            (SUM(atr_data.program_per_lead_timestamp_conversions) - SUM(atr_data.program_per_lead_timestamp_conversions_prev)) * 100.0,
            COALESCE(NULLIF(SUM(atr_data.program_per_lead_timestamp_conversions_prev), 0), 0)
        ),
        0
    ) AS program_per_lead_timestamp_conversions_pct_change,
    COALESCE(
        SAFE_DIVIDE(
            (SUM(atr_data.program_per_lead_timestamp_sales) - SUM(atr_data.program_per_lead_timestamp_sales_prev)) * 100.0,
            COALESCE(NULLIF(SUM(atr_data.program_per_lead_timestamp_sales_prev), 0), 0)
        ),
        0
    ) AS program_per_lead_timestamp_sales_pct_change,
    COALESCE(
        SAFE_DIVIDE(
            (SUM(atr_data.program_per_lead_timestamp_sales_usd) - SUM(atr_data.program_per_lead_timestamp_sales_usd_prev)) * 100.0,
            COALESCE(NULLIF(SUM(atr_data.program_per_lead_timestamp_sales_usd_prev), 0), 0)
        ),
        0
    ) AS program_per_lead_timestamp_sales_usd_pct_change,
    COALESCE(
        SAFE_DIVIDE(
            (SUM(atr_data.program_per_lead_timestamp_viewproduct) - SUM(atr_data.program_per_lead_timestamp_viewproduct_prev)) * 100.0,
            COALESCE(NULLIF(SUM(atr_data.program_per_lead_timestamp_viewproduct_prev), 0), 0)
        ),
        0
    ) AS program_per_lead_timestamp_viewproduct_pct_change,
    COALESCE(
        SAFE_DIVIDE(
            (SUM(atr_data.campaign_count) - SUM(atr_data.campaign_count_prev)) * 100.0,
            COALESCE(NULLIF(SUM(atr_data.campaign_count_prev), 0), 0)
        ),
        0
    ) AS campaign_count_pct_change,
    COALESCE(
        SAFE_DIVIDE(
            (COALESCE(SAFE_DIVIDE(SUM(atr_data.clicks), SUM(atr_data.impressions)) * 100, 0) - COALESCE(SAFE_DIVIDE(SUM(atr_data.clicks_prev), SUM(atr_data.impressions_prev)) * 100, 0)) * 100.0,
            COALESCE(NULLIF(COALESCE(SAFE_DIVIDE(SUM(atr_data.clicks_prev), SUM(atr_data.impressions_prev)) * 100, 0), 0), 0)
        ),
        0
    ) AS ctr_pct_change,
    COALESCE(
        SAFE_DIVIDE(
            (COALESCE(SAFE_DIVIDE(SUM(atr_data.cost), SUM(atr_data.clicks)), 0) - COALESCE(SAFE_DIVIDE(SUM(atr_data.cost_prev), SUM(atr_data.clicks_prev)), 0)) * 100.0,
            COALESCE(NULLIF(COALESCE(SAFE_DIVIDE(SUM(atr_data.cost_prev), SUM(atr_data.clicks_prev)), 0), 0), 0)
        ),
        0
    ) AS cpc_pct_change,
    COALESCE(
        SAFE_DIVIDE(
            (COALESCE(SAFE_DIVIDE(SUM(atr_data.cost), SUM(atr_data.impressions)) * 1000, 0) - COALESCE(SAFE_DIVIDE(SUM(atr_data.cost_prev), SUM(atr_data.impressions_prev)) * 1000, 0)) * 100.0,
            COALESCE(NULLIF(COALESCE(SAFE_DIVIDE(SUM(atr_data.cost_prev), SUM(atr_data.impressions_prev)) * 1000, 0), 0), 0)
        ),
        0
    ) AS cpm_pct_change,
    COALESCE(
        SAFE_DIVIDE(
            (COALESCE(SAFE_DIVIDE(SUM(atr_data.program_per_aet_sales), SUM(atr_data.cost)), 0) - COALESCE(SAFE_DIVIDE(SUM(atr_data.program_per_aet_sales_prev), SUM(atr_data.cost_prev)), 0)) * 100.0,
            COALESCE(NULLIF(COALESCE(SAFE_DIVIDE(SUM(atr_data.program_per_aet_sales_prev), SUM(atr_data.cost_prev)), 0), 0), 0)
        ),
        0
    ) AS program_per_aet_roi_pct_change,
    COALESCE(
        SAFE_DIVIDE(
            (COALESCE(SAFE_DIVIDE(SUM(atr_data.program_per_lead_timestamp_sales), SUM(atr_data.cost)), 0) - COALESCE(SAFE_DIVIDE(SUM(atr_data.program_per_lead_timestamp_sales_prev), SUM(atr_data.cost_prev)), 0)) * 100.0,
            COALESCE(NULLIF(COALESCE(SAFE_DIVIDE(SUM(atr_data.program_per_lead_timestamp_sales_prev), SUM(atr_data.cost_prev)), 0), 0), 0)
        ),
        0
    ) AS program_per_lead_timestamp_roi_pct_change
FROM atr_data
WHERE 
    marketing_campaign_id IS NOT NULL
    AND __FILTER__
    AND __ADDITIONAL_FILTER_1__
GROUP BY __ATTRIBUTES_GROUP_BY__ 
ORDER BY __ATTRIBUTES_ORDER_BY__ 
LIMIT __LIMIT__ 
OFFSET __OFFSET__;
