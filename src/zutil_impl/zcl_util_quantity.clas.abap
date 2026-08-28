CLASS zcl_util_quantity DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES zif_util_quantity.
  PROTECTED SECTION.
  PRIVATE SECTION.
    CLASS-DATA: gt_unit_config TYPE TABLE OF zif_util_quantity~ty_unit_config.
    CLASS-METHODS: initialize_config.
ENDCLASS.



CLASS zcl_util_quantity IMPLEMENTATION.


  METHOD zif_util_quantity~format_quantity.
    DATA: lv_quant_str    TYPE string,
          lv_integer_part TYPE string,
          lv_decimal_part TYPE string,
          lv_temp         TYPE string,
          lv_len          TYPE i,
          lv_pos          TYPE i,
          lv_is_negative  TYPE abap_bool,
          lv_abs_quant    TYPE p DECIMALS 3,
          ls_config       TYPE zif_util_quantity~ty_unit_config.

    " Get currency configuration
    TRY.
        ls_config = zif_util_quantity~get_unit_config( iv_unit ).
      CATCH zcx_util_error INTO DATA(lx_error).
        	  DATA(err) = lx_error->get_text( ).
    	  ENDTRY.
    	
    	 IF ls_config-meins = 'M3'.
      	 ls_config-decimal_places = 3.
    	 ENDIF.

    " Check if amount is negative
    IF iv_quantity < 0.
      lv_is_negative = abap_true.
      lv_abs_quant = abs( iv_quantity ).
    ELSE.
      lv_is_negative = abap_false.
      lv_abs_quant = iv_quantity.
    ENDIF.

    " Convert amount to string with proper decimal places
    IF ls_config-decimal_places = 0.
      lv_quant_str = |{ lv_abs_quant DECIMALS = 0 }|.
      CONDENSE lv_quant_str NO-GAPS.
    ELSE.
      lv_quant_str = |{ lv_abs_quant DECIMALS = ls_config-decimal_places }|.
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
    IF ls_config-decimal_places > 0 AND lv_decimal_part IS NOT INITIAL.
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
  ENDMETHOD.


  METHOD zif_util_quantity~format_dyn_quantity.
    DATA: is_negative  TYPE abap_bool.
    DATA: lv_str TYPE string,
          lv_dec TYPE string.


    CHECK iv_quantity IS NOT INITIAL.

    " Convert number to string with dot as decimal separator
    lv_str = |{ iv_quantity DECIMALS = iv_decimal_no }|.

    IF iv_quantity < 0.
      is_negative = abap_true.
      lv_str = |{ abs( iv_quantity ) DECIMALS = iv_decimal_no }|.
    ENDIF.

    " Split integer + decimal
    DATA(lv_int) = lv_str.
    SPLIT lv_str AT '.' INTO lv_int lv_dec.

    "Fill decimal length
    lv_dec = lv_dec && repeat(
              val = '0'
              occ = iv_decimal_no - strlen( lv_dec )
            ).

    " Insert thousand separators (.)
    DATA: lv_formatted_int TYPE string,
          lv_len           TYPE i,
          lv_pos           TYPE i.

    DATA(l_length)   = strlen( lv_int ).
    lv_len = l_length.
    lv_pos = lv_len.


    WHILE lv_pos > 3.
      lv_pos = lv_pos - 3.

      lv_formatted_int =
          substring(
              val = lv_int
              off = lv_pos
              len = 3 ) && lv_formatted_int.

      lv_formatted_int = '.' && lv_formatted_int.

      lv_int = substring(
                  val = lv_int
                  off = 0
                  len = lv_pos ).
    ENDWHILE.

    lv_formatted_int = lv_int && lv_formatted_int.

    " Combine integer + decimal using comma
    rv_formatted = COND #( WHEN lv_dec IS NOT INITIAL
                       THEN lv_formatted_int && ',' && lv_dec
                       ELSE lv_formatted_int ).

    " Handle negative values based on parameter
    IF is_negative = abap_true.
      IF iv_is_negative_bracket = abap_true.
        " Use parentheses for negative values
        rv_formatted = |({ rv_formatted })|.
      ELSE.
        " Use minus sign (default behavior)
        rv_formatted = |-{ rv_formatted }|.
      ENDIF.
    ENDIF.
  ENDMETHOD.


  METHOD zif_util_quantity~format_number.
    DATA: lv_quant_str    TYPE string,
          lv_integer_part TYPE string,
          lv_decimal_part TYPE string,
          lv_temp         TYPE string,
          lv_len          TYPE i,
          lv_pos          TYPE i,
          lv_is_negative  TYPE abap_bool,
          lv_abs_quant    TYPE p LENGTH 16 DECIMALS 10,
          ls_config       TYPE zif_util_quantity~ty_unit_config.

    " Get currency configuration
    ls_config = zif_util_quantity~get_unit_config( iv_unit ).


    " Check if amount is negative
    IF iv_number < 0.
      lv_is_negative = abap_true.
      lv_abs_quant = abs( iv_number ).
    ELSE.
      lv_is_negative = abap_false.
      lv_abs_quant = iv_number.
    ENDIF.

    " Convert amount to string with proper decimal places
    IF ls_config-decimal_places = 0.
      lv_quant_str = |{ lv_abs_quant DECIMALS = 0 }|.
      CONDENSE lv_quant_str NO-GAPS.
    ELSE.
      lv_quant_str = |{ lv_abs_quant DECIMALS = ls_config-decimal_places }|.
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
    IF ls_config-decimal_places > 0 AND lv_decimal_part IS NOT INITIAL.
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
  ENDMETHOD.


  METHOD zif_util_quantity~get_unit_config.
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
    unitofmeasure~unitofmeasure AS meins,
    unitofmeasure~unitofmeasurenumberofdecimals AS decimal_places,
    '.' AS thousand_sep,
    ',' AS decimal_sep
    FROM i_unitofmeasure AS unitofmeasure
    INTO CORRESPONDING FIELDS OF TABLE @gt_unit_config. "#EC CI_NOWHERE
  ENDMETHOD.
ENDCLASS.
