CLASS lhc_zr_srv_api DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations
        FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR serviceapi
        RESULT result,

      get_instance_features
        FOR INSTANCE FEATURES
        IMPORTING keys
                    REQUEST requested_features FOR serviceapi
        RESULT    result,

      checkmandatory
        FOR VALIDATE ON SAVE
        IMPORTING keys FOR serviceapi~checkmandatory,

      setisclouddest
        FOR DETERMINE ON MODIFY
        IMPORTING keys FOR serviceapi~setisclouddest,

      setiscommarr
        FOR DETERMINE ON MODIFY
        IMPORTING keys FOR serviceapi~setiscommarr,

      warnisactive
        FOR DETERMINE ON MODIFY
        IMPORTING keys FOR serviceapi~warnisactive,

      healthcheck
        FOR MODIFY
        IMPORTING keys FOR ACTION serviceapi~healthcheck.

ENDCLASS.

CLASS lhc_zr_srv_api IMPLEMENTATION.
  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD get_instance_features.
    READ ENTITIES OF zr_srv_api IN LOCAL MODE
     ENTITY serviceapi
     ALL FIELDS WITH CORRESPONDING #( keys )
     RESULT DATA(lt_entities).

    result = VALUE #(
               FOR ls_entity IN lt_entities
                ( %tky                   = ls_entity-%tky
                  %features-%field-servicename = if_abap_behv=>fc-f-mandatory
                ) ).
  ENDMETHOD.


  METHOD checkmandatory.
    "Read Entity
    READ ENTITIES OF zr_srv_api IN LOCAL MODE
      ENTITY serviceapi
      FIELDS ( servicename )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_entities).

    CHECK lt_entities IS NOT INITIAL.
    "Cut space
    LOOP AT lt_entities ASSIGNING FIELD-SYMBOL(<lfs_srv_api>)
                        WHERE servicename IS NOT INITIAL.
      CONDENSE <lfs_srv_api>-servicename.
    ENDLOOP.

    "Get Service Name from DB
    SELECT api~service_name
      FROM ztb_srv_api AS api
      INNER JOIN @lt_entities AS entity
              ON api~service_name = entity~servicename
      INTO TABLE @DATA(lt_existed_entries).

    "Check initial and duplicate
    LOOP AT lt_entities ASSIGNING <lfs_srv_api>.
      APPEND VALUE #( %tky = <lfs_srv_api>-%tky
                      %state_area = 'VALIDATE_SERVICENAME'
                    ) TO reported-serviceapi.

      IF <lfs_srv_api>-servicename IS INITIAL.
        APPEND VALUE #( %tky = <lfs_srv_api>-%tky ) TO failed-serviceapi.

        APPEND VALUE #( %tky        = <lfs_srv_api>-%tky
                        %state_area = 'VALIDATE_SERVICENAME'
                        %msg        =  new_message(
                                    id       = 'ZMESS_SRV_API'
                                    number   = '001'
                                    severity = if_abap_behv_message=>severity-error
                                    v1       = 'Service Name'
                                )
                        %element-servicename = if_abap_behv=>mk-on
                      ) TO reported-serviceapi.
      ELSE.

        CHECK line_exists( lt_existed_entries[ service_name = <lfs_srv_api>-servicename ] ).

        APPEND VALUE #(  %tky = <lfs_srv_api>-%tky ) TO failed-serviceapi.

        APPEND VALUE #(  %tky        = <lfs_srv_api>-%tky
                         %state_area = 'VALIDATE_SERVICENAME'
                         %msg        = new_message(
                                            id       = 'ZMESS_SRV_API'
                                            number   = '002'
                                            severity = if_abap_behv_message=>severity-error
                                        )
                         %element-servicename = if_abap_behv=>mk-on
                      ) TO reported-serviceapi.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD setisclouddest.
    DATA: l_ismodify TYPE abap_boolean VALUE abap_false.

    READ ENTITIES OF zr_srv_api IN LOCAL MODE
       ENTITY serviceapi
       FIELDS ( isclouddest )
       WITH CORRESPONDING #( keys )
       RESULT DATA(lt_entities).

    LOOP AT lt_entities ASSIGNING FIELD-SYMBOL(<lfs_api>).
      IF ( <lfs_api>-isclouddest = abap_true  AND <lfs_api>-iscommarr = abap_false ) OR
         ( <lfs_api>-isclouddest = abap_false AND <lfs_api>-iscommarr = abap_true ).
        RETURN.
      ENDIF.


      IF <lfs_api>-isclouddest = abap_true AND <lfs_api>-iscommarr = abap_true .
        <lfs_api>-iscommarr = abap_false.
      ELSEIF  <lfs_api>-isclouddest = abap_false AND <lfs_api>-iscommarr = abap_false.
        <lfs_api>-iscommarr = abap_true.
      ENDIF.

      l_ismodify = abap_true.
    ENDLOOP.

    CHECK l_ismodify = abap_true.

    MODIFY ENTITIES OF zr_srv_api IN LOCAL MODE
        ENTITY serviceapi
        UPDATE FIELDS ( iscommarr  )
        WITH VALUE #( FOR serviceapi IN lt_entities  (
                           %tky        = serviceapi-%tky
                           iscommarr   = serviceapi-iscommarr
                           ) ).
  ENDMETHOD.

  METHOD setiscommarr.
    DATA: l_ismodify TYPE abap_boolean VALUE abap_false.

    "Read Entity
    READ ENTITIES OF zr_srv_api IN LOCAL MODE
          ENTITY serviceapi
          FIELDS ( isclouddest )
          WITH CORRESPONDING #( keys )
          RESULT DATA(lt_entities).

    LOOP AT lt_entities ASSIGNING FIELD-SYMBOL(<lfs_api>).
      "
      IF ( <lfs_api>-isclouddest = abap_true  AND <lfs_api>-iscommarr = abap_false ) OR
         ( <lfs_api>-isclouddest = abap_false AND <lfs_api>-iscommarr = abap_true ).
        RETURN.
      ENDIF.


      IF <lfs_api>-isclouddest = abap_true AND <lfs_api>-iscommarr = abap_true .
        <lfs_api>-isclouddest = abap_false.
      ELSEIF  <lfs_api>-isclouddest = abap_false AND <lfs_api>-iscommarr = abap_false.
        <lfs_api>-isclouddest = abap_true.
      ENDIF.

      l_ismodify = abap_true.
    ENDLOOP.

    "Modify Entity
    CHECK l_ismodify = abap_true.
    MODIFY ENTITIES OF zr_srv_api IN LOCAL MODE
        ENTITY serviceapi
        UPDATE FIELDS ( isclouddest )
        WITH VALUE #( FOR serviceapi IN lt_entities  (
                           %tky        = serviceapi-%tky
                           isclouddest = serviceapi-isclouddest ) ).
  ENDMETHOD.

  METHOD warnisactive.
    "Read Entity
    READ ENTITIES OF zr_srv_api IN LOCAL MODE
       ENTITY serviceapi
       FIELDS ( serviceid isactive )
       WITH CORRESPONDING #( keys )
       RESULT DATA(lt_entities).

    "Check exist in DB => this method only triggered when Edit
    SELECT entity~serviceid
      FROM @lt_entities AS entity
      INNER JOIN ztb_srv_api AS db
              ON db~service_id = entity~serviceid
     INTO TABLE @DATA(lt_srv_api).

    CHECK sy-subrc = 0.

    LOOP AT lt_entities ASSIGNING FIELD-SYMBOL(<lfs_entities>) WHERE isactive = abap_false.
      APPEND VALUE #( %tky        = <lfs_entities>-%tky
                      %state_area = 'WARNING_ISACTIVE'
                      %msg        =  new_message(
                                         id       = 'ZMESS_SRV_API'
                                         number   = '003'
                                         severity = if_abap_behv_message=>severity-warning
                                     )
                      %element-isactive = if_abap_behv=>mk-on
                       ) TO reported-serviceapi.
    ENDLOOP.
  ENDMETHOD.

  METHOD healthcheck.
    DATA: lo_request  TYPE REF TO if_web_http_request,
          lo_response TYPE REF TO if_web_http_response.
    DATA: lo_dest TYPE REF TO if_http_destination.
    DATA ls_http_status TYPE if_web_http_response=>http_status.
    DATA lv_method      TYPE if_web_http_client=>method VALUE if_web_http_client=>get.
    DATA lv_uri_path    TYPE string VALUE '/'.

    READ ENTITIES OF zr_srv_api IN LOCAL MODE
       ENTITY serviceapi
       FIELDS ( servicename )
       WITH CORRESPONDING #( keys )
       RESULT DATA(lt_entities)
       FAILED DATA(lt_fail).

    CHECK lt_fail IS INITIAL.
    LOOP AT lt_entities INTO DATA(lw_entity).
      TRY.
          lo_dest = zcl_core_api=>create_destination_by_service(
                           i_service_name = CONV #( lw_entity-servicename ) ).
          lo_request = zcl_core_api=>get_request( ).
          lo_request->set_uri_path( i_uri_path = lv_uri_path ).
          lo_response = zcl_core_api=>execute( i_method = lv_method ).
          ls_http_status = lo_response->get_status( ).
          zcl_core_api=>close_request( ).

          IF ls_http_status-code >= 500.
            APPEND VALUE #(  %tky = lw_entity-%tky ) TO failed-serviceapi.
            APPEND VALUE #(  %tky        = lw_entity-%tky
                             %state_area = 'ACTION_HEALTHYCHECK'
                             %msg        = new_message(
                                id       = 'ZMESS_SRV_API'
                                number   = '004'
                                severity = if_abap_behv_message=>severity-error
                                            )
                             %element-servicename = if_abap_behv=>mk-on
                          ) TO reported-serviceapi.
            RETURN.
          ENDIF.
        CATCH zcx_core_api_error
              cx_web_message_error INTO DATA(lcx).
          DATA(l_mess) = lcx->get_longtext( ).

          APPEND VALUE #(  %tky = lw_entity-%tky ) TO failed-serviceapi.
          APPEND VALUE #(  %tky        = lw_entity-%tky
                           %state_area = 'ACTION_HEALTHYCHECK'
                           %msg        = new_message(
                                  id       = 'ZMESS_SRV_API'
                                  number   = '000'
                                  severity = if_abap_behv_message=>severity-error
                                  v1 = l_mess
                                          )
                           %element-servicename = if_abap_behv=>mk-on
                        ) TO reported-serviceapi.
          RETURN.
      ENDTRY.
      APPEND VALUE #(  %tky        = lw_entity-%tky
                       %msg        = new_message(
                            id       = 'ZMESS_SRV_API'
                            number   = '005'
                            severity = if_abap_behv_message=>severity-success
                            v1 = ls_http_status-code
                            v2 = ls_http_status-reason
                                     )
                       %element-servicename = if_abap_behv=>mk-on
                              ) TO reported-serviceapi.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
