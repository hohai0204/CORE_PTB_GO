CLASS zcl_export_excel_xlsx DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES: tt_template TYPE TABLE OF ztb_tmpl_export.
    TYPES: tt_template_v1 TYPE STANDARD TABLE OF ztb_tmpl_export with emPTY KEY.
    DATA: lo_style       TYPE REF TO zcl_get_style_tmpl_export.
    DATA:  lt_styles    TYPE if_xco_xlsx_style=>list.
    METHODS export_excel
      IMPORTING
                iv_template TYPE char72
                iv_report   TYPE char72
                it_data     TYPE ANY TABLE
                iv_generate TYPE zde_char1
      EXPORTING lv_context  TYPE zde_attachment_tmpl.
    METHODS export_excel_V1
      IMPORTING
                iv_template TYPE char72
                iv_report   TYPE char72
                it_data     TYPE ANY TABLE
                iv_generate TYPE zde_char1
      EXPORTING lv_context  TYPE zde_attachment_tmpl.
    METHODS export_header
      IMPORTING
                iv_template  TYPE char72
                iv_report    TYPE char72
                it_data      TYPE ANY TABLE
                iv_generate  TYPE zde_char1
                iv_type      TYPE char72
                ls_data      TYPE any
                iv_sheet     TYPE i
      EXPORTING lo_worksheet TYPE REF TO if_xco_xlsx_wa_worksheet .
    METHODS export_item
      IMPORTING
                iv_template  TYPE char72
                iv_report    TYPE char72
                it_data      TYPE ANY TABLE
                iv_generate  TYPE zde_char1
                lt_template  TYPE tt_template
                ls_data      TYPE any
                lo_worksheet TYPE REF TO if_xco_xlsx_wa_worksheet
      EXPORTING ro_worksheet TYPE REF TO if_xco_xlsx_wa_worksheet .

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_EXPORT_EXCEL_XLSX IMPLEMENTATION.


  METHOD export_header.
    DATA:
          lv_sheetname TYPE string.

    DATA: lv_itemmax      TYPE i,
          lv_itemmin      TYPE i,
          lv_itemtran     TYPE i,
          lv_lineitemdata TYPE i,
          lv_counttp      TYPE i,
          lv_count_lut    TYPE i,
          lv_itemline     TYPE i.
*    FIELD-SYMBOLS: <lt_table> TYPE STANDARD TABLE,
*                   <ls_data>  TYPE any.

*    ASSIGN it_data TO <lt_table>.
    IF iv_generate IS INITIAL.
      DATA(lo_excel) = xco_cp_xlsx=>document->empty( )->write_access( ).
    ELSE.

      SELECT SINGLE attachment FROM ztb_upload_tmpl WHERE report_name = 'GEN' AND template = 'GENARATE' INTO @DATA(lv_attachment) .
      IF sy-subrc = 0.
        lo_excel = xco_cp_xlsx=>document->for_file_content( lv_attachment )->write_access( ).
      ENDIF.

    ENDIF.


    SELECT
        row_num ,
        col_num ,
          value ,
          style ,
          merge_ngang ,
          merge_doc,
          width   ,
          layout,
          itemname,
          levelname,
         zlevelvalue
        FROM ztb_tmpl_export
        WHERE  report_name = @iv_report
        AND  template = @iv_template
        ORDER BY row_num ,
        col_num
        INTO TABLE @DATA(lt_template).
    SELECT  col_num , MAX( width ) AS width
    FROM @lt_template AS template
    WHERE col_num <> 0
    GROUP BY col_num
    ORDER BY col_num
    INTO TABLE @DATA(lt_width).
data: lv_sheet     TYPE i.
lv_sheet = iv_sheet.
    " Define sheet
    lv_sheet += 1.
    lv_sheetname = |Sheet{ lv_sheet }|.
if lv_sheet = 1.
      lo_worksheet = lo_excel->get_workbook(  )->worksheet->at_position( lv_sheet ).

      ELSE.
      lo_worksheet = lo_excel->get_workbook(  )->add_new_sheet(  ).
      ENDIF.
    lo_worksheet->set_name( lv_sheetname ).
    lo_worksheet->set_tab_color( xco_cp_xlsx=>color->standard->orange ).

    DATA: lv_colwidth TYPE i,
          lv_width    TYPE f.
    LOOP AT lt_width INTO DATA(ls_width).
      lv_colwidth = ls_width-col_num.
      lv_width = ls_width-width.
      lo_worksheet->column(
        xco_cp_xlsx=>coordinate->for_numeric_value( lv_colwidth )
      )->set_width( lv_width ).

    ENDLOOP.


    DATA: lo_style       TYPE REF TO zcl_get_style_tmpl_export.
    lo_style = NEW #( ).
    DATA:  lt_styles    TYPE if_xco_xlsx_style=>list.

    DATA: lv_field   TYPE char72,
          lv_row     TYPE i,
          lv_col     TYPE i,
          lv_row_mer TYPE i,
          lv_col_mer TYPE i.

    DATA : lv_rowbr TYPE i,
           lv_colbr TYPE i.
    FIELD-SYMBOLS <ft_tbitem> TYPE ANY TABLE.
    DATA: lv_start TYPE zde_char1.
    DATA(lo_border) = xco_cp_xlsx=>style->border( ).
    lo_border->set_outline(
      io_style = xco_cp_xlsx=>border_style->thin
      io_color = xco_cp_xlsx=>color->standard->black
    ).
    LOOP AT lt_template INTO DATA(ls_template) WHERE layout = 'HEADER' ."iv_headerline   .
      lv_col = ls_template-col_num.
      lv_field = ls_template-value.
      lv_row_mer = ls_template-row_num.
      IF ls_template-col_num = 0.
        lv_col_mer = 1.
      ELSE.
        lv_col_mer = ls_template-col_num.
      ENDIF.
      "header template=======================================================
      IF  lv_start IS INITIAL.
        lo_worksheet->cursor(
             EXPORTING
               io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
               io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
             RECEIVING
               ro_cursor = DATA(lo_cursor)
           ).
        lv_start = 'X'.
      ELSE.
        lo_worksheet->cursor(
             EXPORTING
               io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
               io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
             RECEIVING
               ro_cursor = lo_cursor
           ).
      ENDIF.



      ASSIGN COMPONENT lv_field OF STRUCTURE ls_data TO FIELD-SYMBOL(<lfv_value>).
      IF <lfv_value> IS ASSIGNED AND lv_field IS NOT INITIAL.
        lo_style->get_style( EXPORTING iv_fieldname = lv_field
                                       iv_row = ls_template-row_num
                                       iv_col = ls_template-col_num
                                       iv_border = ''
                                       iv_report = iv_report
                                       iv_template = iv_template
                                     IMPORTING it_styles = lt_styles ).
        lv_row = ls_template-row_num.
        lo_cursor->get_cell( )->value->write_from( <lfv_value> ).
        lo_cursor->get_cell( )->apply_styles( it_styles = lt_styles ).
        UNASSIGN : <lfv_value>.
      ENDIF.
      IF ls_template-merge_ngang > 0 OR ls_template-merge_doc > 0 .
        " Merge cell
        DATA(lo_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
          )->from_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
          )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
          )->to_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer +  ls_template-merge_ngang )
          )->to_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer +  ls_template-merge_doc )
          )->get_pattern( ).
        lo_worksheet->merge_cells( lo_pattern ).

        IF ls_template-merge_ngang IS NOT INITIAL.
          lv_colbr = lv_col_mer.
          lv_rowbr = lv_row_mer.
          DO ls_template-merge_ngang TIMES.
            lv_colbr = lv_colbr + 1.
            lo_worksheet->cursor(
                       EXPORTING
                         io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                         io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                       RECEIVING
                         ro_cursor = lo_cursor
                     ).
          ENDDO.
        ENDIF.
        IF ls_template-merge_doc IS NOT INITIAL.
          lv_colbr = lv_col_mer  .
          lv_rowbr = lv_row_mer.
          DO ls_template-merge_doc TIMES.
            lv_rowbr =  lv_rowbr + 1.
            lo_worksheet->cursor(
                       EXPORTING
                         io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                         io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                       RECEIVING
                         ro_cursor = lo_cursor
                     ).
          ENDDO.
        ENDIF.
      ENDIF.

      CLEAR: lt_styles, lv_col_mer, lv_row_mer, lv_field, lv_colbr, lv_rowbr.
    ENDLOOP.
  ENDMETHOD.


  METHOD export_item.

    DATA: lv_rowitem    TYPE i,
          lv_fieldvevel TYPE string.

    DATA: lv_itemmax      TYPE i,
          lv_itemmin      TYPE i,
          lv_itemtran     TYPE i,
          lv_lineitemdata TYPE i,
          lv_counttp      TYPE i,
          lv_count_lut    TYPE i,
          lv_itemline     TYPE i.
    SELECT DISTINCT
  itemname,
  MIN( row_num ) AS rowmin,
  COUNT( DISTINCT row_num ) AS count
   FROM @lt_template AS data
   WHERE itemname IS NOT INITIAL
   GROUP BY itemname
    ORDER BY rowmin
   INTO TABLE @DATA(lt_listitem).

    SELECT DISTINCT
  itemname,
  levelname,
  zlevelvalue,
  MIN( row_num ) AS rowmin
   FROM @lt_template AS data
   WHERE  levelname IS NOT INITIAL
   GROUP BY itemname,levelname,zlevelvalue
   ORDER BY rowmin
   INTO TABLE @DATA(lt_itemlevel).

    SELECT MIN( row_num ) AS rowmin, MAX( row_num ) AS rowmax
    FROM @lt_template AS data
     WHERE itemname IS NOT INITIAL
    INTO ( @lv_itemmin, @lv_itemmax ).
    lv_itemline = ( lv_itemmax - lv_itemmin ).

    SELECT MAX( row_num ) AS rowmax
    FROM @lt_template AS data
     WHERE itemname IS NOT INITIAL
    INTO @DATA(lv_maxitemrow) .
    SELECT MAX( row_num ) AS rowmax
        FROM @lt_template AS data
         WHERE layout = 'ITEM'
        INTO @DATA(lv_maxitemlayout) .
    IF lv_maxitemlayout > lv_maxitemrow.
      SELECT DISTINCT 'LAST' AS itemname,
