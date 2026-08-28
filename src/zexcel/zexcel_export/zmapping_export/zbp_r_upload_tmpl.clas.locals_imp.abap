CLASS lhc__file DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS:
      BEGIN OF c_status,
        success   TYPE c VALUE 'S',
        error     TYPE c VALUE 'E',
        warning   TYPE c VALUE 'W',
        inprocess TYPE c VALUE 'I',
      END OF c_status.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR _file RESULT result.

    METHODS getdatafile FOR DETERMINE ON MODIFY
      IMPORTING keys FOR _file~getdatafile.

    METHODS setinitialstatus FOR DETERMINE ON MODIFY
      IMPORTING keys FOR _file~setinitialstatus.

    METHODS setdata FOR DETERMINE ON SAVE
      IMPORTING keys FOR _file~setdata.
    DATA lt_insert TYPE TABLE FOR CREATE zr_upload_tmpl\_datafile.
ENDCLASS.

CLASS lhc__file IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD getdatafile.
    DATA ls_insert LIKE LINE OF lt_insert.
    READ ENTITIES OF zr_upload_tmpl IN LOCAL MODE
  ENTITY _file
  ALL FIELDS WITH CORRESPONDING #( keys )
  RESULT DATA(lt_header).

    " Chỉ còn dùng để chặn sớm khi không có header nào cần xử lý.
    " KHÔNG lấy attachment ở đây nữa - mỗi header phải dùng đúng attachment của chính nó
    " (trước đây code lấy chung lt_header[ 1 ]-attachment cho MỌI header, nên khi xử lý
    " nhiều header cùng lúc, tất cả sẽ bị parse nhầm theo file của header đầu tiên).
    IF lt_header IS INITIAL.
      RETURN.
    ENDIF.

    " ============================================================
    " Đổi file khác -> xoá sạch item _datafile CŨ của (các) header đang xử lý, MỘT LẦN,
    " trước khi parse lại - để dữ liệu item luôn phản ánh đúng file mới nhất, không bị
    " lẫn/cộng dồn với lần upload trước đó. Dùng "keys" (import parameter, đã có type rõ
    " ràng) thay vì dựng VALUE #() lồng nhau - tránh lỗi "No type can be derived...".
    " ============================================================
    DATA lt_delete TYPE TABLE FOR DELETE zr_upload_tmpl\\dataFile.

    READ ENTITIES OF zr_upload_tmpl IN LOCAL MODE
      ENTITY _file
      BY \_datafile
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_existing_items).

    IF lt_existing_items IS NOT INITIAL.
      lt_delete = VALUE #( FOR ls_item IN lt_existing_items ( %tky = ls_item-%tky ) ).

      MODIFY ENTITIES OF zr_upload_tmpl IN LOCAL MODE
        ENTITY datafile
        DELETE FROM lt_delete
        FAILED DATA(lt_delete_failed)
        REPORTED DATA(lt_delete_reported).
    ENDIF.

    DATA: lt_output TYPE TABLE OF zst_excelmapping.
    DATA: lt_data TYPE TABLE OF ztb_tmpl_export,
          ls_data TYPE ztb_tmpl_export.
    FIELD-SYMBOLS: <fs>      TYPE any,
                   <fstitle> TYPE any,
                   <fsvalue> TYPE any.
    DATA: lv_field   TYPE string,
          lv_field_c TYPE string,
          lv_num     TYPE ZDE_numc4.

    DATA: lt_rows TYPE TABLE OF zst_excelmapping.
    LOOP AT lt_header INTO DATA(ls_head).

      " Mỗi header parse lại từ đầu -> lt_insert phải reset mỗi vòng lặp, nếu không dữ liệu
      " của header trước sẽ bị insert lặp lại (cộng dồn) vào lần MODIFY ENTITIES của header sau.
      CLEAR: lt_insert.

      " Get attachment value from THIS instance (không dùng chung của header đầu tiên nữa)
      FINAL(lv_attachment) = ls_head-attachment.
      IF lv_attachment IS INITIAL.
        CONTINUE.
      ENDIF.

      FINAL(lo_xlsx) = xco_cp_xlsx=>document->for_file_content( iv_file_content = lv_attachment )->read_access( ).


      FINAL(lo_worksheet) = lo_xlsx->get_workbook( )->worksheet->at_position( 1 ). " worksheet

      FINAL(lo_selection_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to( )->get_pattern( ).

      FINAL(lo_execute) = lo_worksheet->select( lo_selection_pattern
        )->row_stream(
        )->operation->write_to( REF #( lt_rows ) )->if_xco_xlsx_ra_operation~execute( ).
      FIELD-SYMBOLS: <fs_val>       TYPE any,
                     <fs_val_width> TYPE any,
                     <fs_val_c0001> TYPE any.

      DATA: lv_col  TYPE i,
            lv_col_s type i,
            lv_text TYPE string.
      DATA: wa_cfg TYPE ztb_tmpl_export,
            it_cfg TYPE TABLE OF ztb_tmpl_export,
            it_cfg_1  TYPE TABLE OF ztb_tmpl_export.
      DATA: lv_row TYPE int1.
      DATA: iv_value       TYPE string,
            cv_text        TYPE string,
            cv_style       TYPE string,
            cv_level       TYPE i,
            cv_merge_ngang TYPE i,
            cv_merge_doc   TYPE i,
            cv_font_color  TYPE zde_char02,
            cv_bg_color    TYPE zde_char02,
            lv_color       TYPE zde_char02,
            lv_itemlevel   TYPE zde_char02.
      DATA: lv_tmp      TYPE string,
            lv_field_tp TYPE string,
            lv_c0001    TYPE string VALUE 'C0001',
            lv_col_num  TYPE ZDE_numc4.
      READ TABLE lt_rows INDEX 1 INTO DATA(ls_widthcolumn).
      DELETE lt_rows INDEX 1.

      if ls_head-report_name <> 'GEN'.
      LOOP AT lt_rows INTO DATA(wa_template).
        lv_row += 1.
        ASSIGN COMPONENT lv_c0001
          OF STRUCTURE wa_template
          TO <fs_val_c0001>.

        IF <fs_val_c0001> IS ASSIGNED.
          TRANSLATE <fs_val_c0001> TO UPPER CASE.
        ENDIF.
          CLEAR wa_cfg.
   if <fs_val_C0001> IS ASSIGNED .
          SPLIT <fs_val_C0001> AT '_' INTO wa_cfg-layout
                               wa_cfg-itemname
                                wa_cfg-levelname
                               wa_cfg-zlevelvalue
                               wa_cfg-item_c2
                               wa_cfg-item_c3
                               wa_cfg-item_c4.
          ENDIF.
          IF <fs_val_C0001> IS INITIAL.
  " Nếu muốn bỏ luôn dòng khi C001 rỗng
   CONTINUE. "(ở loop ngoài)
ENDIF.
        DO.
          lv_col = sy-index.
          lv_col_num = lv_col.
          lv_col_num = |{ lv_col_num ALPHA = IN }|.
          lv_field_tp = |C{ lv_col_num }|.
          ASSIGN COMPONENT lv_field_tp
            OF STRUCTURE wa_template
            TO <fs_val>.

          IF sy-subrc <> 0.
            EXIT.
          ENDIF.

          IF <fs_val> IS INITIAL AND lv_col_num <> '0001'.
  CONTINUE.
ENDIF.


          wa_cfg-report_name = ls_head-report_name.
         wa_cfg-template = ls_head-template.
          wa_cfg-row_num     = lv_row.
          wa_cfg-col_num     = lv_col - 1.
          IF lv_col_num <> '0001'.
          iv_value  = <fs_val>.
           TRANSLATE iv_value TO UPPER CASE.
          " VALUE: <FIELD_NAME>
          FIND REGEX '<([^>/]+)>' IN iv_value SUBMATCHES cv_text.
          IF cv_text IS INITIAL.
            cv_text = iv_value.
          ENDIF.
          " STYLE: /<STYLE>
          FIND REGEX '/<([^>]+)>' IN iv_value SUBMATCHES cv_style.

          " LEVEL: <n>
          FIND REGEX '<([0-9]+)>' IN iv_value SUBMATCHES lv_tmp.
          IF sy-subrc = 0.
            cv_level = lv_tmp.
          ENDIF.

          " 3. MERGE NGANG -<n>
          FIND REGEX '-<([0-9]+)>' IN iv_value SUBMATCHES lv_num.
          IF sy-subrc = 0.
            cv_merge_ngang = lv_num.
          ENDIF.
          CLEAR: lv_num.
          " 4. MERGE DỌC |<n>
          FIND REGEX '\|<([0-9]+)>' IN iv_value SUBMATCHES  lv_num.
          IF sy-subrc = 0.
            cv_merge_doc = lv_num.
          ENDIF.
          CLEAR: lv_num.
          " =========================
          " COLOR: 2 ký tự CUỐI (VD: BR)
          " =========================
          FIND REGEX '([A-Z]{1,2})$' IN iv_value SUBMATCHES lv_color.
          IF sy-subrc = 0.
            cv_bg_color   = lv_color+0(1). " B
            cv_font_color = lv_color+1(1). " R
          ENDIF.

          ASSIGN COMPONENT lv_field_tp
                     OF STRUCTURE ls_widthcolumn
                     TO <fs_val_width>.

          IF sy-subrc <> 0.
            EXIT.
          ENDIF.

          IF <fs_val_width> IS NOT INITIAL.
            wa_cfg-width = <fs_val_width>.
          ENDIF.
          wa_cfg-style =  cv_style.
          wa_cfg-level_num =  cv_level .
          wa_cfg-merge_ngang = cv_merge_ngang.
          wa_cfg-merge_doc =  cv_merge_doc.
          wa_cfg-bg_color =  cv_bg_color.
          wa_cfg-font_color =  cv_font_color.
          wa_cfg-value = cv_text.
          lv_col_s = 1.
           APPEND wa_cfg TO it_cfg.
          ELSE.

          APPEND wa_cfg TO it_cfg_1.
          ENDIF.

          CLEAR: cv_style,cv_level, cv_merge_ngang,cv_merge_doc, cv_bg_color, cv_font_color, lv_itemlevel.

        ENDDO.
        if lv_col_s IS NOT INITIAL.
        DELETE  it_cfg_1 where row_num = wa_cfg-row_num.
        ENDIF.
CLEAR: lv_col_s.

      ENDLOOP.
    DATA:  lv_tabix TYPE i.
    APPEND LINES OF it_cfg_1 TO it_cfg.
LOOP AT  it_cfg INTO wa_cfg.
FINAL(lv_tabix1) = sy-tabix.

          APPEND VALUE #(  %is_draft = ls_head-%is_draft
                        uuid      = ls_head-uuid
                        %target   = VALUE #( ( %cid           = lv_tabix1
                                                    %is_draft              = ls_head-%is_draft
                                                    uuid                   = ls_head-uuid
                                                    report_name = wa_cfg-report_name
                                                    template =  wa_cfg-template
                                                    row_num = wa_cfg-row_num
                                                    col_num = wa_cfg-col_num
                                                    value = wa_cfg-value
                                                    style = wa_cfg-style
                                                    mergengang = wa_cfg-merge_ngang
                                                    mergedoc = wa_cfg-merge_doc
                                                    levelnum = wa_cfg-level_num
                                                    bgcolor = wa_cfg-bg_color
                                                    fontcolor = wa_cfg-font_color
                                                    layout = wa_cfg-layout
                                                    itemname = wa_cfg-itemname
                                                    levelname = wa_cfg-levelname
                                                    zlevelvalue = wa_cfg-zlevelvalue
                                                    filelocation = wa_cfg-file_location
                                                    width = wa_cfg-width
                                                         createdby              = ls_head-createdby
                                                         createdat              = ls_head-createdat
                                                         locallastchangedby     = ls_head-locallastchangedby
                                                         locallastchangedat     = ls_head-locallastchangedat
                                                         lastchangedat          = ls_head-lastchangedat ) ) )
                         TO lt_insert.

