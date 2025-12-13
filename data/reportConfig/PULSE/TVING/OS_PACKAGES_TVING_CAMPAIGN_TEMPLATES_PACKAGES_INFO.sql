SELECT 
  packages.id AS packageId, 
  packages.name AS name, 
  packages.package_budget_configurations -> '$.type' AS productType, 
  packages.package_budget_configurations -> '$.typeConfig.pricePerPackage' AS costPerPackage, 
  packages.booking_start_date AS bookingStartDate, 
  packages.booking_end_date AS bookingEndDate, 
  package_status.name AS packageStatus, 
  COUNT(
    DISTINCT packages_access_control_rules.id
  ) AS noOfMediaReps, 
  COUNT(
    DISTINCT ptctm.campaign_template_id
  ) AS noOfCampaignTemplates, 
  COUNT(DISTINCT btp.booking_id) AS noOfOrders 
FROM 
  os_package_db.packages as packages 
  JOIN os_package_db.packages_to_campaign_template_mapping ON packages.id = packages_to_campaign_template_mapping.package_id 
  AND packages.agency_id = packages_to_campaign_template_mapping.agency_id 
  AND packages_to_campaign_template_mapping.is_active = 1 
  INNER JOIN os_package_db.packages_to_campaign_template_mapping ptctm ON packages.id = ptctm.package_id 
  AND ptctm.is_active = 1 
  LEFT JOIN packages_access_control_rules ON packages.id = packages_access_control_rules.package_id 
  AND packages_access_control_rules.is_active = 1 
  LEFT JOIN bookings_to_packages_mapping btp ON btp.package_id = ptctm.package_id 
  AND btp.agency_id = ptctm.agency_id 
  AND btp.is_active = 1 
  AND btp.is_deleted = 0 
  JOIN os_package_db.status_types AS package_status ON packages.status_type_id = package_status.id 
WHERE 
  packages.agency_id = 1 
  AND packages.is_deleted = 0 
  AND packages_to_campaign_template_mapping.campaign_template_id = 66 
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
  100 offset 0
