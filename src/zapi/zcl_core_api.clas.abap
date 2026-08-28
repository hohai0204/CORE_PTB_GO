CLASS zcl_core_api DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    CONSTANTS: gc_default_version TYPE string VALUE 'V1'.

    CLASS-METHODS get_request
      IMPORTING i_version         TYPE string DEFAULT gc_default_version
      RETURNING VALUE(ro_request) TYPE REF TO if_web_http_request
      RAISING   zcx_core_api_error.

    CLASS-METHODS execute
      IMPORTING i_method           TYPE if_web_http_client=>method
                i_version          TYPE string DEFAULT gc_default_version
      RETURNING VALUE(ro_response) TYPE REF TO if_web_http_response
      RAISING   zcx_core_api_error.

    CLASS-METHODS close_request
      IMPORTING i_version TYPE string DEFAULT gc_default_version
      RAISING   zcx_core_api_error.

    CLASS-METHODS create_destination_by_service
      IMPORTING i_service_name TYPE zif_api=>ty_service_name
                i_version      TYPE string DEFAULT gc_default_version
      RETURNING VALUE(ro_dest) TYPE REF TO if_http_destination
      RAISING   zcx_core_api_error.

    CLASS-METHODS get_destination
      IMPORTING i_version             TYPE string DEFAULT gc_default_version
      RETURNING VALUE(ro_destination) TYPE REF TO if_http_destination
      RAISING   zcx_core_api_error.

    CLASS-METHODS receive_connection_info
      IMPORTING i_service_name TYPE zif_api=>ty_service_name
                i_version      TYPE string DEFAULT gc_default_version
      EXPORTING et_connection  TYPE zif_api=>tt_service_api
      RAISING   zcx_core_api_error.

    ..

  PROTECTED SECTION.
  PRIVATE SECTION.
    TYPES: ty_class_name TYPE c LENGTH 30.

    CLASS-DATA:
      go_destination  TYPE REF TO if_http_destination,
      go_client       TYPE REF TO if_web_http_client,
      gv_use_dest_srv TYPE abap_boolean.
    .
    CLASS-DATA go_api TYPE REF TO zif_api.
    CLASS-DATA gv_def_srv_api TYPE string VALUE gc_default_version.

    CLASS-METHODS get_classname
      IMPORTING i_version       TYPE string
      RETURNING VALUE(rv_class) TYPE ty_class_name
      RAISING   zcx_core_api_error.

    CLASS-METHODS get_service_api
      IMPORTING i_version TYPE string
      RETURNING VALUE(ro) LIKE go_api
      RAISING   zcx_core_api_error.
ENDCLASS.



CLASS ZCL_CORE_API IMPLEMENTATION.


  METHOD get_service_api.
    DATA lv_classname TYPE ty_class_name.

    lv_classname = get_classname( i_version = i_version ).
    DATA lo TYPE REF TO object.
    CREATE OBJECT lo TYPE (lv_classname).
    go_api ?= lo.
    ro = go_api.
  ENDMETHOD.


  METHOD receive_connection_info.
    get_service_api( i_version = i_version )->receive_connection_info( EXPORTING iv_service_name = i_service_name
                                                                       IMPORTING et_connection   = et_connection ).

  ENDMETHOD.


  METHOD close_request.
    get_service_api( i_version = i_version )->close_request( ).
  ENDMETHOD.


  METHOD get_request.
    RETURN get_service_api( i_version = i_version )->get_request( ).
  ENDMETHOD.


  METHOD create_destination_by_service.
    RETURN get_service_api( i_version = i_version )->create_destination_by_service( iv_service_name = i_service_name ).
  ENDMETHOD.


  METHOD get_destination.
    RETURN get_service_api( i_version = i_version )->get_destination(  ).
  ENDMETHOD.


  METHOD get_classname.
    DATA(lv_ver) = to_upper( i_version ).
    IF lv_ver IS INITIAL.
      lv_ver = gv_def_srv_api.
    ENDIF.

    CASE lv_ver.
      WHEN 'V1'. rv_class = 'ZCL_API_IMPL'.
      WHEN 'V2'.
        rv_class = 'ZCL_API_IMPL_V2'.
      WHEN OTHERS.
        rv_class = 'ZCL_API_IMPL'.
    ENDCASE.

    RETURN rv_class.
  ENDMETHOD.


  METHOD execute.
    RETURN get_service_api( i_version = i_version )->execute( i_method = i_method ).

  ENDMETHOD.
ENDCLASS.
