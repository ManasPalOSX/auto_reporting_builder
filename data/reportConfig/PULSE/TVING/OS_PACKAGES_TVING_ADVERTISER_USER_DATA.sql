select 
  entity.entity_id AS clientId, 
  entity.entity_alias AS name, 
  status_types.name AS status, 
  entity_metadata.merchant_id AS merchantId, 
  entity_metadata.business_legal_info AS businessLegalInfo 
from 
  hades_db.entity, 
  hades_db.entity_metadata as entity_metadata, 
  hades_db.entity_types as entity_types, 
  hades_db.status_types as status_types 
where 
  entity.agency_id = entity_metadata.agency_id 
  and entity.entity_id = entity_metadata.entity_id 
  and entity.entity_type_id = entity_metadata.entity_type_id 
  and entity.entity_type_id = entity_types.id 
  and entity_metadata.entity_type_id = entity_types.id 
  and entity_metadata.merchant_id is not null 
  and entity.status_type_id = status_types.id 
  and entity_types.name = 'CLIENT' 
  and entity.is_deleted = false 
  and status_types.name = 'ACTIVE' 
  and entity.agency_id = '1' 
ORDER BY 
  1, 
  2, 
  3, 
  4 
LIMIT 
  50 OFFSET 0;
