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
    data.packageId AS packageId,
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
            btp.package_id AS packageId,
            bookings.creation_date AS creationDate,
            COUNT(DISTINCT btp1.package_id) AS numberOfPackages,
            MIN(btp.package_start_date) AS startDate,
            MAX(btp.package_end_date) AS endDate,
            COUNT(DISTINCT ptctm1.campaign_template_id) AS numberOfCampaignTemplates,
            COUNT(DISTINCT creatives.id) AS numberOfCreatives
        FROM
            bookings
            LEFT JOIN bookings_to_packages_mapping btp ON bookings.id = btp.booking_id
            AND bookings.agency_id = btp.agency_id
            AND btp.is_deleted = 0
            AND btp.is_active = 1
            LEFT JOIN bookings_to_packages_mapping btp1 ON btp.booking_id = btp1.booking_id
            AND btp.agency_id = btp1.agency_id
            AND btp1.is_deleted = 0
            AND btp1.is_active = 1
            LEFT JOIN packages_to_campaign_template_mapping ptctm ON ptctm.package_id = btp.package_id
            AND ptctm.is_active = 1
            AND ptctm.is_deleted = 0
            LEFT JOIN packages_to_campaign_template_mapping ptctm1 ON ptctm1.package_id = btp1.package_id
            AND ptctm1.agency_id = btp1.agency_id
            AND ptctm1.is_active = 1
            AND ptctm1.is_deleted = 0
            LEFT JOIN creatives ON creatives.booking_id = bookings.id
            AND creatives.agency_id = bookings.agency_id
            AND creatives.is_deleted = 0
            JOIN hades_db.entity on entity.id = bookings.client_id
            AND entity.is_deleted = 0
            LEFT JOIN status_types st1 ON bookings.status_type_id = st1.id
            LEFT JOIN status_types st2 ON bookings.approval_status_type_id = st2.id
            LEFT JOIN delivery_status_types st3 ON bookings.delivery_status_type_id = st3.id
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
    AND data.packageId = 48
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