ENDLOOP.

      IF lt_insert IS NOT INITIAL.
        MODIFY ENTITIES OF zr_upload_tmpl IN LOCAL MODE
                      ENTITY _file
                      CREATE BY \_datafile
                      FIELDS ( report_name template row_num col_num value style mergengang mergedoc levelnum width bgcolor fontcolor layout itemname levelname zlevelvalue
                               createdat
                               createdby
                               locallastchangedat
                               locallastchangedby
                               lastchangedat )
                      WITH lt_insert
                      FAILED DATA(lt_preview_fail)
                      REPORTED DATA(lt_preview_reported).

      ENDIF.

ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD setinitialstatus.
    READ ENTITIES OF zr_upload_tmpl IN LOCAL MODE
     ENTITY _file
     ALL FIELDS WITH CORRESPONDING #( keys )
     RESULT DATA(lt_header).

    MODIFY ENTITIES OF zr_upload_tmpl IN LOCAL MODE
    ENTITY _file
    UPDATE FIELDS ( status )
    WITH VALUE #( FOR ls_header IN lt_header (
                    %tky = ls_header-%tky
                    status = c_status-inprocess
                    ) )
    FAILED DATA(lt_failed)
    REPORTED DATA(lt_reported).
  ENDMETHOD.

  METHOD setdata.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_zr_upload_tmpl DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_zr_upload_tmpl IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
