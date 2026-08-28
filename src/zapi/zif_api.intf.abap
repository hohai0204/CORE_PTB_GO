INTERFACE zif_api
  PUBLIC.
  TYPES ty_service_name TYPE c LENGTH 80.
  TYPES tt_service_api TYPE STANDARD TABLE OF ztb_srv_api.

  METHODS create_destination
    RETURNING VALUE(ro_http_destination) TYPE REF TO if_http_destination
    RAISING   zcx_core_api_error.

  METHODS get_destination
    RETURNING VALUE(ro_http_destination) TYPE REF TO if_http_destination

    RAISING   zcx_core_api_error.

  METHODS create_destination_by_service
    IMPORTING iv_service_name            TYPE ty_service_name
    RETURNING VALUE(ro_http_destination) TYPE REF TO if_http_destination
    RAISING   zcx_core_api_error.

  METHODS destination_by_cloud_dest
    IMPORTING i_name                    TYPE string
              i_service_instance_name   TYPE if_a4c_cp_service=>ty_service_instance_name OPTIONAL
              i_authn_mode              TYPE if_a4c_cp_service=>authn_mode               DEFAULT if_a4c_cp_service=>user_propagation
    RETURNING VALUE(r_http_destination) TYPE REF TO if_http_destination
    RAISING   cx_http_dest_provider_error.

  METHODS destination_by_com_arr
    IMPORTING comm_scenario             TYPE if_com_management=>ty_cscn_id
              service_id                TYPE if_com_management=>ty_cscn_outb_srv_id OPTIONAL
              comm_system_id            TYPE if_com_management=>ty_cs_id            OPTIONAL
    RETURNING VALUE(r_http_destination) TYPE REF TO if_http_destination
    RAISING   cx_http_dest_provider_error.

  METHODS get_request
    RETURNING VALUE(ro_request) TYPE REF TO if_web_http_request
    RAISING   zcx_core_api_error.

  METHODS execute
    IMPORTING i_method           TYPE if_web_http_client=>method
    RETURNING VALUE(ro_response) TYPE REF TO if_web_http_response
    RAISING   zcx_core_api_error.

  METHODS close_request
    RAISING zcx_core_api_error.

  METHODS receive_connection_info
    IMPORTING iv_service_name TYPE ty_service_name
    EXPORTING et_connection   TYPE tt_service_api
    RAISING   zcx_core_api_error.

ENDINTERFACE.
