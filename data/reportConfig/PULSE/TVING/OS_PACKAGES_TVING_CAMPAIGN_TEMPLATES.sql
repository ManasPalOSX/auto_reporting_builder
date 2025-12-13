SELECT 
  status_types.name AS campaignTemplateStatus, 
  campaign_templates.name AS name, 
  campaign_templates.inventory_type AS inventoryType, 
  campaign_templates.budget_configurations ->> '$.costMetric' AS pricingType, 
  campaign_templates.budget_configurations -> '$.originalBudget' AS cost, 
  JSON_LENGTH(
    JSON_EXTRACT(
      campaign_templates.targeting_configurations, 
      '$.audienceTargeting'
    )
  ) AS countOfTargets, 
  campaign_templates.campaign_type AS campaignType, 
  campaign_templates.id AS id, 
  campaign_templates.targeting_configurations AS targetingConfigurations, 
  COUNT(
    DISTINCT packages_to_campaign_template_mapping.package_id
  ) AS countOfProductTemplates, 
  COUNT(
    DISTINCT bookings_to_packages_mapping.booking_id
  ) AS noOfOrders, 
  GROUP_CONCAT(
    DISTINCT packages_to_campaign_template_mapping.package_id
  ) AS productTemplateIds 
FROM 
  os_package_db.campaign_templates as campaign_templates 
  LEFT JOIN os_package_db.packages_to_campaign_template_mapping as packages_to_campaign_template_mapping ON campaign_templates.id = packages_to_campaign_template_mapping.campaign_template_id 
  AND packages_to_campaign_template_mapping.agency_id = campaign_templates.agency_id 
  AND packages_to_campaign_template_mapping.is_active = true 
  LEFT JOIN bookings_to_packages_mapping ON bookings_to_packages_mapping.package_id = packages_to_campaign_template_mapping.package_id 
  AND bookings_to_packages_mapping.agency_id = packages_to_campaign_template_mapping.agency_id 
  AND bookings_to_packages_mapping.is_active = 1 
  AND bookings_to_packages_mapping.is_deleted = 0, 
  os_package_db.status_types as status_types 
where 
  campaign_templates.is_deleted = 0
  AND status_types.id = campaign_templates.status_type_id 
  AND campaign_templates.agency_id = '1' 
GROUP BY 
  1, 
  2, 
  3, 
  4, 
  5, 
  6, 
  7, 
  8, 
  9 
ORDER BY 
  1, 
  2, 
  3, 
  4, 
  5, 
  6, 
  7, 
  8, 
  9 
LIMIT 
  20 offset 0;
