CLASS zbp_r_service_def DEFINITION
  PUBLIC
  ABSTRACT
  FINAL
  FOR BEHAVIOR OF zr_service_def .

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_fields,
             name  TYPE string,
             value TYPE string,
           END OF ty_fields,
           tt_fileds TYPE TABLE OF ty_fields,

           BEGIN OF ty_file,
             xsd TYPE xstring,
             xdp TYPE xstring,
             xml TYPE xstring,
           END OF ty_file.
    CLASS-METHODS: get_file
      IMPORTING it_fields       TYPE tt_fileds
                i_instance_name TYPE zservice_name
                i_root_node     TYPE znode_name
                i_is_draft      TYPE abap_boolean
      EXPORTING es_file         TYPE ty_file
                ev_message      TYPE string
                ev_error_flag   TYPE abap_boolean.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZBP_R_SERVICE_DEF IMPLEMENTATION.


  METHOD get_file.
    DATA:
      lv_message     TYPE string,
      lv_service_def TYPE if_fp_fdp_api=>ty_service_definition,
      lv_root_node   TYPE string,
      lv_xml_xstring TYPE xstring,
      lv_is_draft type abap_boolean.

    DATA: lo_fdp_util TYPE REF TO if_fp_fdp_api,
          lt_keys type if_fp_fdp_api=>tt_select_keys,
          lt_keys_draft type if_fp_fdp_api=>tt_select_keys.

    TRY.
*        DATA(lo_store) = NEW zcl_fp_tmpl_store_client(
*          iv_name                  = 'ads-rest-api' "'restapi'  Destination name
*          iv_service_instance_name = 'ZADS_DEMO' "'SAP_COM_0276' Additional properties
*        ).

*        DATA(lo_store) = NEW zcl_fp_tmpl_store_client(
*          iv_use_destination_service = abap_false
*          iv_service_instance_name   = 'ZADSTEMPLSTORE'
*        ).

        lv_service_def = i_instance_name.
        lv_root_node = i_root_node.
        lv_is_draft = abap_true. "i_is_draft.
        CONDENSE: lv_service_def, lv_root_node.

        lo_fdp_util = COND #(
            WHEN i_root_node IS NOT INITIAL THEN cl_fp_fdp_services=>get_instance( iv_service_definition = lv_service_def iv_root_node = lv_root_node )
            ELSE cl_fp_fdp_services=>get_instance( lv_service_def )
        ).


        lt_keys = lo_fdp_util->get_keys( ).

        LOOP AT it_fields INTO DATA(ls_field).
          lt_keys[ name = ls_field-name ]-value = ls_field-value.
        ENDLOOP.

        IF lv_is_draft = i_is_draft.
          lt_keys_draft = VALUE #( ( name = 'ISACTIVEENTITY' value = 'X' data_type = |ABAP_BOOLEAN| ) ).
        ENDIF.

        lv_xml_xstring = lo_fdp_util->read_to_xml_v2( it_select     = lt_keys
                                                      it_select_add = lt_keys_draft ).
        es_file-xml = lv_xml_xstring.
        "convert xstring to text -> .xdp
*        data(lv_xml) = xco_cp=>xstring( lv_xml_xstring )->as_string( xco_cp_character=>code_page->utf_8 )->value.
*        data(lv_xml1) = xco_cp=>xstring( lv_xml_xstring )->as_string( xco_cp_binary=>text_encoding->base64 )->value.
*        es_file-xdp =  xco_cp=>string( lv_xml )->as_xstring( xco_cp_character=>code_page->utf_8 )->value.

        DATA(lv_xsd) = lo_fdp_util->get_xsd_v2( ).
        es_file-xsd = lv_xsd.

      CATCH zcx_fp_tmpl_store_error INTO DATA(exc_tmpl_store).
        lv_message = |Exception occurred: { exc_tmpl_store->get_text( ) }| .
        ev_error_flag = abap_true.
        ev_message = lv_message.

      CATCH cx_fp_fdp_error INTO DATA(exc_fdp).
        lv_message = |Exception occurred: { exc_fdp->get_text( ) }| .

        ev_error_flag = abap_true.
        ev_message = lv_message.


      CATCH cx_root INTO DATA(exc_others).
        lv_message = |Exception occurred: { exc_others->get_text( ) }| .

        ev_error_flag = abap_true.
        ev_message = lv_message.

    ENDTRY.


  ENDMETHOD.
ENDCLASS.
