CLASS zcl_get_style_tmpl_export DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    METHODS get_style
      IMPORTING
                iv_fieldname TYPE char72
                iv_row       TYPE int1
                iv_col       TYPE int2
                iv_border    TYPE ZDE_char1
                iv_template  TYPE char72
                iv_report    TYPE char72
      EXPORTING it_styles    TYPE if_xco_xlsx_style=>list.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_GET_STYLE_TMPL_EXPORT IMPLEMENTATION.


  METHOD get_style.
    SELECT
    row_num ,
    col_num ,
      value ,
      style ,
      merge_ngang ,
      merge_doc,
      bg_color,
      font_color
    FROM ztb_tmpl_export
    WHERE value  = @iv_fieldname
    AND   row_num = @iv_row
    AND   col_num = @iv_col
    AND   report_name = @iv_report
    AND   template = @iv_template
    INTO TABLE @DATA(lt_style).
    DATA(lo_excel) = xco_cp_xlsx=>document->empty( )->write_access( ).

    DATA: lo_style_c TYPE REF TO if_xco_xlsx_style,
          lv_size    TYPE string,
          lv_size_f  TYPE f,
          iv_style   TYPE string,
          lv_bold    TYPE ZDE_char1,
          lv_italic  TYPE ZDE_char1.
    DATA(lo_style) = xco_cp_xlsx=>style.

    "=====================
    " FONT
    "=====================
    DATA(lo_font) = xco_cp_xlsx=>style->font( ).
    DATA(lo_alignment) = xco_cp_xlsx=>style->alignment( ).
    DATA(lo_color) = xco_cp_xlsx=>style->fill( ).
    DATA(lo_border) = xco_cp_xlsx=>style->border( ).

    LOOP AT lt_style INTO DATA(ls_style).
      iv_style = ls_style-style.
      IF iv_style CP 'BN*'.
        lv_bold = abap_true.
      ELSEIF iv_style CP 'BI*'.
        lv_bold = abap_true.
        lv_italic = abap_true.
      ELSEIF iv_style CP 'NI*'.
        lv_italic = abap_true.

      ENDIF.

      DATA:  io_underline_type   TYPE REF TO cl_xco_xlsx_underline_type.

      " Font size (BN10LC → 10)
      FIND REGEX '[A-Z]{2}([0-9]{2})' IN iv_style SUBMATCHES lv_size.
      IF sy-subrc = 0.
        lv_size_f = lv_size.
        lo_style->font( )->set_size( lv_size_f ).
      ENDIF.
      lo_font->set_color( xco_cp_xlsx=>color->standard->black
            )->set_type( xco_cp_xlsx=>font_type->times_new_roman
            )->set_size( lv_size_f
            )->set_bold( iv_bold = lv_bold
            )->set_italic( iv_italic = lv_italic
            )->set_underline_type( io_underline_type = io_underline_type )
            .

      APPEND lo_font TO it_styles .
      "=====================
      " ALIGNMENT
      "=====================
      lo_style->alignment( )->set_vertical_alignment(
        xco_cp_xlsx=>vertical_alignment->center ).
      IF iv_style CP '*LC*'.
        lo_alignment->set_horizontal_alignment( xco_cp_xlsx=>horizontal_alignment->left ).
        lo_alignment->set_indent( 0 ).
        lo_alignment->set_vertical_alignment( xco_cp_xlsx=>vertical_alignment->center ).
        lo_alignment->set_wrap_text( ).
      ELSEIF iv_style CP '*LT*'.
        lo_alignment->set_horizontal_alignment( xco_cp_xlsx=>horizontal_alignment->left ).
        lo_alignment->set_indent( 0 ).
        lo_alignment->set_vertical_alignment( xco_cp_xlsx=>vertical_alignment->top ).
        lo_alignment->set_wrap_text( ).
      ELSEIF iv_style CP '*LB*'.
        lo_alignment->set_horizontal_alignment( xco_cp_xlsx=>horizontal_alignment->left ).
        lo_alignment->set_indent( 0 ).
        lo_alignment->set_vertical_alignment( xco_cp_xlsx=>vertical_alignment->bottom ).
        lo_alignment->set_wrap_text( ).
      ELSEIF iv_style CP '*CC*'.
        lo_alignment->set_horizontal_alignment( xco_cp_xlsx=>horizontal_alignment->center ).
        lo_alignment->set_indent( 0 ).
        lo_alignment->set_vertical_alignment( xco_cp_xlsx=>vertical_alignment->center ).
        lo_alignment->set_wrap_text( ).
      ELSEIF iv_style CP '*RC*'.
        lo_alignment->set_horizontal_alignment( xco_cp_xlsx=>horizontal_alignment->right ).
        lo_alignment->set_indent( 0 ).
        lo_alignment->set_vertical_alignment( xco_cp_xlsx=>vertical_alignment->center ).
        lo_alignment->set_wrap_text( ).
      ELSEIF iv_style CP '*RT*'.
        lo_alignment->set_horizontal_alignment( xco_cp_xlsx=>horizontal_alignment->right ).
        lo_alignment->set_indent( 0 ).
        lo_alignment->set_vertical_alignment( xco_cp_xlsx=>vertical_alignment->top ).
        lo_alignment->set_wrap_text( ).
      ELSEIF iv_style CP '*RB*'.
        lo_alignment->set_horizontal_alignment( xco_cp_xlsx=>horizontal_alignment->right ).
        lo_alignment->set_indent( 0 ).
        lo_alignment->set_vertical_alignment( xco_cp_xlsx=>vertical_alignment->bottom ).
        lo_alignment->set_wrap_text( ).

      ENDIF.
