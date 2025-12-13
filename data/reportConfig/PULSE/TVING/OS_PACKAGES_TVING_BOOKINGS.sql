SELECT 
  data.id AS id, 
  data.name AS name, 
  data.brand AS brand, 
  data.adAccount AS adAccount, 
  data.cost AS cost, 
  data.clientId AS clientId, 
  data.bookingStatus AS bookingStatus, 
  data.approvalStatus AS approvalStatus, 
  data.deliveryStatus AS deliveryStatus, 
  data.bookingStatusPriority AS bookingStatusPriority, 
  data.deliveryStatusPriority AS deliveryStatusPriority, 
  data.approvalStatusPriority AS approvalStatusPriority, 
  data.creationDate AS creationDate, 
  `data`.`lastUpdated` AS lastUpdated, 
  data.startDate AS startDate, 
  data.endDate AS endDate, 
  data.metadata AS metadata, 
  data.commentedFrom AS commentedFrom, 
  data.lastCommentTime AS lastCommentTime, 
  data.commentedBy AS commentedBy, 
  data.numberOfPackages AS numberOfPackages, 
  data.numberOfCampaignTemplates AS numberOfCampaignTemplates, 
  (
    data.totalNumberOfCampaignTemplates
  ) AS totalNumberOfCampaignTemplates 
FROM 
  (
    SELECT 
      bookings.agency_id AS agencyId, 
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
      bookings.creation_date AS creationDate, 
      bookings.metadata AS metadata, 
      bookings.metadata ->> '$.commented_from' AS commentedFrom, 
      bookings.metadata ->> '$.last_comment_time' AS lastCommentTime, 
      bookings.metadata ->> '$.user_id' AS commentedBy, 
      COUNT(DISTINCT btp.package_id) AS numberOfPackages, 
      COUNT(
        DISTINCT ptctm.campaign_template_id
      ) AS numberOfCampaignTemplates, 
      COUNT(ptctm.campaign_template_id) AS totalNumberOfCampaignTemplates, 
      MIN(btp.package_start_date) AS startDate, 
      MAX(btp.package_end_date) AS endDate 
    FROM 
      os_package_db.bookings 
      LEFT JOIN os_package_db.bookings_to_packages_mapping btp ON bookings.id = btp.booking_id 
      AND bookings.agency_id = btp.agency_id 
      AND btp.is_deleted = 0 
      AND btp.is_active = 1 
      LEFT JOIN os_package_db.packages_to_campaign_template_mapping ptctm ON ptctm.package_id = btp.package_id 
      AND ptctm.agency_id = btp.agency_id 
      AND ptctm.is_active = 1 
      AND ptctm.is_deleted = 0 
      JOIN hades_db.entity ON entity.entity_id = os_package_db.bookings.client_id 
      AND entity.agency_id = bookings.agency_id 
      JOIN os_package_db.status_types st1 ON bookings.status_type_id = st1.id 
      JOIN os_package_db.approval_status_types st2 ON bookings.approval_status_type_id = st2.id 
      JOIN os_package_db.delivery_status_types st3 ON bookings.delivery_status_type_id = st3.id 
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
  ) as data 
WHERE 
  data.agencyId = 1 
  AND lower(data.startDate) >=  "2024-06-28 15:00:00" AND lower(data.endDate) <= "2024-07-26 15:00:00" GROUP BY 1 , 2 , 3 , 4 , 5 , 6 , 7 , 8 , 9 , 10 , 11 , 12 , 13 , 14 , 15 , 16 , 17 , 18 , 19 , 20  ORDER BY lastUpdated DESC LIMIT 20 offset 0
