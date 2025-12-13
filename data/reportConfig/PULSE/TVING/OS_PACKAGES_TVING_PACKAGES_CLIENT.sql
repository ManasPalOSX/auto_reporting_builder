SELECT 
  `packages`.`name` AS name, 
  st.name AS packageStatus, 
  packages.package_budget_configurations -> '$.typeConfig.pricePerPackage' AS costPerPackage, 
  packages.package_budget_configurations -> '$.typeConfig.maxNoOfPackagePurchaseAllowedPerBrand' AS maxNoOfPackagePurchaseAllowedPerBrand, 
  packages.package_calendar_rules -> '$.minAdDurationDays' AS minAdDurationDays, 
  st.priority AS packageStatusPriority, 
  `packages`.`package_start_date` AS packageStartDate, 
  `packages`.`package_end_date` AS packageEndDate, 
  `packages`.`booking_start_date` AS bookingStartDate, 
  `packages`.`id` AS id, 
  `packages`.`booking_end_date` AS bookingEndDate, 
  `packages`.`creation_date` AS creationDate, 
  `packages`.`package_calendar_rules` AS packageCalenderRules, 
  `packages`.`package_budget_configurations` AS packageBudgetConfigurations, 
  GROUP_CONCAT(DISTINCT pacr.rule_value) AS mediaReps 
FROM 
  packages 
  LEFT JOIN packages_access_control_rules pacr ON packages.id = pacr.package_id 
  AND pacr.is_active = 1 
  AND pacr.is_deleted = 0 
  LEFT JOIN packages_access_control_rules pacr_matching ON packages.id = pacr_matching.package_id 
  AND pacr_matching.rule_value = 13 
  AND pacr_matching.is_active = 1 
  AND pacr_matching.is_deleted = 0 
  INNER JOIN packages_to_campaign_template_mapping ptm ON packages.id = ptm.package_id 
  AND ptm.agency_id = packages.agency_id 
  AND ptm.is_active = 1 
  AND ptm.is_deleted = 0 
  LEFT JOIN status_types st ON packages.status_type_id = st.id 
WHERE 
  packages.agency_id = 1 
  AND 
  packages.is_deleted = 0 
  AND (
    pacr_matching.package_id IS NOT NULL 
    OR pacr.package_id IS NULL
  ) 
  AND st.name = "ACTIVE" 
  AND `packages`.`package_start_date` <= CURDATE() 
  AND (`packages`.`package_end_date` >= CURDATE() OR `packages`.`package_end_date` IS NULL)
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
  14 
ORDER BY 
  creationDate DESC 
LIMIT 
  1000 offset 0;
