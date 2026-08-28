CLASS zcl_api_impl DEFINITION
  PUBLIC FINAL
  CREATE PRIVATE
  GLOBAL FRIENDS zcl_core_api.

  PUBLIC SECTION.
    INTERFACES zif_api.

protected section.
  PRIVATE SECTION.
    CLASS-DATA go_destination   TYPE REF TO if_http_destination.
    CLASS-DATA go_client        TYPE REF TO if_web_http_client.
    CLASS-DATA gv_instance_name TYPE string.
    CLASS-DATA gv_name          TYPE string. " Name of the destination
    CLASS-DATA gv_use_dest_srv  TYPE abap_boolean.
    CLASS-DATA gt_connection  TYPE zif_api=>tt_service_api.
    CLASS-DATA gv_service_name  TYPE zif_api=>ty_service_name.
ENDCLASS.



CLASS ZCL_API_IMPL IMPLEMENTATION.


  METHOD zif_api~close_request.
    TRY.
        go_client->close( ).
        FREE go_client.

      CATCH cx_web_http_client_error INTO DATA(lo_http_error).
        RAISE EXCEPTION TYPE zcx_core_api_error
          EXPORTING
            textid = zcx_core_api_error=>http_client_error.
    ENDTRY.
  ENDMETHOD.


  METHOD zif_api~execute.

    TRY.
        ro_response = go_client->execute( i_method = i_method ).

      CATCH cx_web_http_client_error INTO DATA(lo_http_error).
        RAISE EXCEPTION TYPE zcx_core_api_error
          EXPORTING
            textid = zcx_core_api_error=>http_client_error.
    ENDTRY.

  ENDMETHOD.


  METHOD zif_api~get_request.
    TRY.
        IF go_client IS NOT INITIAL AND go_client IS BOUND.
          go_client->close( ).
        ENDIF.

