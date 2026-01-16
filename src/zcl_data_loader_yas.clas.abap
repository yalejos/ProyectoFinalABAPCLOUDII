CLASS zcl_data_loader_yas DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
  INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_data_loader_yas IMPLEMENTATION.

METHOD if_oo_adt_classrun~main.
    DATA: lt_status   TYPE TABLE OF zdt_status_yas,
          lt_priority TYPE TABLE OF zdt_priority_yas.

    " 1. Carga de ESTADOS según tus nuevos requerimientos
    lt_status = VALUE #(
      ( status_code = 'OP' status_description = 'Open' )
      ( status_code = 'IP' status_description = 'In Progress' )
      ( status_code = 'PE' status_description = 'Pending' )
      ( status_code = 'CO' status_description = 'Completed' )
      ( status_code = 'CL' status_description = 'Closed' )
      ( status_code = 'CN' status_description = 'Canceled' )
    ).

    " 2. Carga de PRIORIDADES (se mantiene como apoyo)
    lt_priority = VALUE #(
      ( priority_code = 'L' priority_description = 'Low' )
      ( priority_code = 'M' priority_description = 'Medium' )
      ( priority_code = 'H' priority_description = 'High' )
    ).

    " Limpieza de datos previos para evitar errores de duplicidad
    DELETE FROM zdt_status_yas.
    DELETE FROM zdt_priority_yas.

    " Inserción en la base de datos
    INSERT zdt_status_yas FROM TABLE @lt_status.
    out->write( |{ sy-dbcnt } estados cargados correctamente.| ).

    INSERT zdt_priority_yas FROM TABLE @lt_priority.
    out->write( |{ sy-dbcnt } prioridades cargadas correctamente.| ).

  ENDMETHOD.

ENDCLASS.
