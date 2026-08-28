CLASS zcl_format_quan DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

   TYPES: BEGIN OF ty_unit_config,
           meins          TYPE meins,
           decimal_places TYPE i,
           thousand_sep   TYPE c LENGTH 1,
           decimal_sep    TYPE c LENGTH 1,
         END OF ty_unit_config.
            CLASS-DATA: gt_unit_config TYPE TABLE OF ty_unit_config.
    CLASS-METHODS: initialize_config.
    METHODS
    format_quantity
      IMPORTING
                iv_quantity            TYPE menge_d
                iv_unit                TYPE meins
                iv_is_negative_bracket TYPE abap_bool
      RETURNING
                VALUE(rv_formatted)    TYPE string.
                  METHODS get_unit_config
    IMPORTING
              iv_meins         TYPE meins
    RETURNING
              VALUE(rs_config) TYPE ty_unit_config.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_FORMAT_QUAN IMPLEMENTATION.


  METHOD format_quantity.
    DATA: lv_quant_str    TYPE string,
          lv_integer_part TYPE string,
          lv_decimal_part TYPE string,
          lv_temp         TYPE string,
          lv_len          TYPE i,
          lv_pos          TYPE i,
          lv_is_negative  TYPE abap_bool,
          lv_abs_quant    TYPE p DECIMALS 3,
          ls_config       TYPE ty_unit_config.

if iv_quantity is not initial.
    " Get currency configuration
    if iv_unit is not INITIAL.
    ls_config = get_unit_config( iv_unit ).
ELSE.
ls_config-decimal_places = 0.
ls_config-thousand_sep = '.'.
ls_config-decimal_sep = ','.

ENDIF.



    " Check if amount is negative
    IF iv_quantity < 0.
      lv_is_negative = abap_true.
      lv_abs_quant = abs( iv_quantity ).
    ELSE.
      lv_is_negative = abap_false.
      lv_abs_quant = iv_quantity.
    ENDIF.

    DATA: lv_dec_places TYPE i.
    lv_dec_places = ls_config-decimal_places.

    " Nếu cấu hình không lẻ (0), nhưng giá trị thực tế lại lẻ (ví dụ: 10.5)
    IF lv_dec_places = 0 AND ( lv_abs_quant MOD 1 ) <> 0.
      " Đặt số decimal places bằng số chữ số lẻ thực tế (tối đa theo kiểu dữ liệu, ví dụ là 3)
      " Hoặc bạn có thể hardcode bằng 2, 3 tùy nhu cầu. Dưới đây gán tạm là 3 để giữ phần lẻ.
      lv_dec_places = 3.
    ENDIF.
    " -------------------------------------
if lv_dec_places > 3.
lv_dec_places = 3.
ENDIF.
    " Convert amount to string with proper decimal places
" Convert amount to string with proper decimal places
    IF lv_dec_places = 0.
      lv_quant_str = |{ lv_abs_quant DECIMALS = 0 }|.
      CONDENSE lv_quant_str NO-GAPS.
    ELSE.
      " Sử dụng lv_dec_places thay vì ls_config-decimal_places trực tiếp
      lv_quant_str = |{ lv_abs_quant DECIMALS = lv_dec_places }|.
      CONDENSE lv_quant_str NO-GAPS.
    ENDIF.

    " Split integer and decimal parts
    IF ls_config-decimal_places > 0.
      SPLIT lv_quant_str AT '.' INTO lv_integer_part lv_decimal_part.
*      SPLIT lv_quant_str AT ls_config-decimal_sep INTO lv_integer_part lv_decimal_part.
    ELSE.
      " Remove any decimal part for VND
      SPLIT lv_quant_str AT '.' INTO lv_integer_part lv_decimal_part.
    ENDIF.

    " Add thousand separators to integer part
    lv_len = strlen( lv_integer_part ).
    lv_pos = lv_len MOD 3.

    IF lv_pos > 0.
      rv_formatted = lv_integer_part+0(lv_pos).
      IF lv_len > lv_pos.
        rv_formatted = |{ rv_formatted }{ ls_config-thousand_sep }|.
      ENDIF.
    ENDIF.

    " Add remaining groups of 3 digits
    WHILE lv_pos < lv_len.
      IF lv_pos > 0 AND rv_formatted IS NOT INITIAL.
        lv_temp = lv_integer_part+lv_pos(3).
        rv_formatted = |{ rv_formatted }{ lv_temp }|.
      ELSE.
        lv_temp = lv_integer_part+lv_pos(3).
        rv_formatted = lv_temp.
      ENDIF.

      lv_pos = lv_pos + 3.
      IF lv_pos < lv_len.
        rv_formatted = |{ rv_formatted }{ ls_config-thousand_sep }|.
      ENDIF.
    ENDWHILE.

    " Add decimal part if needed
    IF lv_dec_places > 0 AND lv_decimal_part IS NOT INITIAL.
      rv_formatted = |{ rv_formatted }{ ls_config-decimal_sep }{ lv_decimal_part }|.
    ENDIF.

    " Handle negative values based on parameter
    IF lv_is_negative = abap_true.
      IF iv_is_negative_bracket = abap_true.
        " Use parentheses for negative values
        rv_formatted = |({ rv_formatted })|.
      ELSE.
        " Use minus sign (default behavior)
        rv_formatted = |-{ rv_formatted }|.
      ENDIF.
    ENDIF.

    ENDIF.
  ENDMETHOD.


  METHOD get_unit_config.
    " Initialize config if not done yet
    IF gt_unit_config IS INITIAL.
      initialize_config( ).
    ENDIF.
    " Find configuration for currency
    READ TABLE gt_unit_config INTO rs_config
      WITH KEY meins = iv_meins.

    " Default to USD format if not found
    IF sy-subrc <> 0.
      IF iv_meins+0(1) = 'Z'.
        rs_config-meins = iv_meins.
        rs_config-decimal_places = iv_meins+1(2).
        rs_config-thousand_sep = '.'.
        rs_config-decimal_sep = ','.
*      ELSEIF iv_meins = 'Z1'.
*        rs_config-meins = iv_meins.
*        rs_config-decimal_places = 1.
*        rs_config-thousand_sep = '.'.
*        rs_config-decimal_sep = ','.
*      ELSEIF iv_meins = 'Z2'.
*        rs_config-meins = iv_meins.
*        rs_config-decimal_places = 2.
*        rs_config-thousand_sep = '.'.
*        rs_config-decimal_sep = ','.
*      ELSEIF iv_meins = 'Z3'.
*        rs_config-meins = iv_meins.
*        rs_config-decimal_places = 3.
*        rs_config-thousand_sep = '.'.
*        rs_config-decimal_sep = ','.
      ELSE.
        rs_config-meins = iv_meins.
        rs_config-decimal_places = 2.
        rs_config-thousand_sep = '.'.
        rs_config-decimal_sep = ','.
      ENDIF.
    ENDIF.
  ENDMETHOD.


    METHOD initialize_config.

    SELECT
    UnitOfMeasure~unitofmeasure AS meins,
    UnitOfMeasure~unitofmeasurenumberofdecimals AS decimal_places,
    '.' AS thousand_sep,
    ',' AS decimal_sep
    FROM I_UnitOfMeasure AS UnitOfMeasure
    INTO CORRESPONDING FIELDS OF TABLE @gt_unit_config. "#EC CI_NOWHERE
  ENDMETHOD.
ENDCLASS.
