CLASS zcl_load_users_yas DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
  INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_load_users_yas IMPLEMENTATION.
METHOD if_oo_adt_classrun~main.
    DATA lt_users TYPE TABLE OF zdt_user_yas.
    lt_users = VALUE #(
      ( user_id = 'CB980001537' user_name = 'Yenifer Alejos (Admin)' )
      ( user_id = 'CB980001538' user_name = 'Juan Marquéz' )
      ( user_id = 'CB980001539' user_name = 'María Lima)' )
      ( user_id = 'CB980001540' user_name = 'Martha Fuentes'  )
    ).
    INSERT zdt_user_yas FROM TABLE @lt_users.
    out->write( 'Usuarios cargados correctamente' ).
  ENDMETHOD.
ENDCLASS.
