CLASS zcl_format_transformer DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE
  GLOBAL FRIENDS zcl_format_utilities.

  PUBLIC SECTION.
    INTERFACES zif_xml_converter.

    "Bắt đầu với input typekind_struct2 (deep structure), typekind_table (internal table),  kind_struct (Structured type), kind_table  (Table type)
    METHODS dynamic_data
      IMPORTING i_data        TYPE any
                i_kind_type   TYPE c OPTIONAL "DEFAULT cl_abap_typedescr=>typekind_struct2
                i_name_parent TYPE string OPTIONAL
      CHANGING  co_writer     TYPE REF TO if_sxml_writer OPTIONAL.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_FORMAT_TRANSFORMER IMPLEMENTATION.


  METHOD zif_xml_converter~abap2xml.
    DATA(lv_xml_xstring) = zif_xml_converter~abap2xml_xstring( ia_abap = ia_abap ).
    DATA(lv_xml) = xco_cp=>xstring( lv_xml_xstring )->as_string( xco_cp_character=>code_page->utf_8 )->value.
    REPLACE '<?xml version="1.0" encoding="utf-8"?>' IN lv_xml WITH ''.
    RETURN lv_xml.
  ENDMETHOD.


  METHOD zif_xml_converter~abap2xml_xstring.
    DATA(writer) = CAST if_sxml_writer( cl_sxml_string_writer=>create( type     = if_sxml=>co_xt_xml10
                                                                       encoding = 'UTF-8' ) ).

    writer->open_element( name = 'ROOT' ).
    dynamic_data( EXPORTING i_data      = ia_abap
*                            i_kind_type = cl_abap_typedescr=>typekind_struct2
                  CHANGING  co_writer   = writer ).
    writer->close_element( ).

    DATA(lv_xml_xstring) = CAST cl_sxml_string_writer( writer )->get_output( ).
    RETURN lv_xml_xstring.
  ENDMETHOD.


  METHOD dynamic_data.
    DATA lo_table_descr         TYPE REF TO cl_abap_tabledescr.
    DATA lo_struct_descr        TYPE REF TO cl_abap_structdescr.
    DATA lo_struct_descr1       TYPE REF TO cl_abap_structdescr.
    DATA lo_line_type           TYPE REF TO cl_abap_typedescr.
    DATA lt_components          TYPE cl_abap_structdescr=>component_table.
*    DATA lt_comp_tab            TYPE STANDARD TABLE OF abap_compdescr.
    DATA ls_component           TYPE cl_abap_structdescr=>component.
    DATA lo_data_descr          TYPE REF TO cl_abap_datadescr.
    DATA lv_abap_kind_type      TYPE abap_typekind.
    DATA lv_abap_kind_type_comp TYPE abap_typekind.

*    DATA lv_field_name_mapping TYPE string.
    DATA lv_row_index           TYPE i.
    FIELD-SYMBOLS <lv_field> TYPE any.

    TRY.

        lo_data_descr ?= cl_abap_typedescr=>describe_by_data( i_data ).
        lv_abap_kind_type = lo_data_descr->type_kind. " i_kind_type.

        IF lv_abap_kind_type = cl_abap_typedescr=>typekind_table OR lv_abap_kind_type = cl_abap_typedescr=>kind_table.
          lo_table_descr = CAST cl_abap_tabledescr( lo_data_descr ).
          lo_line_type = lo_table_descr->get_table_line_type( ).
          lo_struct_descr ?= lo_line_type.
          LOOP AT i_data ASSIGNING FIELD-SYMBOL(<lfs_tab_line>).
            co_writer->open_element(
                name = COND #( WHEN i_name_parent IS NOT INITIAL THEN |{ i_name_parent }_LINE| ELSE 'LINE' ) ).
            dynamic_data( EXPORTING i_data    = <lfs_tab_line>
                          CHANGING  co_writer = co_writer ).
            co_writer->close_element( ).
          ENDLOOP.
          RETURN.
        ELSE.
          lo_struct_descr = CAST cl_abap_structdescr( lo_data_descr ).
        ENDIF.

        lt_components = lo_struct_descr->get_components( ).
*        lt_comp_tab = lo_struct_descr->components.

        LOOP AT lt_components INTO ls_component.
          lv_row_index = sy-tabix.
          lv_abap_kind_type_comp = ls_component-type->type_kind.

          IF ls_component-as_include = abap_true.
            lo_struct_descr1 ?= ls_component-type.
*            APPEND LINES OF lo_struct_descr1->get_components( ) TO lt_components.
            lv_row_index += 1.
            INSERT LINES OF lo_struct_descr1->get_components( ) INTO lt_components INDEX lv_row_index.
            CONTINUE.
          ENDIF.

          ASSIGN COMPONENT ls_component-name OF STRUCTURE i_data TO <lv_field>.
          IF <lv_field> IS NOT ASSIGNED.
            CONTINUE.
          ENDIF.

*          lv_field_name_mapping = name_mappings_request-preview_invoice[ abap = to_lower( ls_component-name ) ]-json.
          " lv_field_name_mapping = ls_component-name.
          co_writer->open_element( name = ls_component-name ).

          CASE lv_abap_kind_type_comp.
            WHEN cl_abap_typedescr=>typekind_table OR cl_abap_typedescr=>kind_table.
              dynamic_data( EXPORTING i_data        = <lv_field>
                                      i_kind_type   = lv_abap_kind_type_comp
                                      i_name_parent = ls_component-name     " Using for line item
                            CHANGING  co_writer     = co_writer ).
            WHEN cl_abap_typedescr=>typekind_struct1 OR cl_abap_typedescr=>typekind_struct2.
              dynamic_data( EXPORTING i_data      = <lv_field>
                                      i_kind_type = lv_abap_kind_type_comp
                            CHANGING  co_writer   = co_writer ).
              ##WHEN_DOUBLE_OK
            WHEN cl_abap_typedescr=>typekind_string
                OR cl_abap_typedescr=>typekind_num
                OR cl_abap_typedescr=>typekind_int
                OR cl_abap_typedescr=>typekind_int1
                OR cl_abap_typedescr=>typekind_int2
                OR cl_abap_typedescr=>typekind_int8
                OR cl_abap_typedescr=>typekind_char
                OR cl_abap_typedescr=>typekind_date
                OR cl_abap_typedescr=>typekind_decfloat
                OR cl_abap_typedescr=>typekind_decfloat16
                OR cl_abap_typedescr=>typekind_decfloat34
                OR cl_abap_typedescr=>typekind_float
                OR cl_abap_typedescr=>typekind_packed
                OR cl_abap_typedescr=>typekind_time
                OR cl_abap_typedescr=>typekind_utclong
                OR cl_abap_typedescr=>typekind_hex.

              co_writer->write_value( CONV #( <lv_field> ) ).

          ENDCASE.

          co_writer->close_element( ).
        ENDLOOP.

      CATCH cx_sxml_state_error INTO DATA(lx_sxml_error).
        " TODO: variable is assigned but never used (ABAP cleaner)
        DATA(lv_error_message) = lx_sxml_error->get_text( ).

      CATCH cx_sxml_name_error INTO DATA(lx_sxml_name_error).
        " TODO: variable is assigned but never used (ABAP cleaner)
        DATA(lv_error_message_1) = lx_sxml_name_error->get_text( ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