*        Please, Client call method create_destination_by_service at constructor or class_constructor
        IF go_destination IS INITIAL OR go_destination IS NOT BOUND.
          RETURN.
        ENDIF.

        go_client = cl_web_http_client_manager=>create_by_http_destination( go_destination ).
        ro_request = go_client->get_http_request( ).
        ro_request->set_header_fields( VALUE #( ( name = 'Accept' value = 'application/json, text/plain, */*'  )
                                                ( name = 'Content-Type' value = 'application/json;charset=utf-8'  ) ) ).

        ##NO_HANDLER
      CATCH cx_web_http_client_error
            cx_http_dest_provider_error INTO DATA(lo_http_error).
        RAISE EXCEPTION TYPE zcx_core_api_error
          EXPORTING
            textid = zcx_core_api_error=>http_client_error.
    ENDTRY.


  ENDMETHOD.


  METHOD zif_api~create_destination.
  ENDMETHOD.


  METHOD zif_api~create_destination_by_service.
    DATA is_cloud_dest TYPE abap_boolean.
    DATA is_comm_arr   TYPE abap_boolean.
    DATA: BEGIN OF ls_cloud_dest,
            dest_name             TYPE string,
            service_instance_name TYPE if_a4c_cp_service=>ty_service_instance_name,
            authn_mode            TYPE if_a4c_cp_service=>authn_mode VALUE if_a4c_cp_service=>service_specific,
          END OF ls_cloud_dest.
    DATA: BEGIN OF ls_comm_arr,
            comm_scenario  TYPE if_com_management=>ty_cscn_id,
            service_id     TYPE if_com_management=>ty_cscn_outb_srv_id,
            comm_system_id TYPE if_com_management=>ty_cs_id,
          END OF ls_comm_arr.
    DATA: lt_connection TYPE zif_api=>tt_service_api,
          ls_connection LIKE LINE OF lt_connection.

    "gv_service_name = iv_service_name.

    TRY.
        zif_api~receive_connection_info(
          EXPORTING
            iv_service_name = iv_service_name
          IMPORTING
            et_connection   = lt_connection
        ).

        IF lt_connection IS NOT INITIAL.
          ls_connection = lt_connection[ 1 ].
        ENDIF.

      CATCH zcx_core_api_error.
        RAISE EXCEPTION TYPE zcx_core_api_error
          EXPORTING
            textid = zcx_core_api_error=>destination_null.

    ENDTRY.

    CASE abap_true.
      WHEN ls_connection-is_comm_arr.
        is_comm_arr = abap_true.
        ls_comm_arr = VALUE #( comm_scenario  = ls_connection-comm_scenario
                               service_id     = ls_connection-outbound_srv
                               comm_system_id = ls_connection-comm_system_id ).
      WHEN ls_connection-is_cloud_dest.
        is_cloud_dest = abap_true.
        ls_cloud_dest = VALUE #( dest_name             = ls_connection-destination_name
                                 service_instance_name = ls_connection-service_instance_name
                                 authn_mode            = COND #( WHEN ls_connection-auth_mode = 'UP' THEN
                                                                   if_a4c_cp_service=>user_propagation
                                                                 WHEN ls_connection-auth_mode = 'SP' THEN
                                                                   if_a4c_cp_service=>service_specific
                                                                 ELSE
                                                                   ls_cloud_dest-authn_mode ) ).
    ENDCASE.

    TRY.


        CASE abap_true.
          WHEN is_cloud_dest.
            go_destination = zif_api~destination_by_cloud_dest(
                                 i_name                  = ls_cloud_dest-dest_name
                                 i_service_instance_name = ls_cloud_dest-service_instance_name
                                 i_authn_mode            = ls_cloud_dest-authn_mode ).
          WHEN is_comm_arr.
            go_destination = zif_api~destination_by_com_arr( comm_scenario  = ls_comm_arr-comm_scenario
                                                             service_id     = ls_comm_arr-service_id
                                                             comm_system_id = ls_comm_arr-comm_system_id ).
          WHEN OTHERS.
            RAISE EXCEPTION TYPE zcx_core_api_error
              EXPORTING
                textid = zcx_core_api_error=>destination_null.

        ENDCASE.

      CATCH cx_http_dest_provider_error INTO DATA(lo_http_error).
        RAISE EXCEPTION TYPE zcx_core_api_error
          EXPORTING
            textid = zcx_core_api_error=>destination_null.

    ENDTRY.
    RETURN go_destination.
  ENDMETHOD.


  METHOD zif_api~destination_by_cloud_dest.
    RETURN cl_http_destination_provider=>create_by_cloud_destination( i_service_instance_name = i_service_instance_name
                                                                      i_name                  = i_name
                                                                      i_authn_mode            = i_authn_mode ).
  ENDMETHOD.


  METHOD zif_api~destination_by_com_arr.
    RETURN cl_http_destination_provider=>create_by_comm_arrangement( comm_scenario  = comm_scenario
                                                                     service_id     = service_id
                                                                     comm_system_id = comm_system_id ).
  ENDMETHOD.


  METHOD zif_api~receive_connection_info.
    IF gt_connection IS NOT INITIAL AND gv_service_name = iv_service_name.
      et_connection = gt_connection.
      RETURN.
    ENDIF.

*       Get connection by Service Name. Ex: FLATX, EINVOICE..
    SELECT *
    FROM ztb_srv_api AS serviceapi
    WHERE service_name = @iv_service_name
    AND is_active = @abap_true
    INTO TABLE @DATA(lt_connection).

    gv_service_name = iv_service_name.
    gt_connection = lt_connection.
    et_connection = gt_connection.
  ENDMETHOD.


  METHOD zif_api~get_destination.
    IF go_destination IS NOT BOUND.
      RAISE EXCEPTION TYPE zcx_core_api_error
        EXPORTING
          textid = zcx_core_api_error=>destination_null.
      .
    ENDIF.
    RETURN go_destination.
  ENDMETHOD.
ENDCLASS.
