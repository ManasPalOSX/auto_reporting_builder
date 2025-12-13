SELECT
    tving_oms_dimensions.booking_id AS booking_id,
    tving_oms_dimensions.booking_name AS booking_name,
    lrf.dimension_type AS dimension_type,
    lrf.dimension_value AS dimension_value,
    lrf.reach AS lifetime_reach,
    lrf.total_impressions AS total_impressions,
    lrf.dimension_value AS age,
    rrf.daily_reach_data AS daily_reach_data
FROM
    `prj-onlinesales-prod-01.reporting.tving_oms_lifetime_reach_facts` lrf
    LEFT JOIN (
        SELECT
            rrf.booking_id AS booking_id,
            rrf.client_id AS client_id,
            rrf.dimension_value AS dimension_value,
            rrf.dimension_type AS dimension_type,
            TO_JSON_STRING (
                ARRAY_AGG (
                    CASE
                        WHEN rrf.date IS NULL THEN NULL
                        ELSE STRUCT (rrf.date AS date, rrf.reach AS reach)
                    END
                )
            ) AS daily_reach_data
        FROM
            `prj-onlinesales-prod-01.reporting.tving_oms_reach_facts` rrf,
            `prj-onlinesales-prod-01.reporting.marketplace_clients` marketplace_clients
        WHERE
            marketplace_clients.agency_id = '388'
            AND rrf.date >= DATE_SUB (
                CURRENT_DATE(marketplace_clients.timezone),
                INTERVAL 7 DAY
            )
            AND rrf.date < CURRENT_DATE(marketplace_clients.timezone)
        GROUP BY
            1,
            2,
            3,
            4
    ) rrf ON lrf.booking_id = rrf.booking_id
    AND lrf.client_id = rrf.client_id
    AND lrf.dimension_value = rrf.dimension_value
    AND lrf.dimension_type = rrf.dimension_type
    JOIN `prj-onlinesales-prod-01.reporting.tving_oms_dimensions` tving_oms_dimensions ON tving_oms_dimensions.client_id = lrf.client_id
    AND tving_oms_dimensions.booking_id = lrf.booking_id
    JOIN `prj-onlinesales-prod-01.reporting.clients` clients ON tving_oms_dimensions.client_id = clients.client_id
WHERE
    tving_oms_dimensions.agency_id = '388'
    AND tving_oms_dimensions.client_id = '10064277'
    AND lower(lrf.dimension_type) IN ("age")
GROUP BY
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8
ORDER BY
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8
LIMIT
    100
offset
    0