@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root Enity for Incidents'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_INCIDENT_YAS
  as select from zdt_inct_yas 
  composition [0..*] of Z_DD_INC_HISTORY_YAS as _History
 
{
  key inc_uuid              as IncidentUUID,
      incident_id           as IncidentID,
      title                 as Title,
      description           as Description,
      status                as Status,
      priority              as Priority,
      @Consumption.filter.selectionType: #INTERVAL
      creation_date         as CreationDate,
      @Consumption.filter.selectionType: #INTERVAL
      changed_date          as ChangedDate,
      responsible           as Responsible,
      @Semantics.user.createdBy: true
      local_created_by      as LocalCreatedBy,
      @Semantics.systemDateTime.createdAt: true
      local_created_at      as LocalCreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,

      
      //Composition and associations
      _History
}
