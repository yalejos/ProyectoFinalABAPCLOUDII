@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumtion for Incidents'
@Metadata.ignorePropagatedAnnotations: true
@Search.searchable: true
@Metadata.allowExtensions: true
define root view entity Z_C_INCIDENT_YAS 
provider contract transactional_query
as projection on Z_R_INCIDENT_YAS
{
    key IncidentUUID,
    @Search.defaultSearchElement: true
    IncidentID,
    Title,
    Description,
    Status,
    Priority,
    CreationDate,
    ChangedDate,
    Responsible,
    LocalCreatedBy,
    LocalCreatedAt,
    LocalLastChangedBy,
    LocalLastChangedAt,
    LastChangedAt,
    /* Associations */
    
    
    /* Redireccionamiento a la Composición del Hijo */
    _History : redirected to composition child Z_C_INC_HISTORY_YAS
}
