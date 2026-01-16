@EndUserText.label: 'Change Status Form'

define abstract entity z_dd_change_status_yas

{
  @EndUserText.label: 'Change Status'
  @Consumption.valueHelpDefinition: [{ entity: { name: 'Z_DD_STATUS_VH_YAS',
                                                 element: 'StatusCode'},
                                                 useForValidation: true }]
  new_status      : zde_status_yas;

  @EndUserText.label: 'Add Observation Text'
  text            : zde_observ_yas;

  @UI.hidden      : true
  HideResponsible : abap_boolean;

  @EndUserText.label: 'Responsible'
  @EndUserText.quickInfo: 'If incident change to In Progress you must assign a responsible'
  @Consumption.valueHelpDefinition: [{ entity: { name: 'ZDD_USERS_YAS', element: 'UserId'  },
                                                 useForValidation: true }]
  @UI.hidden      : #(HideResponsible)
  responsible     : zde_responsible_yas; // Este campo tendrá la ayuda de búsqueda

}
