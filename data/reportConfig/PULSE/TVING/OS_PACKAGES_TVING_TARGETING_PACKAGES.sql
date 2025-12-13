SELECT 
  packages.id AS id, 
  packages.name AS name, 
  packages.package_start_date AS packageStartDate, 
  packages.package_end_date AS packageEndDate, 
  packages.booking_start_date AS bookingStartDate, 
  packages.booking_end_date AS bookingEndDate, 
  package_types.name AS packageType, 
  packages.package_budget_configurations -> '$.type' AS productType, 
  packages.package_budget_configurations -> '$.typeConfig.pricePerPackage' AS costPerPackage, 
  status_types.name AS packageStatus, 
  packages.package_calendar_rules AS packageCalenderRules, 
  packages.package_budget_configurations AS packageBudgetConfigurations, 
  packages.metadata AS metadata, 
  packages.description AS description, 
  packages.custom_label_1 AS customLabel1, 
  packages.custom_label_2 AS customLabel2, 
  packages.custom_label_3 AS customLabel3, 
  packages.custom_label_4 AS customLabel4, 
  packages.custom_label_5 AS customLabel5, 
  packages.ui_configurations AS uiConfigurations, 
  COUNT(
    DISTINCT packages_access_control_rules.id
  ) AS noOfMediaReps, 
  COUNT(
    DISTINCT(
      CASE WHEN packages_to_campaign_template_mapping.is_active = 1 THEN packages_to_campaign_template_mapping.id END
    )
  ) AS noOfCampaignTemplates, 
  COUNT(
    DISTINCT bookings_to_packages_mapping.booking_id
  ) AS noOfOrders 
FROM 
  os_package_db.packages as packages 
  JOIN packages_to_targeting_mapping ON packages.id = packages_to_targeting_mapping.package_id 
  AND packages_to_targeting_mapping.agency_id = packages.agency_id 
  AND packages_to_targeting_mapping.is_active = 1 
  AND packages_to_targeting_mapping.is_deleted = 0 
  and packages.agency_id = packages_to_campaign_template_mapping.agency_id 
  LEFT JOIN bookings_to_packages_mapping ON bookings_to_packages_mapping.package_id = packages_to_campaign_template_mapping.package_id 
  AND bookings_to_packages_mapping.agency_id = packages_to_campaign_template_mapping.agency_id 
  AND bookings_to_packages_mapping.is_active = 1 
  AND bookings_to_packages_mapping.is_deleted = 0 
  LEFT JOIN os_package_db.packages_access_control_rules ON packages.id = packages_access_control_rules.package_id 
  AND packages_to_campaign_template_mapping.package_id = packages_access_control_rules.package_id 
  AND packages_access_control_rules.is_active = 1 
  LEFT JOIN os_package_db.rule_types on rule_types.id = packages_access_control_rules.rule_type_id 
  and rule_types.name = 'CLIENT', 
  os_package_db.status_types as status_types, 
  os_package_db.package_types as package_types 
where 
  packages.status_type_id = status_types.id 
  and package_types.id = packages.package_type_id 
  and packages.agency_id = '1' 
  AND packages_to_targeting_mapping.target_id = 'LNiD34uyuxiATzGi'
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
  20 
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
  20 
LIMIT 
  50 offset 0
