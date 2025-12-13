SELECT 
  creatives.id AS id, 
  creatives.agency_id AS agencyId, 
  creatives.booking_id AS bookingId, 
  bookings.name AS bookingName, 
  creatives.budget_configurations AS budgetConfigurations, 
  creatives.tagged_to AS taggedTo, 
  CASE WHEN creatives.tagged_to IN ('PACKAGE', 'CAMPAIGN_TEMPLATE') THEN ptctm.package_id ELSE NULL END AS packageId, 
  CASE WHEN creatives.tagged_to IN ('PACKAGE', 'CAMPAIGN_TEMPLATE') THEN packages.name ELSE NULL END AS packageName, 
  CASE WHEN creatives.tagged_to = 'CAMPAIGN_TEMPLATE' THEN ptctm.campaign_template_id ELSE NULL END AS campaignTemplateId, 
  CASE WHEN creatives.tagged_to = 'CAMPAIGN_TEMPLATE' THEN campaign_templates.name ELSE NULL END AS campaignTemplateName, 
  creatives.transcoding_status AS transcodingStatus, 
  creatives.name AS name, 
  creatives.client_id AS clientId, 
  creatives.description AS description, 
  creatives.landing_url_configurations AS landingUrlConfigurations, 
  creatives.creative_configurations AS creativeConfigurations, 
  creatives.ad_scheduling_configurations AS adSchedulingConfigurations, 
  creatives.vendor_creative_id AS vendorCreativeId, 
  creatives.tracking_configurations AS trackingConfigurations, 
  creatives.ui_configurations AS uiConfigurations, 
  creatives.metadata AS metadata, 
  creative_status.name AS creativeStatus, 
  creatives.vendor_creative_configurations -> '$.transcodingInfo' AS transcodingInfo 
FROM 
  creatives 
  JOIN status_types AS creative_status ON creatives.status_type_id = creative_status.id 
  JOIN bookings_to_packages_mapping btpm ON btpm.booking_id = creatives.booking_id 
  AND btpm.is_deleted = 0 
  AND btpm.is_active = 1 
  JOIN packages_to_campaign_template_mapping ptctm ON ptctm.package_id = btpm.package_id 
  AND ptctm.is_active = 1 
  AND ptctm.is_deleted = 0 
  AND (
    (creatives.tagged_to = 'BOOKING') 
    OR (
      creatives.tagged_to = 'PACKAGE' 
      AND creatives.tagged_id = btpm.id
    ) 
    OR (
      creatives.tagged_to = 'CAMPAIGN_TEMPLATE' 
      AND creatives.tagged_id = ptctm.id
    )
  ) 
  JOIN bookings ON bookings.id = creatives.booking_id 
  JOIN packages ON packages.id = btpm.package_id 
  JOIN campaign_templates ON campaign_templates.id = ptctm.campaign_template_id 
WHERE 
  creatives.client_id = __CLIENT_ID__ 
  AND creatives.agency_id = 1 
  AND creatives.is_deleted = 0 
  AND creatives.booking_id = 236 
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
  23 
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
  23 
LIMIT 
  100 offset 0
