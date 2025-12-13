SELECT
    data.id AS id,
    data.brand AS brand,
    data.cost AS cost,
    data.name AS name,
    data.bookingStatus AS bookingStatus,
    data.approvalStatus AS approvalStatus,
    data.deliveryStatus AS deliveryStatus,
    data.bookingStatusPriority AS bookingStatusPriority,
    data.approvalStatusPriority AS approvalStatusPriority,
    data.deliveryStatusPriority AS deliveryStatusPriority,
    data.adAccount AS adAccount,
    data.clientId AS clientId,
    data.lastUpdated AS lastUpdated,
    data.campaignTemplateId AS campaignTemplateId,
    data.creationDate AS creationDate,
    data.startDate AS startDate,
    data.endDate AS endDate,
    data.numberOfPackages AS numberOfPackages,
    data.numberOfCampaignTemplates AS numberOfCampaignTemplates,
    data.numberOfCreatives AS numberOfCreatives
FROM
    (
        SELECT
            bookings.agency_id,
            bookings.id AS id,
            bookings.custom_configuration ->> '$.brand.title' AS brand,
            bookings.budget_configuration ->> '$.budget' AS cost,
            bookings.name AS name,
            st1.name AS bookingStatus,
            st2.name AS approvalStatus,
            st3.name AS deliveryStatus,
            st1.priority AS bookingStatusPriority,
            st2.priority AS approvalStatusPriority,
            st3.priority AS deliveryStatusPriority,
            entity.entity_alias AS adAccount,
            bookings.client_id AS clientId,
            bookings.last_update AS lastUpdated,
            ptctm.campaign_template_id AS campaignTemplateId,
            bookings.creation_date AS creationDate,
            COUNT(DISTINCT btp.package_id) AS numberOfPackages,
            COUNT(DISTINCT ptctm1.campaign_template_id) AS numberOfCampaignTemplates,
            COUNT(DISTINCT creatives.id) AS numberOfCreatives,
            MIN(btp.package_start_date) AS startDate,
            MAX(btp.package_end_date) AS endDate
        FROM
            bookings
            JOIN bookings_to_packages_mapping btp ON bookings.id = btp.booking_id
            AND bookings.agency_id = btp.agency_id
            AND btp.is_deleted = 0
            AND btp.is_active = 1
            LEFT JOIN packages_to_campaign_template_mapping ptctm ON ptctm.package_id = btp.package_id
            AND ptctm.agency_id = btp.agency_id
            AND ptctm.is_active = 1
            AND ptctm.is_deleted = 0
            LEFT JOIN packages_to_campaign_template_mapping ptctm1 ON ptctm.package_id = ptctm1.package_id
            AND ptctm1.agency_id = ptctm.agency_id
            AND ptctm1.is_active = 1
            AND ptctm1.is_deleted = 0
            LEFT JOIN creatives ON creatives.booking_id = bookings.id
            AND creatives.agency_id = bookings.agency_id
            AND creatives.is_deleted = 0
            JOIN hades_db.entity on entity.id = bookings.client_id
            AND entity.is_deleted = 0
            JOIN status_types st1 ON bookings.status_type_id = st1.id
            JOIN status_types st2 ON bookings.approval_status_type_id = st2.id
            JOIN delivery_status_types st3 ON bookings.delivery_status_type_id = st3.id
        WHERE
            bookings.agency_id = 1
            AND bookings.is_deleted = 0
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
            16
    ) AS data
WHERE
    data.agency_id = 1
    AND data.campaignTemplateId = 59
    AND lower(data.startDate) >= "2024-06-28 15:00:00"
    AND lower(data.endDate) <= "2024-07-26 15:00:00"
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
    17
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
    17
LIMIT
    20
offset
    0