MAX( row_num ) + 1 AS rowmin
FROM @lt_template AS data
WHERE layout = 'ITEM' AND row_num > @lv_maxitemrow
ORDER BY rowmin
APPENDING CORRESPONDING FIELDS OF TABLE @lt_listitem.
    ENDIF.

    DATA(lo_border) = xco_cp_xlsx=>style->border( ).
    lo_border->set_outline(
      io_style = xco_cp_xlsx=>border_style->thin
      io_color = xco_cp_xlsx=>color->standard->black
    ).
    DATA:lv_start TYPE zde_char1.

    DATA: lv_field   TYPE char72,
          lv_row     TYPE i,
          lv_col     TYPE i,
          lv_row_mer TYPE i,
          lv_col_mer TYPE i.

    DATA : lv_rowbr TYPE i,
           lv_colbr TYPE i.
    FIELD-SYMBOLS <ft_tbitem> TYPE ANY TABLE.

    LOOP AT lt_listitem INTO DATA(ls_listitem).

      "header item template==================================
      LOOP AT lt_template INTO DATA(ls_template) WHERE layout = 'ITEM' AND row_num < ls_listitem-rowmin AND  row_num > lv_itemtran  AND itemname IS INITIAL."iv_headerline   .
        lv_col = ls_template-col_num.
        lv_field = ls_template-value.
        lv_row_mer = ls_template-row_num + lv_lineitemdata - lv_counttp.
        IF ls_template-col_num = 0.
          lv_col_mer = 1.
        ELSE.
          lv_col_mer = ls_template-col_num.
        ENDIF.
        IF  lv_start IS INITIAL.
          lo_worksheet->cursor(
               EXPORTING
                 io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
                 io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
               RECEIVING
                 ro_cursor = DATA(lo_cursor)
             ).
          lv_start = 'X'.
        ELSE.
          lo_worksheet->cursor(
               EXPORTING
                 io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
                 io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
               RECEIVING
                 ro_cursor = lo_cursor
             ).
        ENDIF.

        ASSIGN COMPONENT lv_field OF STRUCTURE ls_data TO FIELD-SYMBOL(<lfv_value>).
        IF <lfv_value> IS ASSIGNED AND lv_field IS NOT INITIAL.

          lo_style->get_style( EXPORTING iv_fieldname = lv_field
           iv_row = ls_template-row_num
           iv_col = ls_template-col_num
           iv_border = 'X'
           iv_report = iv_report
           iv_template = iv_template
         IMPORTING it_styles = lt_styles ).

          lv_row = ls_template-row_num.
          lo_cursor->get_cell( )->value->write_from( <lfv_value> ).
          lo_cursor->get_cell( )->apply_styles( it_styles = lt_styles ).
          UNASSIGN : <lfv_value>.
        ENDIF.
        IF ls_template-merge_ngang > 0 OR ls_template-merge_doc > 0 .

          " Merge cell
          DATA(lo_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
            )->from_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
            )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
            )->to_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer +  ls_template-merge_ngang )
            )->to_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer +  ls_template-merge_doc )
            )->get_pattern( ).

          lo_worksheet->merge_cells( lo_pattern ).

          IF ls_template-merge_ngang IS NOT INITIAL.
            lv_colbr = lv_col_mer.
            lv_rowbr = lv_row_mer.
            DO ls_template-merge_ngang TIMES.
              lv_colbr = lv_colbr + 1.
              lo_worksheet->cursor(
                         EXPORTING
                           io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                           io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                         RECEIVING
                           ro_cursor = lo_cursor
                       ).
              lo_cursor->get_cell( )->apply_styles( it_styles = VALUE #( ( lo_border ) ) ).

            ENDDO.
          ENDIF.
          IF ls_template-merge_doc IS NOT INITIAL.
            lv_colbr = lv_col_mer  .
            lv_rowbr = lv_row_mer.
            DO ls_template-merge_doc TIMES.
              lv_rowbr =  lv_rowbr + 1.
              lo_worksheet->cursor(
                         EXPORTING
                           io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                           io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                         RECEIVING
                           ro_cursor = lo_cursor
                       ).
              lo_cursor->get_cell( )->apply_styles( it_styles = VALUE #( ( lo_border ) ) ).

            ENDDO.
          ENDIF.

        ENDIF.
        lv_itemtran = ls_template-row_num.
        CLEAR: lt_styles, lv_col_mer, lv_row_mer, lv_field, lv_colbr, lv_rowbr.
      ENDLOOP.
      "header item template==================================


      READ TABLE lt_itemlevel INTO DATA(ls_itemlevel) WITH KEY itemname = ls_listitem-itemname BINARY SEARCH.
      IF sy-subrc = 0.
        lv_fieldvevel = ls_itemlevel-levelname.
        TRANSLATE lv_fieldvevel  TO UPPER CASE.
      ENDIF.
      ASSIGN COMPONENT ls_listitem-itemname OF STRUCTURE ls_data TO <ft_tbitem>.
      IF <ft_tbitem> IS ASSIGNED .
        LOOP AT <ft_tbitem> ASSIGNING FIELD-SYMBOL(<lfs_item>).


          IF lv_fieldvevel IS NOT INITIAL.
            ASSIGN COMPONENT lv_fieldvevel OF STRUCTURE <lfs_item> TO FIELD-SYMBOL(<lfs_lv>).
            IF <lfs_lv> IS ASSIGNED AND lv_fieldvevel IS NOT INITIAL.

              READ TABLE lt_template INTO DATA(ls_template_lv) WITH KEY itemname = ls_listitem-itemname levelname = lv_fieldvevel zlevelvalue  = <lfs_lv>.
              IF sy-subrc = 0.
                lv_rowitem = ls_template_lv-row_num.
              ELSE.
                lv_rowitem = ls_listitem-rowmin.
              ENDIF.
            ENDIF.
          ELSE.
            lv_rowitem = ls_listitem-rowmin.

          ENDIF.

          LOOP AT lt_template INTO ls_template WHERE row_num = lv_rowitem .
            IF lv_row_mer IS INITIAL.

              lv_row_mer = ls_listitem-rowmin + lv_lineitemdata - lv_counttp.
            ENDIF.
            lv_col_mer = ls_template-col_num.
*lv_row_mer = lv_row_mer + lv_lineitemdata .
            lo_worksheet->cursor(
                  EXPORTING
                    io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
                    io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
                  RECEIVING
                    ro_cursor = lo_cursor
                ).
            lv_field = ls_template-value.
            ASSIGN COMPONENT lv_field OF STRUCTURE <lfs_item> TO FIELD-SYMBOL(<lfs_itemvl>).
            IF <lfs_itemvl> IS ASSIGNED AND lv_field IS NOT INITIAL.
              lo_cursor->get_cell( )->value->write_from( <lfs_itemvl> ).
              lo_style->get_style( EXPORTING iv_fieldname = lv_field
                                           iv_row = ls_template-row_num
                                           iv_col = ls_template-col_num
                                           iv_border = 'X'
                                          iv_report = iv_report
                                           iv_template = iv_template
                                         IMPORTING it_styles = lt_styles ).

              lo_cursor->get_cell( )->apply_styles( it_styles =  lt_styles  ).

              IF  ls_template-merge_ngang > 0 OR ls_template-merge_doc > 0 .
                " Merge cell
                lo_pattern = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                  )->from_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer  )
                  )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
                  )->to_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer +  ls_template-merge_ngang )
                  )->to_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer +  ls_template-merge_doc  )
                  )->get_pattern( ).
                lo_worksheet->merge_cells( lo_pattern ).

                IF ls_template-merge_ngang IS NOT INITIAL.
                  lv_colbr = lv_col_mer  .
                  lv_rowbr = lv_row_mer.
                  DO ls_template-merge_ngang TIMES.
                    lv_colbr = lv_colbr + 1.
                    lv_rowbr = lv_row_mer.
                    lo_worksheet->cursor(
                               EXPORTING
                                 io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                                 io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                               RECEIVING
                                 ro_cursor = lo_cursor
                             ).
                    lo_cursor->get_cell( )->apply_styles( it_styles = VALUE #( ( lo_border ) ) ).
                  ENDDO.
                ENDIF.
                IF ls_template-merge_doc IS NOT INITIAL.
                  lv_colbr = lv_col_mer  .
                  lv_rowbr = lv_row_mer.
                  DO ls_template-merge_doc TIMES.
                    lv_colbr = lv_col_mer  .
                    lv_rowbr = lv_rowbr + 1.
                    lo_worksheet->cursor(
                               EXPORTING
                                 io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                                 io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                               RECEIVING
                                 ro_cursor = lo_cursor
                             ).
                    lo_cursor->get_cell( )->apply_styles( it_styles = VALUE #( ( lo_border ) ) ).
                  ENDDO.
                ENDIF.


              ENDIF.

              CLEAR: lt_styles.
              UNASSIGN : <lfs_itemvl>.
            ENDIF.
          ENDLOOP.
          lv_lineitemdata += 1.
          lv_row_mer += 1.
        ENDLOOP.

        lv_counttp = ls_listitem-count.
      ENDIF.
      UNASSIGN : <ft_tbitem>.
      lv_count_lut += ls_listitem-count.

    ENDLOOP.

  ENDMETHOD.


  METHOD export_excel.
    DATA: lv_sheet     TYPE i,
          lv_sheetname TYPE string.

    DATA: lv_itemmax      TYPE i,
          lv_itemmin      TYPE i,
          lv_itemtran     TYPE i,
          lv_lineitemdata TYPE i,
          lv_counttp      TYPE i,
          lv_count_lut    TYPE i,
          lv_itemline     TYPE i.
    FIELD-SYMBOLS: <lt_table> TYPE STANDARD TABLE,
                   <ls_data>  TYPE any.

    ASSIGN it_data TO <lt_table>.
    IF iv_generate IS INITIAL.
      DATA(lo_excel) = xco_cp_xlsx=>document->empty( )->write_access( ).
    ELSE.
      SELECT SINGLE attachment FROM ztb_upload_tmpl WHERE report_name = 'GEN' AND template = @iv_template INTO @DATA(lv_attachment) .
      IF sy-subrc = 0.
        lo_excel = xco_cp_xlsx=>document->for_file_content( lv_attachment )->write_access( ).
      ENDIF.
    ENDIF.

    SELECT
        row_num ,
        col_num ,
          value ,
          style ,
          merge_ngang ,
          merge_doc,
          width   ,
          layout,
          itemname,
          levelname,
         zlevelvalue
        FROM ztb_tmpl_export
        WHERE  report_name = @iv_report
        AND  template = @iv_template
        ORDER BY row_num ,
        col_num
        INTO TABLE @DATA(lt_template).
    SELECT  col_num , MAX( width ) AS width
    FROM @lt_template AS template
    WHERE col_num <> 0
    GROUP BY col_num
    ORDER BY col_num
    INTO TABLE @DATA(lt_width).

    SELECT DISTINCT
  itemname,
  MIN( row_num ) AS rowmin,
  COUNT( DISTINCT row_num ) AS count
   FROM @lt_template AS data
   WHERE itemname IS NOT INITIAL
   GROUP BY itemname
    ORDER BY rowmin
   INTO TABLE @DATA(lt_listitem).

    SELECT DISTINCT
  itemname,
  levelname,
  zlevelvalue,
  MIN( row_num ) AS rowmin
   FROM @lt_template AS data
   WHERE  levelname IS NOT INITIAL
   GROUP BY itemname,levelname,zlevelvalue
   ORDER BY rowmin
   INTO TABLE @DATA(lt_itemlevel).

    SELECT MIN( row_num ) AS rowmin, MAX( row_num ) AS rowmax
    FROM @lt_template AS data
     WHERE itemname IS NOT INITIAL
    INTO ( @lv_itemmin, @lv_itemmax ).
    lv_itemline = ( lv_itemmax - lv_itemmin ).

    SELECT MAX( row_num ) AS rowmax
    FROM @lt_template AS data
     WHERE itemname IS NOT INITIAL
    INTO @DATA(lv_maxitemrow) .
    SELECT MAX( row_num ) AS rowmax
        FROM @lt_template AS data
         WHERE layout = 'ITEM'
        INTO @DATA(lv_maxitemlayout) .
    IF lv_maxitemlayout > lv_maxitemrow.
      SELECT DISTINCT 'LAST' AS itemname,
MAX( row_num ) + 1 AS rowmin
FROM @lt_template AS data
WHERE layout = 'ITEM' AND row_num > @lv_maxitemrow
ORDER BY rowmin
APPENDING CORRESPONDING FIELDS OF TABLE @lt_listitem.
    ENDIF.
*DATA: lo_workbook  TYPE REF TO cl_xco_xlsx_wa_workbook, "tuỳ lib bạn dùng
*DATA     lo_worksheet TYPE REF TO if_xco_xlsx_wa_worksheet.
*      lv_index     TYPE i.

    DATA(lo_workbook) = lo_excel->get_workbook(  ).



    LOOP AT  <lt_table> ASSIGNING <ls_data> .

      " Define sheet
      lv_sheet += 1.
      lv_sheetname = |Sheet{ lv_sheet }|.
*
if lv_sheet = 1.
      DATA(lo_worksheet) = lo_excel->get_workbook(  )->worksheet->at_position( lv_sheet ).

      ELSE.
      lo_worksheet = lo_excel->get_workbook(  )->add_new_sheet(  ).
      ENDIF.
      lo_worksheet->set_name( lv_sheetname ).
      lo_worksheet->set_tab_color( xco_cp_xlsx=>color->standard->orange ).

      DATA: lv_colwidth TYPE i,
            lv_width    TYPE f.
      LOOP AT lt_width INTO DATA(ls_width).
        lv_colwidth = ls_width-col_num.
        lv_width = ls_width-width.
        lo_worksheet->column(
          xco_cp_xlsx=>coordinate->for_numeric_value( lv_colwidth )
        )->set_width( lv_width ).

      ENDLOOP.


      lo_style = NEW #( ).

      DATA: lv_field   TYPE char72,
            lv_row     TYPE i,
            lv_col     TYPE i,
            lv_row_mer TYPE i,
            lv_col_mer TYPE i.

      DATA : lv_rowbr TYPE i,
             lv_colbr TYPE i.
      FIELD-SYMBOLS <ft_tbitem> TYPE ANY TABLE.
      DATA: lv_start TYPE zde_char1.
      DATA(lo_border) = xco_cp_xlsx=>style->border( ).
      lo_border->set_outline(
        io_style = xco_cp_xlsx=>border_style->thin
        io_color = xco_cp_xlsx=>color->standard->black
      ).
      LOOP AT lt_template INTO DATA(ls_template) WHERE layout = 'HEADER' ."iv_headerline   .
        lv_col = ls_template-col_num.
        lv_field = ls_template-value.
        lv_row_mer = ls_template-row_num.
        IF ls_template-col_num = 0.
          lv_col_mer = 1.
        ELSE.
          lv_col_mer = ls_template-col_num.
        ENDIF.
        "header template=======================================================
        IF  lv_start IS INITIAL.
          lo_worksheet->cursor(
               EXPORTING
                 io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
                 io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
               RECEIVING
                 ro_cursor = DATA(lo_cursor)
             ).
          lv_start = 'X'.
        ELSE.
          lo_worksheet->cursor(
               EXPORTING
                 io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
                 io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
               RECEIVING
                 ro_cursor = lo_cursor
             ).
        ENDIF.



        ASSIGN COMPONENT lv_field OF STRUCTURE <ls_data> TO FIELD-SYMBOL(<lfv_value>).
        IF <lfv_value> IS ASSIGNED AND lv_field IS NOT INITIAL.
*                if lv_row is INITIAL.
*        ELSEif lv_row <> ls_template-row_num.
*        lo_cursor->move_down( ).
*        ENDIF.

          lo_style->get_style( EXPORTING iv_fieldname = lv_field
                                         iv_row = ls_template-row_num
                                         iv_col = ls_template-col_num
                                         iv_border = ''
                                         iv_report = iv_report
                                         iv_template = iv_template
                                       IMPORTING it_styles = lt_styles ).
          lv_row = ls_template-row_num.
          lo_cursor->get_cell( )->value->write_from( <lfv_value> ).
          lo_cursor->get_cell( )->apply_styles( it_styles = lt_styles ).
          UNASSIGN : <lfv_value>.
        ENDIF.
        IF ls_template-merge_ngang > 0 OR ls_template-merge_doc > 0 .


          " Merge cell
          DATA(lo_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
            )->from_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
            )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
            )->to_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer +  ls_template-merge_ngang )
            )->to_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer +  ls_template-merge_doc )
            )->get_pattern( ).

          lo_worksheet->merge_cells( lo_pattern ).

          IF ls_template-merge_ngang IS NOT INITIAL.
            lv_colbr = lv_col_mer.
            lv_rowbr = lv_row_mer.
            DO ls_template-merge_ngang TIMES.
              lv_colbr = lv_colbr + 1.
              lo_worksheet->cursor(
                         EXPORTING
                           io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                           io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                         RECEIVING
                           ro_cursor = lo_cursor
                       ).


            ENDDO.
          ENDIF.
          IF ls_template-merge_doc IS NOT INITIAL.
            lv_colbr = lv_col_mer  .
            lv_rowbr = lv_row_mer.
            DO ls_template-merge_doc TIMES.
              lv_rowbr =  lv_rowbr + 1.
              lo_worksheet->cursor(
                         EXPORTING
                           io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                           io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                         RECEIVING
                           ro_cursor = lo_cursor
                       ).


            ENDDO.
          ENDIF.
        ENDIF.

        CLEAR: lt_styles, lv_col_mer, lv_row_mer, lv_field, lv_colbr, lv_rowbr.
      ENDLOOP.
      "item template=======================================================
