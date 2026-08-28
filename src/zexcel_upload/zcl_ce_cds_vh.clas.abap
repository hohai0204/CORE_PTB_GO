CLASS zcl_ce_cds_vh DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES: if_rap_query_provider.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_CE_CDS_VH IMPLEMENTATION.


  METHOD if_rap_query_provider~select.
    DATA: lt_data_output TYPE TABLE OF zi_cds_views_vh.
    DATA: lv_sql_filter TYPE string.
    DATA: view_name       TYPE string,
          table_view_name TYPE string.
    DATA: lv_base_condition TYPE string.

    TRY.
        CHECK io_request->is_data_requested( ).
        DATA(rt_requested_elements) = io_request->get_requested_elements( ).
        DATA(lt_sort) = io_request->get_sort_elements( ).
        DATA(lv_top) = io_request->get_paging( )->get_page_size( ).
        DATA(lv_skip) = io_request->get_paging( )->get_offset( ).
        DATA(lt_filter_ranges) = io_request->get_filter( )->get_as_ranges( ).
        view_name = io_request->get_entity_id( ).

        lv_base_condition = |ABAPObjectIsDeleted = '' AND ABAPObjectType = 'DDLS' AND ABAPObject LIKE 'ZR_%'|.

        IF lv_top IS INITIAL.
          lv_top = 50.
        ENDIF.

        " Lấy filter từ thanh Selection Field (ví dụ user gõ EntityName = 'ZSALES*')
        lv_sql_filter = io_request->get_filter( )->get_as_sql_string( ).
        DATA(lv_search_string) = io_request->get_search_expression( ).


        IF lv_sql_filter IS NOT INITIAL.
          lv_sql_filter = |({ lv_base_condition }) AND ({ lv_sql_filter })|.
        ELSE.
          lv_sql_filter = lv_base_condition.
        ENDIF.

        IF lv_search_string IS NOT INITIAL.
          " Tạo điều kiện search LIKE '%...%'
          DATA(lv_search_sql) = |ABAPObject LIKE '%{ cl_abap_dyn_prg=>escape_quotes( lv_search_string ) }%'|.
          lv_sql_filter &&= | AND ( { lv_search_sql } )|.
        ENDIF.

        CONDENSE lv_sql_filter.

        SELECT abapobject AS entityname,
               abappackage AS developmentpackage
          FROM i_custabapobjdirectoryentry
          WHERE (lv_sql_filter)
          ORDER BY abapobject, abappackage
          INTO CORRESPONDING FIELDS OF TABLE @lt_data_output
          OFFSET @lv_skip
          UP TO @lv_top ROWS.

        SELECT COUNT( 1 ) FROM i_custabapobjdirectoryentry WHERE (lv_sql_filter) INTO @DATA(lv_total).

        io_response->set_data( lt_data_output ).

        IF io_request->is_total_numb_of_rec_requested(  ).
          io_response->set_total_number_of_records( lv_total ).
        ENDIF.
##no_handler
      CATCH cx_root INTO DATA(lx_root).
        " Xử lý lỗi nếu có
    ENDTRY.


  ENDMETHOD.
ENDCLASS.
