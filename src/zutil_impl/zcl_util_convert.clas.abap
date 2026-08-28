CLASS zcl_util_convert DEFINITION
  PUBLIC FINAL
  CREATE PRIVATE
  GLOBAL FRIENDS zcl_core_util.

  PUBLIC SECTION.
    INTERFACES zif_util_convert.

protected section.
  PRIVATE SECTION.
    "Bắt đầu với input typekind_struct2 (deep structure), typekind_table (internal table),  kind_struct (Structured type), kind_table  (Table type)
    METHODS dynamic_data
      IMPORTING i_data        TYPE any
                i_kind_type   TYPE c OPTIONAL "DEFAULT cl_abap_typedescr=>typekind_struct2
                i_name_parent TYPE string OPTIONAL
      CHANGING  co_writer     TYPE REF TO if_sxml_writer OPTIONAL.

    METHODS create_and_fill_by_name
      IMPORTING
                i_type_name   TYPE string
                i_rows        TYPE i DEFAULT 2         "số dòng cho table (mặc định)
                i_depth_max   TYPE i DEFAULT 3         "giới hạn độ sâu
      RETURNING VALUE(r_data) TYPE REF TO data.

    METHODS fill_any
      IMPORTING
        i_descr     TYPE REF TO cl_abap_datadescr
        i_rows      TYPE i
        i_depth     TYPE i
        i_depth_max TYPE i
      CHANGING
        c_data      TYPE any.

    METHODS fill_elementary
      IMPORTING
        i_elem TYPE REF TO cl_abap_elemdescr
        i_idx  TYPE i
      CHANGING
        c_any  TYPE any.
ENDCLASS.