*    ELSEIF ls_template-row_num = iv_headerline + 1.
      CLEAR: lv_col_mer,lv_row_mer.
      DATA: lv_rowitem    TYPE i,
            lv_fieldvevel TYPE string.

      LOOP AT lt_listitem INTO DATA(ls_listitem).

        "header item template==================================
        LOOP AT lt_template INTO ls_template WHERE layout = 'ITEM' AND row_num < ls_listitem-rowmin AND  row_num > lv_itemtran  AND itemname IS INITIAL."iv_headerline   .
          lv_col = ls_template-col_num.
          lv_field = ls_template-value.
          lv_row_mer = ls_template-row_num + lv_lineitemdata - lv_counttp.
          IF ls_template-col_num = 0.
            lv_col_mer = 1.
          ELSE.
            lv_col_mer = ls_template-col_num.
          ENDIF.
          "header template=======================================================

          lo_worksheet->cursor(
               EXPORTING
                 io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
                 io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
               RECEIVING
                 ro_cursor = lo_cursor
             ).

          ASSIGN COMPONENT lv_field OF STRUCTURE <ls_data> TO <lfv_value>.
          IF <lfv_value> IS ASSIGNED AND lv_field IS NOT INITIAL.

            lo_style->get_style( EXPORTING iv_fieldname = lv_field
             iv_row = ls_template-row_num
             iv_col = ls_template-col_num
             iv_border = 'X'
             iv_report = iv_report
             iv_template = iv_template
           IMPORTING it_styles = lt_styles ).

            lv_row = ls_template-row_num.
            lo_cursor->get_cell( )->value->write_from( <lfv_value> ).
            lo_cursor->get_cell( )->apply_styles( it_styles = lt_styles ).
            UNASSIGN : <lfv_value>.
          ENDIF.
          IF ls_template-merge_ngang > 0 OR ls_template-merge_doc > 0 .

            " Merge cell
            lo_pattern = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
              )->from_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
              )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
              )->to_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer +  ls_template-merge_ngang )
              )->to_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer +  ls_template-merge_doc )
              )->get_pattern( ).

            lo_worksheet->merge_cells( lo_pattern ).

            IF ls_template-merge_ngang IS NOT INITIAL.
              lv_colbr = lv_col_mer.
              lv_rowbr = lv_row_mer.
              DO ls_template-merge_ngang TIMES.
                lv_colbr = lv_colbr + 1.
                lo_worksheet->cursor(
                           EXPORTING
                             io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                             io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                           RECEIVING
                             ro_cursor = lo_cursor
                         ).
                lo_cursor->get_cell( )->apply_styles( it_styles = VALUE #( ( lo_border ) ) ).

              ENDDO.
            ENDIF.
            IF ls_template-merge_doc IS NOT INITIAL.
              lv_colbr = lv_col_mer  .
              lv_rowbr = lv_row_mer.
              DO ls_template-merge_doc TIMES.
                lv_rowbr =  lv_rowbr + 1.
                lo_worksheet->cursor(
                           EXPORTING
                             io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                             io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                           RECEIVING
                             ro_cursor = lo_cursor
                         ).
                lo_cursor->get_cell( )->apply_styles( it_styles = VALUE #( ( lo_border ) ) ).

              ENDDO.
            ENDIF.

          ENDIF.
          lv_itemtran = ls_template-row_num.
          CLEAR: lt_styles, lv_col_mer, lv_row_mer, lv_field, lv_colbr, lv_rowbr.
        ENDLOOP.
        "header item template==================================


        READ TABLE lt_itemlevel INTO DATA(ls_itemlevel) WITH KEY itemname = ls_listitem-itemname BINARY SEARCH.
        IF sy-subrc = 0.
          lv_fieldvevel = ls_itemlevel-levelname.
          TRANSLATE lv_fieldvevel  TO UPPER CASE.
        ENDIF.
        ASSIGN COMPONENT ls_listitem-itemname OF STRUCTURE <ls_data> TO <ft_tbitem>.
        IF <ft_tbitem> IS ASSIGNED .
          LOOP AT <ft_tbitem> ASSIGNING FIELD-SYMBOL(<lfs_item>).

            IF lv_fieldvevel IS NOT INITIAL.
              ASSIGN COMPONENT lv_fieldvevel OF STRUCTURE <lfs_item> TO FIELD-SYMBOL(<lfs_lv>).
              IF <lfs_lv> IS ASSIGNED AND lv_fieldvevel IS NOT INITIAL.

                READ TABLE lt_template INTO DATA(ls_template_lv) WITH KEY itemname = ls_listitem-itemname levelname = lv_fieldvevel zlevelvalue  = <lfs_lv>.
                IF sy-subrc = 0.
                  lv_rowitem = ls_template_lv-row_num.
                ELSE.
                  lv_rowitem = ls_listitem-rowmin.
                ENDIF.
              ENDIF.
            ELSE.
              lv_rowitem = ls_listitem-rowmin.

            ENDIF.
            LOOP AT lt_template INTO ls_template WHERE row_num = lv_rowitem .
              IF lv_row_mer IS INITIAL.

*                lv_row_mer = ls_template-row_num + lv_lineitemdata - lv_counttp.
                 lv_row_mer = ls_listitem-rowmin + lv_lineitemdata - lv_counttp.
              ENDIF.
              lv_col_mer = ls_template-col_num.
*lv_row_mer = lv_row_mer + lv_lineitemdata .
              lo_worksheet->cursor(
                    EXPORTING
                      io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
                      io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
                    RECEIVING
                      ro_cursor = lo_cursor
                  ).
              lv_field = ls_template-value.
              ASSIGN COMPONENT lv_field OF STRUCTURE <lfs_item> TO FIELD-SYMBOL(<lfs_itemvl>).
              IF <lfs_itemvl> IS ASSIGNED AND lv_field IS NOT INITIAL.
                lo_cursor->get_cell( )->value->write_from( <lfs_itemvl> ).
                lo_style->get_style( EXPORTING iv_fieldname = lv_field
                                             iv_row = ls_template-row_num
                                             iv_col = ls_template-col_num
                                             iv_border = 'X'
                                            iv_report = iv_report
                                             iv_template = iv_template
                                           IMPORTING it_styles = lt_styles ).

                lo_cursor->get_cell( )->apply_styles( it_styles =  lt_styles  ).

                IF  ls_template-merge_ngang > 0 OR ls_template-merge_doc > 0 .
                  " Merge cell
                  lo_pattern = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                    )->from_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer  )
                    )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
                    )->to_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer +  ls_template-merge_ngang )
                    )->to_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer +  ls_template-merge_doc  )
                    )->get_pattern( ).
                  lo_worksheet->merge_cells( lo_pattern ).

                  IF ls_template-merge_ngang IS NOT INITIAL.
                    lv_colbr = lv_col_mer  .
                    lv_rowbr = lv_row_mer.
                    DO ls_template-merge_ngang TIMES.
                      lv_colbr = lv_colbr + 1.
                      lv_rowbr = lv_row_mer.
                      lo_worksheet->cursor(
                                 EXPORTING
                                   io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                                   io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                                 RECEIVING
                                   ro_cursor = lo_cursor
                               ).
                      lo_cursor->get_cell( )->apply_styles( it_styles = VALUE #( ( lo_border ) ) ).
                    ENDDO.
                  ENDIF.
                  IF ls_template-merge_doc IS NOT INITIAL.
                    lv_colbr = lv_col_mer  .
                    lv_rowbr = lv_row_mer.
                    DO ls_template-merge_doc TIMES.
                      lv_colbr = lv_col_mer  .
                      lv_rowbr = lv_rowbr + 1.
                      lo_worksheet->cursor(
                                 EXPORTING
                                   io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                                   io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                                 RECEIVING
                                   ro_cursor = lo_cursor
                               ).
                      lo_cursor->get_cell( )->apply_styles( it_styles = VALUE #( ( lo_border ) ) ).
                    ENDDO.
                  ENDIF.


                ENDIF.

                CLEAR: lt_styles.
                UNASSIGN : <lfs_itemvl>.
              ENDIF.
            ENDLOOP.
            lv_lineitemdata += 1.
            lv_row_mer += 1.
          ENDLOOP.

          lv_counttp = ls_listitem-count.
        ENDIF.
        UNASSIGN : <ft_tbitem>.
        lv_count_lut += ls_listitem-count.

      ENDLOOP.
      "footer template=======================================================

      LOOP AT lt_template INTO ls_template WHERE layout = 'FOOTER'.

        IF ls_template-col_num = 0.
          lv_col_mer = 1.
        ELSE.
          lv_col_mer = ls_template-col_num.
        ENDIF.
        lv_row_mer = ls_template-row_num + lv_lineitemdata - lv_count_lut." - lv_itemline.
        lo_worksheet->cursor(
              EXPORTING
                io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
                io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
              RECEIVING
                ro_cursor = lo_cursor
            ).
        lv_field = ls_template-value.
        ASSIGN COMPONENT lv_field OF STRUCTURE <ls_data> TO <lfv_value>.
        IF <lfv_value> IS ASSIGNED AND lv_field IS NOT INITIAL.

          lo_style->get_style( EXPORTING iv_fieldname = lv_field
                                          iv_row = ls_template-row_num
                                          iv_col = ls_template-col_num
                                          iv_border = ''
                                          iv_report = iv_report
                                          iv_template = iv_template
                                        IMPORTING it_styles = lt_styles ).

          lo_cursor->get_cell( )->value->write_from( <lfv_value> ).
          lo_cursor->get_cell( )->apply_styles( it_styles = lt_styles ).
          IF  ls_template-merge_ngang > 0 OR ls_template-merge_doc > 0 .


            IF ls_template-merge_ngang IS NOT INITIAL.
              DO ls_template-merge_ngang TIMES.
                lv_colbr = lv_col_mer  + 1.
                lv_rowbr = lv_row_mer.
                lo_worksheet->cursor(
                           EXPORTING
                             io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                             io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                           RECEIVING
                             ro_cursor = lo_cursor
                         ).
                lo_cursor->get_cell( )->apply_styles( it_styles = lt_styles ).

              ENDDO.
            ENDIF.
            IF ls_template-merge_doc IS NOT INITIAL.
              DO ls_template-merge_doc TIMES.
                lv_colbr = lv_col_mer  .
                lv_rowbr = lv_row_mer + 1.
                lo_worksheet->cursor(
                           EXPORTING
                             io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                             io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                           RECEIVING
                             ro_cursor = lo_cursor
                         ).
                lo_cursor->get_cell( )->apply_styles( it_styles = lt_styles ).

              ENDDO.
            ENDIF.

            " Merge cell
            lo_pattern = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
              )->from_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer  )
              )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
              )->to_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer +  ls_template-merge_ngang )
              )->to_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer +  ls_template-merge_doc  )
              )->get_pattern( ).
            lo_worksheet->merge_cells( lo_pattern ).

          ENDIF.

        ENDIF.
        UNASSIGN : <lfv_value>.
        CLEAR: lv_field.

      ENDLOOP.
      CLEAR: lv_itemline, lv_row_mer, lv_itemtran, lv_colbr, lv_counttp, lv_count_lut, lv_lineitemdata.
    ENDLOOP.
