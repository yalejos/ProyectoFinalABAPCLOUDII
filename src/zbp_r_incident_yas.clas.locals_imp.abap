CLASS lhc_Incident DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    "Status of incidents
    CONSTANTS: BEGIN OF mc_status,
                 open        TYPE zde_status_yas VALUE 'OP',
                 in_progress TYPE zde_status_yas VALUE 'IP',
                 pending     TYPE zde_status_yas VALUE 'PE',
                 completed   TYPE zde_status_yas VALUE 'CO',
                 closed      TYPE zde_status_yas VALUE 'CL',
                 canceled    TYPE zde_status_yas VALUE 'CN',
               END OF mc_status.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Incident RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Incident RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Incident RESULT result.

    METHODS changeStatus FOR MODIFY
      IMPORTING keys FOR ACTION Incident~changeStatus RESULT result.

    METHODS setHistory FOR MODIFY
      IMPORTING keys FOR ACTION Incident~setHistory.


    METHODS setInitialValues FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Incident~setInitialValues.

    METHODS createInitialHistory FOR DETERMINE ON SAVE
      IMPORTING keys FOR Incident~createInitialHistory.

    METHODS validateMandatoryFields FOR VALIDATE ON SAVE
      IMPORTING keys FOR Incident~validateMandatoryFields.

    METHODS setChangeDate FOR DETERMINE ON SAVE
      IMPORTING keys FOR Incident~setChangeDate.

ENDCLASS.