CLASS ZCL_UTIL_CONVERT IMPLEMENTATION.


  METHOD zif_util_convert~json2xml.

  ENDMETHOD.


  METHOD zif_util_convert~xml2json.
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


  METHOD zif_util_convert~abap2xml_xstring.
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


  METHOD zif_util_convert~clean_address.
    DATA: lv_address TYPE string.

    lv_address = i_address.

    CONDENSE lv_address. ", 123, 12312 , , P.ABC ,
    " 1) Xoá dấu phẩy/space ở đầu và cuối
    REPLACE ALL OCCURRENCES OF PCRE `^[\s,]+|[\s,]+$` IN lv_address WITH ``.

    " 2) Nén mọi cụm phẩy (kèm space) liên tiếp thành đúng 1 phẩy
    REPLACE ALL OCCURRENCES OF PCRE `(\s*,\s*)+` IN lv_address WITH `, `.

    RETURN lv_address.
  ENDMETHOD.


  METHOD create_and_fill_by_name.
    DATA: lo_typedescr TYPE REF TO  cl_abap_typedescr,
          lo_datadescr TYPE REF TO cl_abap_datadescr
          .
    DATA: lv_message TYPE string.
    TRY.
        cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = i_type_name
                                             RECEIVING  p_descr_ref    = lo_typedescr
                                             EXCEPTIONS type_not_found = 1 ).
        CASE sy-subrc.
          WHEN 1.
            lv_message = |Type "{ i_type_name }" không tồn tại.|.
            RETURN.
          WHEN OTHERS.

        ENDCASE.

        lo_datadescr ?= lo_typedescr.
        CREATE DATA r_data TYPE (i_type_name).
        ASSIGN r_data->* TO FIELD-SYMBOL(<any>).
        fill_any( EXPORTING i_descr = lo_datadescr i_rows = i_rows i_depth = 0 i_depth_max = i_depth_max
                  CHANGING  c_data = <any> ).
      CATCH cx_root INTO DATA(lx_any).
        " fallback cho các lỗi khác (hiếm khi xảy ra)
        lv_message = |Lỗi khác: { lx_any->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.


  METHOD fill_any.
    IF i_depth > i_depth_max.
      RETURN.
    ENDIF.

    DATA(lv_type_kind) = i_descr->type_kind."i_descr->get_data_type_kind( ).

    CASE lv_type_kind.
      WHEN cl_abap_typedescr=>typekind_struct1 OR cl_abap_typedescr=>typekind_struct2.
        DATA(lo_s) = CAST cl_abap_structdescr( i_descr ).
*        LOOP AT lo_s->components INTO DATA(comp).
        LOOP AT lo_s->get_components( ) INTO DATA(comp).
          ASSIGN COMPONENT comp-name OF STRUCTURE c_data TO FIELD-SYMBOL(<f>).
          IF <f> IS ASSIGNED.
            fill_any( EXPORTING i_descr     = comp-type
                                i_rows      = i_rows
                                i_depth     = i_depth + 1
                                i_depth_max = i_depth_max
                      CHANGING  c_data      = <f> ).
          ENDIF.
        ENDLOOP.

      WHEN cl_abap_typedescr=>typekind_table OR cl_abap_typedescr=>kind_table.
        DATA(lo_t) = CAST cl_abap_tabledescr( i_descr ).
        DATA(lo_line) = lo_t->get_table_line_type( ).

        FIELD-SYMBOLS <tab> TYPE ANY TABLE.
        ASSIGN c_data TO <tab>.

        DO i_rows TIMES.
          DATA lr_line TYPE REF TO data.
          CREATE DATA lr_line TYPE HANDLE lo_line.
          ASSIGN lr_line->* TO FIELD-SYMBOL(<ls>).
          fill_any( EXPORTING i_descr     = lo_line
                              i_rows      = i_rows
                              i_depth     = i_depth + 1
                              i_depth_max = i_depth_max
                    CHANGING  c_data      = <ls> ).
          INSERT <ls> INTO TABLE <tab>.
        ENDDO.

      WHEN OTHERS. "Elementary & special cases
        DATA(lo_e) = CAST cl_abap_elemdescr( i_descr ).
        fill_elementary( EXPORTING i_elem = lo_e i_idx = 1
                         CHANGING  c_any  = c_data ).
    ENDCASE.
  ENDMETHOD.


  METHOD fill_elementary.
    DATA: lorem TYPE string.

    ##NO_TEXT.
    lorem = `Lorem Ipsum is simply dummy text of the printing and typesetting industry. `.
*    && `Lorem Ipsum has been the industry's standard dummy text ever since the 1500s, `
*    && `when an unknown printer took a galley of type and scrambled it to make a type speci`.


    DATA(kind) = i_elem->type_kind.
    DATA(length) = i_elem->length.

    CASE kind.
      WHEN cl_abap_typedescr=>typekind_char OR cl_abap_typedescr=>typekind_csequence.
        c_any = lorem.
      WHEN cl_abap_typedescr=>typekind_string.
        c_any = lorem.
      WHEN cl_abap_typedescr=>typekind_num. "NUMC
        DATA(len) = i_elem->length.
        DATA: lv_numc TYPE c LENGTH 5.
*            CATCH cx_parameter_invalid_range.
        lv_numc = |{ 1 WIDTH = len ALIGN = RIGHT PAD = '0' }|.
        c_any = lv_numc.

      WHEN cl_abap_typedescr=>typekind_int OR
           cl_abap_typedescr=>typekind_int1 OR
           cl_abap_typedescr=>typekind_int2 OR
           cl_abap_typedescr=>typekind_int8.
        c_any = 123."i_idx.

      WHEN cl_abap_typedescr=>typekind_packed OR
           cl_abap_typedescr=>typekind_decfloat16 OR
           cl_abap_typedescr=>typekind_decfloat34 OR
           cl_abap_typedescr=>typekind_float.
        c_any = '123.45'.

      WHEN cl_abap_typedescr=>typekind_date.
        c_any = cl_abap_context_info=>get_system_date( ).

      WHEN cl_abap_typedescr=>typekind_time.
        c_any = cl_abap_context_info=>get_system_time( ). "HHMMSS

      WHEN cl_abap_typedescr=>typekind_utclong.  "ABAP TIMESTAMPL
        GET TIME STAMP FIELD DATA(lv_timestamp).
        c_any = lv_timestamp.

      WHEN cl_abap_typedescr=>typekind_xstring OR
           cl_abap_typedescr=>typekind_hex.
        CLEAR c_any.  "để trống cho an toàn

      WHEN OTHERS.
        "bỏ qua các kiểu không muốn đụng (REF, ENUM, …)
        CLEAR c_any.
    ENDCASE.
  ENDMETHOD.


  METHOD zif_util_convert~abap2xml.
    DATA(lv_xml_xstring) = zif_util_convert~abap2xml_xstring( ia_abap = ia_abap ).
    DATA(lv_xml) = xco_cp=>xstring( lv_xml_xstring )->as_string( xco_cp_character=>code_page->utf_8 )->value.
    REPLACE '<?xml version="1.0" encoding="utf-8"?>' IN lv_xml WITH ''.
    RETURN lv_xml.

  ENDMETHOD.


  METHOD zif_util_convert~abaptype2xml.
    DATA(r_data) = create_and_fill_by_name( i_type_name = i_tabtype_name
                                            i_rows      = i_rows
                                            i_depth_max = 10 ).
    IF r_data IS INITIAL.
      RETURN r_xml.
    ENDIF.

    r_xml = zif_util_convert~abap2xml( ia_abap = r_data->* ).

*    DATA(writer) = CAST if_sxml_writer( cl_sxml_string_writer=>create( type     = if_sxml=>co_xt_xml10
*                                                                       encoding = 'UTF-8' ) ).
*
*    writer->open_element( name = 'FORM' ).
*    dynamic_data( EXPORTING i_data    = r_data->*
*                  CHANGING  co_writer = writer ).
*    writer->close_element( ).
*    DATA(lv_xml_xstring) = CAST cl_sxml_string_writer( writer )->get_output( ).
*    DATA(lv_xml) = xco_cp=>xstring( lv_xml_xstring )->as_string( xco_cp_character=>code_page->utf_8 )->value.
*    REPLACE '<?xml version="1.0" encoding="utf-8"?>' IN lv_xml WITH ''.
*    r_xml = lv_xml.
  ENDMETHOD.


  METHOD zif_util_convert~xml2abap.
  ENDMETHOD.
ENDCLASS.