*    lo_worksheet->column->auto_fit( ).
    " Return file content
    DATA(lv_content) = lo_excel->get_file_content( ).
    lv_context = lv_content.


  ENDMETHOD.


  METHOD export_excel_V1.

  DATA: lv_sheet     TYPE i,
        lv_sheetname TYPE string.

  DATA: lv_itemmax      TYPE i,
        lv_itemmin      TYPE i,
        lv_itemtran     TYPE i,
        lv_lineitemdata TYPE i,
        lv_counttp      TYPE i,
        lv_count_lut    TYPE i,
        lv_itemline     TYPE i.

  FIELD-SYMBOLS: <lt_table> TYPE STANDARD TABLE,
                 <ls_data>  TYPE any.

  " ===== [OPTIMIZATION] Cấu trúc phụ trợ mới =====================
  " Phương án B: gom nhóm lt_template theo row_num vào HASHED TABLE
  " -> tra cứu O(1) thay vì LOOP AT ... WHERE row_num = X (full scan)
  TYPES: BEGIN OF ty_row_group,
           row_num TYPE ztb_tmpl_export-row_num,
           items   TYPE tt_template_v1,
         END OF ty_row_group.
  DATA: lt_row_group TYPE HASHED TABLE OF ty_row_group WITH UNIQUE KEY row_num.
  DATA: lv_tmpl_idx TYPE sy-tabix.
  FIELD-SYMBOLS: <ls_row_group> TYPE ty_row_group.
  " =================================================================

  ASSIGN it_data TO <lt_table>.
  IF iv_generate IS INITIAL.
    DATA(lo_excel) = xco_cp_xlsx=>document->empty( )->write_access( ).
  ELSE.
    SELECT SINGLE attachment FROM ztb_upload_tmpl WHERE report_name = 'GEN' AND template = @iv_template INTO @DATA(lv_attachment).
    IF sy-subrc = 0.
      lo_excel = xco_cp_xlsx=>document->for_file_content( lv_attachment )->write_access( ).
    ENDIF.
  ENDIF.

  SELECT *

      FROM ztb_tmpl_export
      WHERE report_name = @iv_report
      AND   template     = @iv_template
      ORDER BY row_num, col_num
      INTO TABLE @DATA(lt_template).

  " ===== [OPTIMIZATION] Sắp xếp 1 lần để phục vụ BINARY SEARCH =====
  " lt_template bất biến trong toàn method -> chỉ cần SORT 1 lần.
  SORT lt_template BY row_num col_num.
  " ===================================================================

  SELECT col_num, MAX( width ) AS width
  FROM @lt_template AS template
  WHERE col_num <> 0
  GROUP BY col_num
  ORDER BY col_num
  INTO TABLE @DATA(lt_width).

  SELECT DISTINCT
      itemname,
      MIN( row_num ) AS rowmin,
      COUNT( DISTINCT row_num ) AS count
     FROM @lt_template AS data
     WHERE itemname IS NOT INITIAL
     GROUP BY itemname
     ORDER BY rowmin
     INTO TABLE @DATA(lt_listitem).

  SELECT DISTINCT
      itemname,
      levelname,
      zlevelvalue,
      MIN( row_num ) AS rowmin
     FROM @lt_template AS data
     WHERE levelname IS NOT INITIAL
     GROUP BY itemname, levelname, zlevelvalue
     ORDER BY rowmin
     INTO TABLE @DATA(lt_itemlevel).

  " ===== [FIX] Bảng phải được SORT đúng theo khóa dùng ở BINARY SEARCH =====
  " lt_itemlevel được SELECT với ORDER BY rowmin, nhưng READ TABLE bên dưới
  " tra theo itemname -> phải SORT lại theo itemname trước khi BINARY SEARCH,
  " nếu không kết quả tìm kiếm không đáng tin cậy.
  SORT lt_itemlevel BY itemname.
  " ============================================================================

  SELECT MIN( row_num ) AS rowmin, MAX( row_num ) AS rowmax
  FROM @lt_template AS data
   WHERE itemname IS NOT INITIAL
  INTO ( @lv_itemmin, @lv_itemmax ).
  lv_itemline = ( lv_itemmax - lv_itemmin ).

  SELECT MAX( row_num ) AS rowmax
  FROM @lt_template AS data
   WHERE itemname IS NOT INITIAL
  INTO @DATA(lv_maxitemrow).

  SELECT MAX( row_num ) AS rowmax
      FROM @lt_template AS data
       WHERE layout = 'ITEM'
      INTO @DATA(lv_maxitemlayout).

  IF lv_maxitemlayout > lv_maxitemrow.
    SELECT DISTINCT 'LAST' AS itemname,
           MAX( row_num ) + 1 AS rowmin
    FROM @lt_template AS data
    WHERE layout = 'ITEM' AND row_num > @lv_maxitemrow
    ORDER BY rowmin
    APPENDING CORRESPONDING FIELDS OF TABLE @lt_listitem.
  ENDIF.

  " ===== [OPTIMIZATION] Build map row_num -> danh sách dòng, 1 LẦN DUY NHẤT =====
  " lt_template không đổi qua các sheet/item, nên build 1 lần trước khi vào
  " LOOP AT <lt_table>, dùng lại cho toàn bộ vòng lặp bên dưới.
  LOOP AT lt_template INTO DATA(ls_tmpl_group).
    READ TABLE lt_row_group ASSIGNING <ls_row_group>
         WITH TABLE KEY row_num = ls_tmpl_group-row_num.
    IF sy-subrc <> 0.
      INSERT VALUE ty_row_group( row_num = ls_tmpl_group-row_num )
             INTO TABLE lt_row_group ASSIGNING <ls_row_group>.
    ENDIF.
    APPEND ls_tmpl_group TO <ls_row_group>-items.
  ENDLOOP.
  " ==================================================================================

  DATA(lo_workbook) = lo_excel->get_workbook( ).

  LOOP AT <lt_table> ASSIGNING <ls_data>.

    " Define sheet
    lv_sheet += 1.
    lv_sheetname = |Sheet{ lv_sheet }|.

    IF lv_sheet = 1.
      DATA(lo_worksheet) = lo_excel->get_workbook( )->worksheet->at_position( lv_sheet ).
    ELSE.
      lo_worksheet = lo_excel->get_workbook( )->add_new_sheet( ).
    ENDIF.
    lo_worksheet->set_name( lv_sheetname ).
    lo_worksheet->set_tab_color( xco_cp_xlsx=>color->standard->orange ).

    DATA: lv_colwidth TYPE i,
          lv_width    TYPE f.
    LOOP AT lt_width INTO DATA(ls_width).
      lv_colwidth = ls_width-col_num.
      lv_width = ls_width-width.
      lo_worksheet->column(
        xco_cp_xlsx=>coordinate->for_numeric_value( lv_colwidth )
      )->set_width( lv_width ).
    ENDLOOP.

    lo_style = NEW #( ).

    DATA: lv_field   TYPE char72,
          lv_row     TYPE i,
          lv_col     TYPE i,
          lv_row_mer TYPE i,
          lv_col_mer TYPE i.

    DATA: lv_rowbr TYPE i,
          lv_colbr TYPE i.
    FIELD-SYMBOLS <ft_tbitem> TYPE ANY TABLE.
    DATA: lv_start TYPE zde_char1.
    DATA(lo_border) = xco_cp_xlsx=>style->border( ).
    lo_border->set_outline(
      io_style = xco_cp_xlsx=>border_style->thin
      io_color = xco_cp_xlsx=>color->standard->black
    ).

    "===== HEADER =====================================================
    LOOP AT lt_template INTO DATA(ls_template) WHERE layout = 'HEADER'.
      lv_col = ls_template-col_num.
      lv_field = ls_template-value.
      lv_row_mer = ls_template-row_num.
      IF ls_template-col_num = 0.
        lv_col_mer = 1.
      ELSE.
        lv_col_mer = ls_template-col_num.
      ENDIF.

      IF lv_start IS INITIAL.
        lo_worksheet->cursor(
             EXPORTING
               io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
               io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
             RECEIVING
               ro_cursor = DATA(lo_cursor)
           ).
        lv_start = 'X'.
      ELSE.
        lo_worksheet->cursor(
             EXPORTING
               io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
               io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
             RECEIVING
               ro_cursor = lo_cursor
           ).
      ENDIF.

      ASSIGN COMPONENT lv_field OF STRUCTURE <ls_data> TO FIELD-SYMBOL(<lfv_value>).
      IF <lfv_value> IS ASSIGNED AND lv_field IS NOT INITIAL.
        lo_style->get_style( EXPORTING iv_fieldname = lv_field
                                       iv_row = ls_template-row_num
                                       iv_col = ls_template-col_num
                                       iv_border = ''
                                       iv_report = iv_report
                                       iv_template = iv_template
                                     IMPORTING it_styles = lt_styles ).
        lv_row = ls_template-row_num.
        lo_cursor->get_cell( )->value->write_from( <lfv_value> ).
        lo_cursor->get_cell( )->apply_styles( it_styles = lt_styles ).
        UNASSIGN: <lfv_value>.
      ENDIF.
      IF ls_template-merge_ngang > 0 OR ls_template-merge_doc > 0.
        DATA(lo_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
          )->from_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
          )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
          )->to_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer + ls_template-merge_ngang )
          )->to_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer + ls_template-merge_doc )
          )->get_pattern( ).

        lo_worksheet->merge_cells( lo_pattern ).

        IF ls_template-merge_ngang IS NOT INITIAL.
          lv_colbr = lv_col_mer.
          lv_rowbr = lv_row_mer.
          DO ls_template-merge_ngang TIMES.
            lv_colbr = lv_colbr + 1.
            lo_worksheet->cursor(
                       EXPORTING
                         io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                         io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                       RECEIVING
                         ro_cursor = lo_cursor
                     ).
          ENDDO.
        ENDIF.
        IF ls_template-merge_doc IS NOT INITIAL.
          lv_colbr = lv_col_mer.
          lv_rowbr = lv_row_mer.
          DO ls_template-merge_doc TIMES.
            lv_rowbr = lv_rowbr + 1.
            lo_worksheet->cursor(
                       EXPORTING
                         io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                         io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                       RECEIVING
                         ro_cursor = lo_cursor
                     ).
          ENDDO.
        ENDIF.
      ENDIF.

      CLEAR: lt_styles, lv_col_mer, lv_row_mer, lv_field, lv_colbr, lv_rowbr.
    ENDLOOP.
    "===== ITEM ========================================================
    CLEAR: lv_col_mer, lv_row_mer.
    DATA: lv_rowitem    TYPE i,
          lv_fieldvevel TYPE string.

    " Reset con trỏ resume cho vòng "header item" của sheet hiện tại
    lv_tmpl_idx = 1.

    LOOP AT lt_listitem INTO DATA(ls_listitem).

      "----- header item template (RANGE query) --------------------------
      " ===== [OPTIMIZATION - Phương án A] ================================
      " Điều kiện gốc: layout = 'ITEM' AND row_num < rowmin AND row_num > itemtran
      "                AND itemname IS INITIAL
      " LƯU Ý: READ TABLE ... WITH KEY chỉ hỗ trợ so sánh BẰNG (=), KHÔNG hỗ
      " trợ toán tử quan hệ (>, <, >=, <=) — kể cả khi kèm BINARY SEARCH.
      " Vì vậy để tìm "dòng đầu tiên có row_num > lv_itemtran" trên bảng đã
      " SORT, phải tự viết binary search thủ công bằng READ TABLE ... INDEX
      " (truy cập trực tiếp theo chỉ số — hợp lệ), thay vì WITH KEY.
      DATA: lv_bs_lo  TYPE i,
            lv_bs_hi  TYPE i,
            lv_bs_mid TYPE i.
      lv_bs_lo = 1.
      lv_bs_hi = lines( lt_template ).
      lv_tmpl_idx = lv_bs_hi + 1.        " mặc định: không tìm thấy -> hết bảng
      WHILE lv_bs_lo <= lv_bs_hi.
        lv_bs_mid = ( lv_bs_lo + lv_bs_hi ) DIV 2.
        READ TABLE lt_template INDEX lv_bs_mid INTO DATA(ls_tmpl_bs).
        IF ls_tmpl_bs-row_num > lv_itemtran.
          lv_tmpl_idx = lv_bs_mid.       " ứng viên tốt nhất hiện tại
          lv_bs_hi    = lv_bs_mid - 1.   " thử tìm ứng viên nhỏ hơn nữa bên trái
        ELSE.
          lv_bs_lo = lv_bs_mid + 1.      " loại nửa trái, tìm bên phải
        ENDIF.
      ENDWHILE.
      " ============================================================================

      LOOP AT lt_template INTO ls_template FROM lv_tmpl_idx.
        IF ls_template-row_num >= ls_listitem-rowmin.
          EXIT.                     " đã vượt biên trên -> dừng, không quét tiếp
        ENDIF.
        IF NOT ( ls_template-layout = 'ITEM' AND ls_template-itemname IS INITIAL ).
          CONTINUE.                 " lọc thêm điều kiện còn lại như WHERE gốc
        ENDIF.
        " ============================================================================

        lv_col = ls_template-col_num.
        lv_field = ls_template-value.
        lv_row_mer = ls_template-row_num + lv_lineitemdata - lv_counttp.
        IF ls_template-col_num = 0.
          lv_col_mer = 1.
        ELSE.
          lv_col_mer = ls_template-col_num.
        ENDIF.

        lo_worksheet->cursor(
             EXPORTING
               io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
               io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
             RECEIVING
               ro_cursor = lo_cursor
           ).

        ASSIGN COMPONENT lv_field OF STRUCTURE <ls_data> TO <lfv_value>.
        IF <lfv_value> IS ASSIGNED AND lv_field IS NOT INITIAL.
          lo_style->get_style( EXPORTING iv_fieldname = lv_field
           iv_row = ls_template-row_num
           iv_col = ls_template-col_num
           iv_border = 'X'
           iv_report = iv_report
           iv_template = iv_template
         IMPORTING it_styles = lt_styles ).

          lv_row = ls_template-row_num.
          lo_cursor->get_cell( )->value->write_from( <lfv_value> ).
          lo_cursor->get_cell( )->apply_styles( it_styles = lt_styles ).
          UNASSIGN: <lfv_value>.
        ENDIF.
        IF ls_template-merge_ngang > 0 OR ls_template-merge_doc > 0.
          lo_pattern = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
            )->from_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
            )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
            )->to_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer + ls_template-merge_ngang )
            )->to_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer + ls_template-merge_doc )
            )->get_pattern( ).

          lo_worksheet->merge_cells( lo_pattern ).

          IF ls_template-merge_ngang IS NOT INITIAL.
            lv_colbr = lv_col_mer.
            lv_rowbr = lv_row_mer.
            DO ls_template-merge_ngang TIMES.
              lv_colbr = lv_colbr + 1.
              lo_worksheet->cursor(
                         EXPORTING
                           io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                           io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                         RECEIVING
                           ro_cursor = lo_cursor
                       ).
              lo_cursor->get_cell( )->apply_styles( it_styles = VALUE #( ( lo_border ) ) ).
            ENDDO.
          ENDIF.
          IF ls_template-merge_doc IS NOT INITIAL.
            lv_colbr = lv_col_mer.
            lv_rowbr = lv_row_mer.
            DO ls_template-merge_doc TIMES.
              lv_rowbr = lv_rowbr + 1.
              lo_worksheet->cursor(
                         EXPORTING
                           io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                           io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                         RECEIVING
                           ro_cursor = lo_cursor
                       ).
              lo_cursor->get_cell( )->apply_styles( it_styles = VALUE #( ( lo_border ) ) ).
            ENDDO.
          ENDIF.
        ENDIF.
        lv_itemtran = ls_template-row_num.
        CLEAR: lt_styles, lv_col_mer, lv_row_mer, lv_field, lv_colbr, lv_rowbr.
      ENDLOOP.
      "----- hết header item template ----------------------------------

      READ TABLE lt_itemlevel INTO DATA(ls_itemlevel)
           WITH KEY itemname = ls_listitem-itemname BINARY SEARCH.
      IF sy-subrc = 0.
        lv_fieldvevel = ls_itemlevel-levelname.
        TRANSLATE lv_fieldvevel TO UPPER CASE.
      ENDIF.

      ASSIGN COMPONENT ls_listitem-itemname OF STRUCTURE <ls_data> TO <ft_tbitem>.
      IF <ft_tbitem> IS ASSIGNED.
        LOOP AT <ft_tbitem> ASSIGNING FIELD-SYMBOL(<lfs_item>).

          IF lv_fieldvevel IS NOT INITIAL.
            ASSIGN COMPONENT lv_fieldvevel OF STRUCTURE <lfs_item> TO FIELD-SYMBOL(<lfs_lv>).
            IF <lfs_lv> IS ASSIGNED AND lv_fieldvevel IS NOT INITIAL.
              READ TABLE lt_template INTO DATA(ls_template_lv)
                   WITH KEY itemname = ls_listitem-itemname
                            levelname = lv_fieldvevel
                            zlevelvalue = <lfs_lv>.
              IF sy-subrc = 0.
                lv_rowitem = ls_template_lv-row_num.
              ELSE.
                lv_rowitem = ls_listitem-rowmin.
              ENDIF.
            ENDIF.
          ELSE.
            lv_rowitem = ls_listitem-rowmin.
          ENDIF.

          "----- LOOP AT lt_template WHERE row_num = lv_rowitem (EXACT MATCH, HOT PATH) -----
          " ===== [OPTIMIZATION - Phương án B] ================================
          " Đây là vòng lặp bị gọi nhiều nhất (mỗi dòng con x mỗi item x mỗi sheet).
          " Thay vì LOOP AT lt_template WHERE row_num = lv_rowitem (full scan mỗi lần),
          " tra thẳng trong HASHED TABLE lt_row_group đã build sẵn 1 lần -> O(1).
          READ TABLE lt_row_group ASSIGNING <ls_row_group>
               WITH TABLE KEY row_num = lv_rowitem.
          IF sy-subrc = 0.
            LOOP AT <ls_row_group>-items INTO ls_template.
              " ==========================================================================
              IF lv_row_mer IS INITIAL.
                lv_row_mer = ls_listitem-rowmin + lv_lineitemdata - lv_counttp.
              ENDIF.
              lv_col_mer = ls_template-col_num.

              lo_worksheet->cursor(
                    EXPORTING
                      io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
                      io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
                    RECEIVING
                      ro_cursor = lo_cursor
                  ).
              lv_field = ls_template-value.
              ASSIGN COMPONENT lv_field OF STRUCTURE <lfs_item> TO FIELD-SYMBOL(<lfs_itemvl>).
              IF <lfs_itemvl> IS ASSIGNED AND lv_field IS NOT INITIAL.
                lo_cursor->get_cell( )->value->write_from( <lfs_itemvl> ).
                lo_style->get_style( EXPORTING iv_fieldname = lv_field
                                             iv_row = ls_template-row_num
                                             iv_col = ls_template-col_num
                                             iv_border = 'X'
                                            iv_report = iv_report
                                             iv_template = iv_template
                                           IMPORTING it_styles = lt_styles ).

                lo_cursor->get_cell( )->apply_styles( it_styles = lt_styles ).

                IF ls_template-merge_ngang > 0 OR ls_template-merge_doc > 0.
                  lo_pattern = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                    )->from_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
                    )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
                    )->to_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer + ls_template-merge_ngang )
                    )->to_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer + ls_template-merge_doc )
                    )->get_pattern( ).
                  lo_worksheet->merge_cells( lo_pattern ).

                  IF ls_template-merge_ngang IS NOT INITIAL.
                    lv_colbr = lv_col_mer.
                    lv_rowbr = lv_row_mer.
                    DO ls_template-merge_ngang TIMES.
                      lv_colbr = lv_colbr + 1.
                      lv_rowbr = lv_row_mer.
                      lo_worksheet->cursor(
                                 EXPORTING
                                   io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                                   io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                                 RECEIVING
                                   ro_cursor = lo_cursor
                               ).
                      lo_cursor->get_cell( )->apply_styles( it_styles = VALUE #( ( lo_border ) ) ).
                    ENDDO.
                  ENDIF.
                  IF ls_template-merge_doc IS NOT INITIAL.
                    lv_colbr = lv_col_mer.
                    lv_rowbr = lv_row_mer.
                    DO ls_template-merge_doc TIMES.
                      lv_colbr = lv_col_mer.
                      lv_rowbr = lv_rowbr + 1.
                      lo_worksheet->cursor(
                                 EXPORTING
                                   io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                                   io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                                 RECEIVING
                                   ro_cursor = lo_cursor
                               ).
                      lo_cursor->get_cell( )->apply_styles( it_styles = VALUE #( ( lo_border ) ) ).
                    ENDDO.
                  ENDIF.
                ENDIF.

                CLEAR: lt_styles.
                UNASSIGN: <lfs_itemvl>.
              ENDIF.
            ENDLOOP.
          ENDIF.
          "----- hết vòng row_num = lv_rowitem --------------------------------------

          lv_lineitemdata += 1.
          lv_row_mer += 1.
        ENDLOOP.

        lv_counttp = ls_listitem-count.
      ELSE.
        " ===== [FIX nhỏ] reset lv_counttp khi <ft_tbitem> không ASSIGN được, =====
        " tránh dùng lại giá trị count của item trước đó gây lệch offset dòng.
        CLEAR lv_counttp.
        " ============================================================================
      ENDIF.
      UNASSIGN: <ft_tbitem>.
      lv_count_lut += ls_listitem-count.

    ENDLOOP.
    "===== FOOTER =======================================================
    LOOP AT lt_template INTO ls_template WHERE layout = 'FOOTER'.

      IF ls_template-col_num = 0.
        lv_col_mer = 1.
      ELSE.
        lv_col_mer = ls_template-col_num.
      ENDIF.
      lv_row_mer = ls_template-row_num + lv_lineitemdata - lv_count_lut.
      lo_worksheet->cursor(
            EXPORTING
              io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
              io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
            RECEIVING
              ro_cursor = lo_cursor
          ).
      lv_field = ls_template-value.
      ASSIGN COMPONENT lv_field OF STRUCTURE <ls_data> TO <lfv_value>.
      IF <lfv_value> IS ASSIGNED AND lv_field IS NOT INITIAL.
        lo_style->get_style( EXPORTING iv_fieldname = lv_field
                                        iv_row = ls_template-row_num
                                        iv_col = ls_template-col_num
                                        iv_border = ''
                                        iv_report = iv_report
                                        iv_template = iv_template
                                      IMPORTING it_styles = lt_styles ).

        lo_cursor->get_cell( )->value->write_from( <lfv_value> ).
        lo_cursor->get_cell( )->apply_styles( it_styles = lt_styles ).
        IF ls_template-merge_ngang > 0 OR ls_template-merge_doc > 0.

          IF ls_template-merge_ngang IS NOT INITIAL.
            DO ls_template-merge_ngang TIMES.
              lv_colbr = lv_col_mer + 1.
              lv_rowbr = lv_row_mer.
              lo_worksheet->cursor(
                         EXPORTING
                           io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                           io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                         RECEIVING
                           ro_cursor = lo_cursor
                       ).
              lo_cursor->get_cell( )->apply_styles( it_styles = lt_styles ).
            ENDDO.
          ENDIF.
          IF ls_template-merge_doc IS NOT INITIAL.
            DO ls_template-merge_doc TIMES.
              lv_colbr = lv_col_mer.
              lv_rowbr = lv_row_mer + 1.
              lo_worksheet->cursor(
                         EXPORTING
                           io_column = xco_cp_xlsx=>coordinate->for_numeric_value( lv_colbr )
                           io_row    = xco_cp_xlsx=>coordinate->for_numeric_value( lv_rowbr )
                         RECEIVING
                           ro_cursor = lo_cursor
                       ).
              lo_cursor->get_cell( )->apply_styles( it_styles = lt_styles ).
            ENDDO.
          ENDIF.

          lo_pattern = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
            )->from_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer )
            )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer )
            )->to_column( xco_cp_xlsx=>coordinate->for_numeric_value( lv_col_mer + ls_template-merge_ngang )
            )->to_row( xco_cp_xlsx=>coordinate->for_numeric_value( lv_row_mer + ls_template-merge_doc )
            )->get_pattern( ).
          lo_worksheet->merge_cells( lo_pattern ).
        ENDIF.
      ENDIF.
      UNASSIGN: <lfv_value>.
      CLEAR: lv_field.
    ENDLOOP.

    CLEAR: lv_itemline, lv_row_mer, lv_itemtran, lv_colbr, lv_counttp, lv_count_lut, lv_lineitemdata.
  ENDLOOP.

  DATA(lv_content) = lo_excel->get_file_content( ).
  lv_context = lv_content.

ENDMETHOD.
ENDCLASS.