CLASS lhc_Incident IMPLEMENTATION.

  METHOD get_instance_features.

    "Obtener el usuario logueado
    DATA: lv_user TYPE zde_responsible_yas..
    lv_user = cl_abap_context_info=>get_user_technical_name( ).

    "Asignar usuario propio como administrador
    DATA(lv_is_admin) = COND #( WHEN lv_user = 'CB9980001537' THEN abap_true ELSE abap_false ).

    "Leer la entidad incident
    READ ENTITIES OF z_r_incident_yas IN LOCAL MODE
    ENTITY Incident
      ALL FIELDS
      WITH CORRESPONDING #( keys )
    RESULT DATA(incidents).

    "Validar si el registro es nuevo, verificando que no tengo ningún historial creado
    READ ENTITIES OF z_r_incident_yas IN LOCAL MODE
         ENTITY Incident BY \_history FIELDS ( HisId )
         WITH VALUE #( ( %tky = incidents[ 1 ]-%tky ) )
         RESULT DATA(lt_current_history).

    DATA(lv_his_id) = lines( lt_current_history ). "Si no existen registros, el valor es cero


    "La accion changeStatus  debe de estar deshabilitada al momento de crear nuevos registros
    "Para un incidente con estatus Canceled (CN), Completed (CO)
    "o Closed (CL), ya no es posible cambiar el estatus.
    "Si el status está In Progress y no es el administrador o el Responsable no es el usuario
    "logueado, no se habilita la action ChangeStatus
    "Si el estado NO es OPEN, deshabilitamos la opción de borrar

    result = VALUE #( FOR incident IN incidents
    ( %tky = incident-%tky
      %action-changeStatus = COND #( WHEN incident-Status EQ mc_status-completed
                                       OR incident-Status EQ mc_status-canceled
                                       OR incident-Status EQ mc_status-closed
                                       OR lv_his_id EQ 0
                                       OR ( incident-Status EQ mc_status-in_progress
                                            AND   incident-Responsible NE lv_user  AND lv_is_admin EQ abap_false   )
                                     THEN if_abap_behv=>fc-o-disabled
                                     ELSE if_abap_behv=>fc-o-enabled )
      %assoc-_History      = COND #( WHEN incident-Status EQ mc_status-completed
                                       OR incident-Status EQ mc_status-canceled
                                       OR incident-Status EQ mc_status-closed
                                       OR ( incident-Status EQ mc_status-in_progress
                                            AND   incident-Responsible NE lv_user  AND lv_is_admin EQ abap_false   )
                                     THEN if_abap_behv=>fc-o-disabled
                                     ELSE if_abap_behv=>fc-o-enabled )
      %delete              =  COND #( WHEN incident-Status = mc_status-open
                                      THEN if_abap_behv=>fc-o-enabled
                                      ELSE if_abap_behv=>fc-o-disabled )

    ) ).

  ENDMETHOD.

  METHOD get_instance_authorizations.

    "Obtener el usuario logueado
    DATA: lv_user TYPE zde_responsible_yas..
    lv_user = cl_abap_context_info=>get_user_technical_name( ).

    " Para pruebas, tu usuario es admin. Sustituye 'TU_USUARIO' por tu ID.
    DATA(lv_is_admin) = COND #( WHEN lv_user = 'CB9980001537' THEN abap_true ELSE abap_false ).


    "Solicitud de borrar un registro
    DATA(delete_requested) = COND #( WHEN ( requested_authorizations-%delete = if_abap_behv=>mk-on )
                               THEN abap_true
                               ELSE abap_false ).

    "Se debe validar que solo el administrador pueda ejecutar acción delete

    IF delete_requested EQ abap_true.

      READ ENTITIES OF z_r_incident_yas IN LOCAL MODE
        ENTITY Incident
        FIELDS ( IncidentID ) WITH CORRESPONDING #( keys )
        RESULT DATA(incidents).

      LOOP AT incidents ASSIGNING FIELD-SYMBOL(<incident>).

        " Solo puede editar si es admin o si es el responsable asignado
        IF lv_is_admin = abap_true.
          DATA(lv_delete_granted) = abap_true.

        ELSE.

          lv_delete_granted = abap_false.

          APPEND VALUE #( %tky = <incident>-%tky
                          %state_area = 'VALIDATE_INCIDENT'
                          %msg = NEW zcl_message_incident_yas( textid    = zcl_message_incident_yas=>user_unauthorized
                                                               userid   = lv_user
                                                               incidentid = <incident>-IncidentID
                                                               severity  = if_abap_behv_message=>severity-error )
                         ) TO reported-incident.
        ENDIF.

        APPEND VALUE #( LET upd_auth = COND #( WHEN lv_delete_granted EQ abap_true
                                                 THEN if_abap_behv=>auth-allowed
                                                 ELSE if_abap_behv=>auth-unauthorized )
                          IN
                        %tky = <incident>-%tky
                        %delete = upd_auth
                       ) TO result.
      ENDLOOP.

    ENDIF.

  ENDMETHOD.

  METHOD get_global_authorizations.

  ENDMETHOD.

  METHOD changeStatus.

    " Declaración de variables necesarias
    DATA: lv_status              TYPE zde_status_yas,
          lv_responsible         TYPE zde_responsible_yas,
          lt_incident_for_update TYPE TABLE FOR UPDATE z_r_incident_yas,
          lt_history_for_create  TYPE TABLE FOR CREATE z_r_incident_yas\_history,
          ls_incident_history    TYPE zdt_inct_h_yas.


    "Obtener el usuario logueado
    DATA: lv_user TYPE zde_responsible_yas..
    lv_user = cl_abap_context_info=>get_user_technical_name( ).

    " Para pruebas, tu usuario es admin. Sustituye 'TU_USUARIO' por tu ID.
    DATA(lv_is_admin) = COND #( WHEN lv_user = 'CB9980001537' THEN abap_true ELSE abap_false ).


    " Leer el parámetro del pop-up (new_status y observation)
    DATA(ls_parameter) = keys[ 1 ]-%param.

    " Leer el status actual
    READ ENTITIES OF z_r_incident_yas IN LOCAL MODE
     ENTITY Incident
      FIELDS ( Responsible Status ChangedDate )
      WITH CORRESPONDING #( keys )
     RESULT DATA(incidents).

    "Obtener el status y responsable desde la entidad abstracta
    lv_status = ls_parameter-new_status.
    lv_responsible = ls_parameter-responsible.

    LOOP AT incidents ASSIGNING FIELD-SYMBOL(<incident>).

      "Solo el administrador o la persona responsable puede cambiar el código
      IF lv_is_admin EQ abap_false AND  (  <incident>-Responsible IS NOT INITIAL AND  lv_user NE <incident>-Responsible ).


        APPEND VALUE #( %tky = <incident>-%tky ) TO failed-incident.

        APPEND VALUE #( %tky        = <incident>-%tky
                        %state_area = 'VALIDATE_INCIDENT'
                        %msg = NEW zcl_message_incident_yas( textid   = zcl_message_incident_yas=>responsible_user
                                                            severity = if_abap_behv_message=>severity-error )
                      ) TO reported-incident.
        CONTINUE.
      ENDIF.


      " Cuando el status es  peding no se puede cambiar a los status completed o closed
      IF <incident>-Status EQ mc_status-pending AND ( ls_parameter-new_status EQ mc_status-completed
                                                      OR  ls_parameter-new_status EQ mc_status-closed ).


        APPEND VALUE #( %tky = <incident>-%tky ) TO failed-incident.

        APPEND VALUE #( %tky        = <incident>-%tky
                        %state_area = 'VALIDATE_INCIDENT'
                        %msg = NEW zcl_message_incident_yas( textid   = zcl_message_incident_yas=>invalid_status
                                                            status = lv_status
                                                            severity = if_abap_behv_message=>severity-error )
                      ) TO reported-incident.
        CONTINUE.

      ELSE.


        " 2. VALIDACIÓN: Si el status es IP, el responsable NO puede estar vacío
        IF lv_status = mc_status-in_progress AND lv_responsible IS INITIAL AND <incident>-Responsible IS INITIAL.

          " Marcar la acción como fallida para que el modal NO se cierre
          APPEND VALUE #( %tky = <incident>-%tky ) TO failed-incident.

          " Enviar el mensaje de error resaltando el campo 'responsible'
          APPEND VALUE #(
              %tky = incidents[ 1 ]-%tky
              %state_area = 'VALIDATE_INCIDENT'
              %msg = NEW zcl_message_incident_yas(
                          textid   = zcl_message_incident_yas=>responsible_required
                          severity = if_abap_behv_message=>severity-error )
              %element-responsible = if_abap_behv=>mk-on " Esto ilumina el campo en el modal
          ) TO reported-incident.

          RETURN. " Salimos para que el usuario corrija el campo


        ENDIF.

        IF  <incident>-Responsible IS INITIAL..
          DATA(lv_respon_final) = lv_responsible.
        ELSE.
          lv_respon_final = <incident>-Responsible.
        ENDIF.

        APPEND VALUE #( %tky       = <incident>-%tky
                       Status = lv_status
                       Responsible = lv_respon_final
                       ChangedDate = cl_abap_context_info=>get_system_date( )
                      ) TO lt_incident_for_update.



        " Leemos el historial para el contador incremental
        READ ENTITIES OF z_r_incident_yas IN LOCAL MODE
          ENTITY Incident BY \_history FIELDS ( HisId )
          WITH VALUE #( ( %tky = <incident>-%tky ) )
          RESULT DATA(lt_current_history).

        DATA(lv_next_his_id) = lines( lt_current_history ) + 1.

        " Generación del UUID manual
        DATA lv_generated_uuid TYPE sysuuid_x16.
        TRY.
            lv_generated_uuid = cl_system_uuid=>create_uuid_x16_static( ).
          CATCH cx_uuid_error INTO DATA(lv_error).

        ENDTRY.

        " Preparar la creación del registro en History
        APPEND VALUE #( %tky = <incident>-%tky
                        %target = VALUE #( ( HisUuid        = lv_generated_uuid
                                             IncUuid        = <incident>-IncidentUUID
                                             HisId          = lv_next_his_id
                                             PreviousStatus = <incident>-Status
                                             NewStatus      = ls_parameter-new_status
                                             Text           = ls_parameter-text ) )
                      ) TO lt_history_for_create.

      ENDIF.

    ENDLOOP.

    UNASSIGN <incident>.

    " Actualizar Incident
    IF lt_incident_for_update IS NOT INITIAL.

      MODIFY ENTITIES OF z_r_incident_yas IN LOCAL MODE
      ENTITY Incident
      UPDATE  FIELDS ( ChangedDate
                       Status
                       Responsible )
      WITH lt_incident_for_update.

      " Crear historial
      MODIFY ENTITIES OF z_r_incident_yas IN LOCAL MODE
       ENTITY Incident
       CREATE BY \_History FIELDS ( HisUUID
                                    IncUUID
                                    HisID
                                    PreviousStatus
                                    NewStatus
                                    Text )
          AUTO FILL CID
          WITH lt_history_for_create
       MAPPED mapped
       FAILED failed
       REPORTED reported.


    ENDIF.



    " Actualizar resultados
    READ ENTITIES OF z_r_incident_yas IN LOCAL MODE
          ENTITY Incident
          ALL FIELDS
          WITH CORRESPONDING #( keys )
          RESULT DATA(incident_update).



    result = VALUE #( FOR incident IN incident_update ( %tky   = incident-%tky
                                                       %param  = incident ) ).

  ENDMETHOD.



  METHOD setHistory.

    "Declaración de variables necesarias
    DATA: lv_status              TYPE zde_status_yas,
          lt_incident_for_update TYPE TABLE FOR UPDATE z_r_incident_yas,
          lt_history_for_create  TYPE TABLE FOR CREATE z_r_incident_yas\_history,
          ls_incident_history    TYPE zdt_inct_h_yas.

    "Leemos los datos del incidente
    READ ENTITIES OF z_r_incident_yas IN LOCAL MODE
    ENTITY Incident
     FIELDS ( IncidentID )
     WITH CORRESPONDING #( keys )
    RESULT DATA(incidents).

    LOOP AT incidents ASSIGNING FIELD-SYMBOL(<incident>).

      " Leemos el historial para el contador incremental
      READ ENTITIES OF z_r_incident_yas IN LOCAL MODE
        ENTITY Incident BY \_history FIELDS ( HisId )
        WITH VALUE #( ( %tky = <incident>-%tky ) )
        RESULT DATA(lt_current_history).

      DATA(lv_next_his_id) = lines( lt_current_history ) + 1.

      " Generación UUID manual
      DATA lv_generated_uuid TYPE sysuuid_x16.
      TRY.
          lv_generated_uuid = cl_system_uuid=>create_uuid_x16_static( ).
        CATCH cx_uuid_error INTO DATA(lv_error).

      ENDTRY.

      "  Preparar la creación del registro en History con UUID manual, status open y Text Fisrt Incident
      APPEND VALUE #( %tky = <incident>-%tky
                      %target = VALUE #( ( HisUuid        = lv_generated_uuid
                                           IncUuid        = <incident>-IncidentUUID
                                           HisId          = lv_next_his_id
                                           NewStatus      = mc_status-open
                                           Text           = 'First Incident' ) )
                    ) TO lt_history_for_create.

    ENDLOOP.

    UNASSIGN <incident>.
    FREE incidents.

    " Crear por asociación la entidad History, cuando se genera un nuevo incidente
    MODIFY ENTITIES OF z_r_incident_yas IN LOCAL MODE
    ENTITY Incident
    CREATE BY \_History FIELDS ( HisUUID
                                 IncUUID
                                 HisID
                                 NewStatus
                                 Text )
       AUTO FILL CID
       WITH lt_history_for_create.

  ENDMETHOD.



  METHOD setInitialValues.

    "Declaración de variables necesarias
    DATA: lt_incident_for_update TYPE TABLE FOR UPDATE z_r_incident_yas.

    READ ENTITIES OF z_r_incident_yas IN LOCAL MODE
     ENTITY Incident
      ALL FIELDS
      WITH CORRESPONDING #( keys )
     RESULT DATA(incidents).

    DELETE incidents WHERE IncidentID IS NOT INITIAL.

    CHECK incidents IS NOT INITIAL.

    "Obtener el último ID generado
    SELECT FROM zdt_inct_yas
     FIELDS MAX( incident_id ) AS max_inct_id
     WHERE incident_id IS NOT NULL
     INTO @DATA(lv_max_incident_id).

    IF lv_max_incident_id IS INITIAL.
      lv_max_incident_id = 1.
    ELSE.
      lv_max_incident_id += 1.
    ENDIF.
    "Asignar los valores iniciales que debe tener un nuevo registro

    MODIFY ENTITIES OF z_r_incident_yas IN LOCAL MODE
        ENTITY Incident
        UPDATE
        FIELDS ( IncidentID
                 CreationDate
                 Status )
        WITH VALUE #(  FOR incident IN incidents ( %tky = incident-%tky
                               IncidentID = lv_max_incident_id
                               CreationDate = cl_abap_context_info=>get_system_date( )
                               Status       = mc_status-open )  ).

  ENDMETHOD.

  METHOD setChangeDate.

    "Declaración de variables necesarias
    DATA: lt_incident_for_update TYPE TABLE FOR UPDATE z_r_incident_yas.

    "Leer campo a actualizar
    READ ENTITIES OF z_r_incident_yas IN LOCAL MODE
     ENTITY Incident
      FIELDS ( ChangedDate )
      WITH CORRESPONDING #( keys )
     RESULT DATA(incidents).

    DELETE incidents WHERE ChangedDate = cl_abap_context_info=>get_system_date( ).

    MODIFY ENTITIES OF z_r_incident_yas IN LOCAL MODE
     ENTITY Incident
     UPDATE
     FIELDS ( ChangedDate )
     WITH VALUE #(  FOR incident IN incidents ( %tky = incident-%tky
                            ChangedDate = cl_abap_context_info=>get_system_date( )
                 ) ).

  ENDMETHOD.

  METHOD createInitialHistory.

    "Llamar internal action para guardar los datos en la entidad History
    MODIFY ENTITIES OF z_r_incident_yas IN LOCAL MODE
      ENTITY Incident
        EXECUTE setHistory
        FROM CORRESPONDING #( keys )
      REPORTED DATA(lt_reported)
      FAILED DATA(lt_failed).

  ENDMETHOD.


  METHOD validateMandatoryFields.

    READ ENTITIES OF z_r_incident_yas IN LOCAL MODE
      ENTITY Incident
       FIELDS ( Title Description Priority CreationDate )
       WITH CORRESPONDING #( keys )
      RESULT DATA(incidents).

    LOOP AT incidents ASSIGNING FIELD-SYMBOL(<incident>).
      APPEND VALUE #( %tky = <incident>-%tky
            %state_area = 'VALIDATE_INCIDENT' ) TO reported-incident.

      "Mandatory Title
      IF <incident>-Title IS INITIAL.
        APPEND VALUE #( %tky = <incident>-%tky ) TO failed-incident.
        APPEND VALUE #( %tky        = <incident>-%tky
                        %state_area = 'VALIDATE_INCIDENT'
                        %msg = NEW zcl_message_incident_yas( textid   = zcl_message_incident_yas=>mandatory_fields
                                                            severity = if_abap_behv_message=>severity-error )
                        %element-Title = if_abap_behv=>mk-on
                       ) TO reported-incident.
        RETURN.
      ENDIF.

      "Mandatory Description
      IF <incident>-Description IS INITIAL.
        APPEND VALUE #( %tky = <incident>-%tky ) TO failed-incident.
        APPEND VALUE #( %tky        = <incident>-%tky
                        %state_area = 'VALIDATE_INCIDENT'
                        %msg = NEW zcl_message_incident_yas( textid   = zcl_message_incident_yas=>mandatory_fields
                                                            severity = if_abap_behv_message=>severity-error )
                        %element-Description = if_abap_behv=>mk-on
                       ) TO reported-incident.
        RETURN.
      ENDIF.

      "Mandatory Priority
      IF <incident>-Priority IS INITIAL.
        APPEND VALUE #( %tky = <incident>-%tky ) TO failed-incident.
        APPEND VALUE #( %tky        = <incident>-%tky
                        %state_area = 'VALIDATE_INCIDENT'
                        %msg = NEW zcl_message_incident_yas( textid   = zcl_message_incident_yas=>mandatory_fields
                                                            severity = if_abap_behv_message=>severity-error )
                        %element-Priority = if_abap_behv=>mk-on
                       ) TO reported-incident.
        RETURN.
      ENDIF.

*      "Mandatory CreationDate
*      IF <incident>-CreationDate IS INITIAL.
*        APPEND VALUE #( %tky = <incident>-%tky ) TO failed-incident.
*        APPEND VALUE #( %tky        = <incident>-%tky
*                        %state_area = 'VALIDATE_INCIDENT'
*                        %msg = NEW zcl_message_incident_yas( textid   = zcl_message_incident_yas=>mandatory_fields
*                                                            severity = if_abap_behv_message=>severity-error )
*                        %element-CreationDate = if_abap_behv=>mk-on
*                       ) TO reported-incident.
*        RETURN.
*      ENDIF.

    ENDLOOP.

  ENDMETHOD.



ENDCLASS.
