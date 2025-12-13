SELECT 
  packages.id AS id, 
  packages.name AS name, 
  packages.booking_start_date AS bookingStartDate, 
  packages.booking_end_date AS bookingEndDate, 
  packages.package_budget_configurations -> '$.type' AS productType, 
  packages.package_budget_configurations -> '$.typeConfig.pricePerPackage' AS costPerPackage, 
  package_status.name AS packageStatus, 
  COUNT(
    DISTINCT packages_access_control_rules.id
  ) AS noOfMediaReps, 
  COUNT(
    DISTINCT ptctm.campaign_template_id
  ) AS noOfCampaignTemplates, 
  COUNT(DISTINCT btp1.booking_id) AS noOfOrders, 
  GROUP_CONCAT(
    DISTINCT packages_access_control_rules.rule_value
  ) AS mediaReps 
FROM 
  packages 
  JOIN packages_to_campaign_template_mapping ON packages.id = packages_to_campaign_template_mapping.package_id 
  AND packages.agency_id = packages_to_campaign_template_mapping.agency_id 
  AND packages_to_campaign_template_mapping.is_active = 1 
  INNER JOIN packages_to_campaign_template_mapping ptctm ON packages.id = ptctm.package_id 
  AND ptctm.agency_id = packages.agency_id 
  LEFT JOIN packages_access_control_rules ON packages.id = packages_access_control_rules.package_id 
  AND packages_access_control_rules.is_active = 1 
  LEFT JOIN bookings_to_packages_mapping btp ON btp.package_id = ptctm.package_id 
  AND btp.agency_id = ptctm.agency_id 
  AND btp.is_active = 1 
  AND btp.is_deleted = 0 
  LEFT JOIN bookings_to_packages_mapping btp1 ON btp1.package_id = btp.package_id 
  AND btp1.agency_id = btp.agency_id 
  AND btp1.is_active = 1 
  AND btp1.is_deleted = 0 
  JOIN status_types AS package_status ON packages.status_type_id = package_status.id 
WHERE 
  packages.agency_id = 1 
  AND packages.is_deleted = 0 
  AND btp.booking_id = 125 
GROUP BY 
  1, 
  2, 
  3, 
  4, 
  5, 
  6, 
  7 
ORDER BY 
  1, 
  2, 
  3, 
  4, 
  5, 
  6, 
  7 
LIMIT 
  50 offset 0;
