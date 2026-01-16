@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumtion for Incidents history'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity Z_C_INC_HISTORY_YAS as projection on Z_DD_INC_HISTORY_YAS
{
    key HisUuid,
    IncUuid,
    HisId,
    PreviousStatus,
    NewStatus,
    Text,
    LocalCreatedBy,
    LocalCreatedAt,
    LocalLastChangedBy,
    LocalLastChangedAt,
    LastChangedAt,
   
    
    
    /* Redireccionamiento al Padre */
    _Incident : redirected to parent  Z_C_INCIDENT_YAS
}
