CLASS zcl_message_incident_yas DEFINITION
  PUBLIC
  INHERITING FROM cx_static_check
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_t100_message .
    INTERFACES if_t100_dyn_msg .
    INTERFACES if_abap_behv_message .


    CONSTANTS:

      gc_msgid TYPE symsgid VALUE 'ZMC_INC_MESSAGE_YAS',

      BEGIN OF invalid_status,
        msgid TYPE symsgid VALUE 'ZMC_INC_MESSAGE_YAS',
        msgno TYPE symsgno VALUE '001',
        attr1 TYPE scx_attrname VALUE 'MV_STATUS',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF invalid_status,

      BEGIN OF responsible_required,
        msgid TYPE symsgid VALUE 'ZMC_INC_MESSAGE_YAS',
        msgno TYPE symsgno VALUE '002',
        attr1 TYPE scx_attrname VALUE 'MV_RESPOSIBLE',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF responsible_required,

      BEGIN OF user_unauthorized,
        msgid TYPE symsgid VALUE 'ZMC_INC_MESSAGE_YAS',
        msgno TYPE symsgno VALUE '003',
        attr1 TYPE scx_attrname VALUE 'MV_NONAUT',
        attr2 TYPE scx_attrname VALUE 'MV_INCIDENTID',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF user_unauthorized,

       BEGIN OF invalid_creationdate,
        msgid TYPE symsgid VALUE 'ZMC_INC_MESSAGE_YAS',
        msgno TYPE symsgno VALUE '004',
        attr1 TYPE scx_attrname VALUE '',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF invalid_creationdate,

       BEGIN OF invalid_changeddate,
        msgid TYPE symsgid VALUE 'ZMC_INC_MESSAGE_YAS',
        msgno TYPE symsgno VALUE '005',
        attr1 TYPE scx_attrname VALUE '',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF invalid_changeddate,

       BEGIN OF mandatory_fields,
        msgid TYPE symsgid VALUE 'ZMC_INC_MESSAGE_YAS',
        msgno TYPE symsgno VALUE '006',
        attr1 TYPE scx_attrname VALUE '',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF mandatory_fields,

       BEGIN OF responsible_user,
        msgid TYPE symsgid VALUE 'ZMC_INC_MESSAGE_YAS',
        msgno TYPE symsgno VALUE '007',
        attr1 TYPE scx_attrname VALUE '',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF responsible_user.

    DATA: mv_msgv1      TYPE msgv1,
          mv_msgv2      TYPE msgv1,
          mv_msgv3      TYPE msgv1,
          mv_msgv4      TYPE msgv1,
          mv_status     TYPE zde_status_yas,
          mv_nonaut     TYPE zde_responsible_yas,
          mv_incidentid TYPE zde_incident_id_yas.

    METHODS constructor
      IMPORTING
        !textid    LIKE if_t100_message=>t100key OPTIONAL
        !previous  LIKE previous OPTIONAL
        msgv1      TYPE msgv1 OPTIONAL
        msgv2      TYPE msgv1 OPTIONAL
        msgv3      TYPE msgv1 OPTIONAL
        msgv4      TYPE msgv1 OPTIONAL
        status     TYPE zde_status_yas OPTIONAL
        userid     TYPE zde_responsible_yas OPTIONAL
        incidentid TYPE zde_incident_id_yas OPTIONAL
        severity   TYPE if_abap_behv_message=>t_severity OPTIONAL.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_message_incident_yas IMPLEMENTATION.
  METHOD constructor ##ADT_SUPPRESS_GENERATION.
    super->constructor(
    previous = previous
    ).
    CLEAR me->textid.
    IF textid IS INITIAL.
      if_t100_message~t100key = if_t100_message=>default_textid.
    ELSE.
      if_t100_message~t100key = textid.
    ENDIF.

    me->mv_msgv1 = msgv1.
    me->mv_msgv2 = msgv2.
    me->mv_msgv3 = msgv3.
    me->mv_msgv4 = msgv4.
    me->mv_status = status.
    me->mv_nonaut = userid.
    me->mv_incidentid = incidentid.

    if_abap_behv_message~m_severity = severity.
  ENDMETHOD.
ENDCLASS.