lo_alignment->set_wrap_text( ).
*lo_alignment->set_horizontal_alignment( xco_cp_xlsx=>horizontal_alignment->justify ).
      IF ls_style-bg_color = 'B'.
        lo_color->set_background_color( xco_cp_xlsx=>color->standard->blue ).
      ELSEIF ls_style-bg_color = 'R'.
        lo_color->set_background_color( xco_cp_xlsx=>color->standard->red ).
      ELSEIF ls_style-bg_color = 'Y'.
        lo_color->set_background_color( xco_cp_xlsx=>color->standard->yellow ).
      ELSEIF ls_style-bg_color = 'G'.
        lo_color->set_background_color( xco_cp_xlsx=>color->standard->green ).
      ELSEIF ls_style-bg_color = 'P'.
        lo_color->set_background_color( xco_cp_xlsx=>color->standard->purple ).
      ELSEIF ls_style-bg_color = 'W'.
        lo_color->set_background_color( xco_cp_xlsx=>color->standard->white ).
      ELSEIF ls_style-bg_color = 'O'.
        lo_color->set_background_color( xco_cp_xlsx=>color->standard->orange ).
      ELSEIF ls_style-bg_color = 'K'.
        lo_color->set_background_color( xco_cp_xlsx=>color->standard->black ).
      ELSE.


      ENDIF.

      IF ls_style-font_color = 'R'.
        lo_font->set_color( xco_cp_xlsx=>color->standard->red ).
      ELSEIF ls_style-font_color = 'Y'.
        lo_font->set_color( xco_cp_xlsx=>color->standard->yellow ).
      ELSEIF ls_style-font_color = 'G'.
        lo_font->set_color( xco_cp_xlsx=>color->standard->green ).
      ELSEIF ls_style-font_color = 'B'.
        lo_font->set_color( xco_cp_xlsx=>color->standard->blue ).
      ELSEIF ls_style-font_color = 'K'.
        lo_font->set_color( xco_cp_xlsx=>color->standard->black ).
      ELSEIF ls_style-font_color = 'W'.
        lo_font->set_color( xco_cp_xlsx=>color->standard->white ).
      ELSEIF ls_style-font_color = 'O'.
        lo_font->set_color( xco_cp_xlsx=>color->standard->orange ).
      ELSEIF ls_style-font_color = 'P'.
        lo_font->set_color( xco_cp_xlsx=>color->standard->purple ).
      ELSE.

      ENDIF.

      IF iv_border IS NOT INITIAL.
        lo_border->set_outline(
          io_style = xco_cp_xlsx=>border_style->thin
          io_color = xco_cp_xlsx=>color->standard->black
        ).
        it_styles = VALUE #( ( lo_font ) ( lo_alignment ) ( lo_color ) ( lo_border ) ).
      ELSE.

        it_styles = VALUE #( ( lo_font ) ( lo_alignment ) ( lo_color )  ).
      ENDIF.

    ENDLOOP.

  ENDMETHOD.
ENDCLASS.
