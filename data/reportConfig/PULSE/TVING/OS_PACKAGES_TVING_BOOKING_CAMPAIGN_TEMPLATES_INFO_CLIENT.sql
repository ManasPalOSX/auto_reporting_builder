SELECT 
  campaign_templates.id AS id, 
  campaign_templates.name AS name, 
  campaign_templates.currency AS currency, 
  campaign_templates.inventory_type AS inventoryType, 
  campaign_templates.campaign_type AS campaignType, 
  campaign_templates.budget_configurations -> '$.costMetric' AS pricingType, 
  campaign_templates.budget_configurations -> '$.originalBudget' AS cost, 
  st.name AS campaignTemplateStatus, 
  btp.booking_id AS bookingId, 
  JSON_LENGTH(
    campaign_templates.targeting_configurations -> '$.audienceTargeting'
  ) AS countOfTargets, 
  COUNT(DISTINCT ptm1.id) AS countOfProductTemplates, 
  COUNT(DISTINCT btp.id) AS noOfOrders 
FROM 
  campaign_templates 
  JOIN packages_to_campaign_template_mapping ptm ON campaign_templates.id = ptm.campaign_template_id 
  AND campaign_templates.agency_id = ptm.agency_id 
  AND ptm.is_active = 1 
  AND ptm.is_deleted = 0 
  INNER JOIN packages_to_campaign_template_mapping ptm1 ON campaign_templates.id = ptm1.campaign_template_id 
  AND ptm1.is_active = 1 
  AND ptm1.is_deleted = 0 
  INNER JOIN bookings_to_packages_mapping btp ON btp.package_id = ptm.package_id 
  AND btp.agency_id = ptm.agency_id 
  AND btp.client_id = 7 
  AND btp.is_active = 1 
  AND btp.is_deleted = 0 
  JOIN status_types st ON campaign_templates.status_type_id = st.id 
WHERE 
  campaign_templates.agency_id = 1 
  AND campaign_templates.is_deleted = 0 
  AND btp.booking_id = 142 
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
  10 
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
  10 
LIMIT 
  50 offset 0
