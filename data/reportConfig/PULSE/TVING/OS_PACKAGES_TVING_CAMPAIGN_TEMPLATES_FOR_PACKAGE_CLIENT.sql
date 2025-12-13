SELECT 
  ct.id AS id, 
  ct.name AS name, 
  ct.currency AS currency, 
  ct.inventory_type AS inventoryType, 
  ct.budget_configurations -> '$.costMetric' AS pricingType, 
  ct.budget_configurations -> '$.originalBudget' AS cost, 
  st.name AS campaignTemplateStatus, 
  ptm.package_id AS packageId, 
  JSON_LENGTH(
    ct.targeting_configurations -> '$.audienceTargeting'
  ) AS countOfTargets, 
  COUNT(DISTINCT ptm1.id) AS countOfProductTemplates, 
  COUNT(DISTINCT btp.booking_id) AS noOfOrders 
FROM 
  campaign_templates ct 
  JOIN packages_to_campaign_template_mapping ptm ON ct.id = ptm.campaign_template_id 
  AND ct.agency_id = ptm.agency_id 
  AND ptm.is_active = 1 
  AND ptm.is_deleted = 0 
  INNER JOIN packages_to_campaign_template_mapping ptm1 ON ct.id = ptm1.campaign_template_id 
  AND ptm1.is_active = 1 
  AND ptm1.agency_id = ptm.agency_id 
  AND ptm1.is_deleted = 0 
  LEFT JOIN bookings_to_packages_mapping btp ON btp.package_id = ptm1.package_id 
  AND btp.agency_id = ptm1.agency_id 
  AND btp.client_id = 7 
  AND btp.is_active = 1 
  AND btp.is_deleted = 0 
  JOIN status_types st ON ct.status_type_id = st.id 
WHERE 
  ct.agency_id = 1 
  AND ct.is_deleted = 0 
  AND ptm.package_id = 178 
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
  50 offset 0
