CLASS zcl_format_amount_v2 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES: ty_amount TYPE p LENGTH 16 DECIMALS 6.

    CLASS-METHODS format_dyn_decimal
      IMPORTING
        i_amount        TYPE i_salesdocitempricingelement-conditionrateamount "ty_amount
        i_currency      TYPE waers DEFAULT 'VND'
        i_decimal_no    TYPE int4  DEFAULT '3'
      RETURNING
        VALUE(r_amount) TYPE string.

    CLASS-METHODS format_sys_decimal
      IMPORTING
        i_amount        TYPE i_salesdocitempricingelement-conditionrateamount "ty_amount
        i_currency      TYPE waers DEFAULT 'VND'
      RETURNING
        VALUE(r_amount) TYPE string.

    CLASS-METHODS format_amount
      IMPORTING
        i_amount        TYPE i_salesdocitempricingelement-conditionrateamount "ty_amount
        i_currency      TYPE waers DEFAULT 'VND'
      RETURNING
        VALUE(r_amount) TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_FORMAT_AMOUNT_V2 IMPLEMENTATION.


  METHOD format_sys_decimal.
    DATA: lv_amount TYPE zde_amount.
    DATA: lv_str TYPE string,
*          lv_dec TYPE c LENGTH 2.
          lv_dec TYPE string.
    DATA: lv_decimal_no TYPE int4.

    CHECK i_amount IS NOT INITIAL.

    "Handle for VND
    CASE i_currency.
      WHEN 'VND'.
        lv_amount = i_amount * 100.
      WHEN OTHERS.
        lv_amount = i_amount.

        "Get number of decimals from system
        SELECT SINGLE decimals
          FROM i_currency
          WHERE currency = @i_currency
        INTO @lv_decimal_no.
    ENDCASE.

    " Convert number to string with dot as decimal separator
    lv_str = |{ lv_amount DECIMALS = lv_decimal_no }|.


    " Split integer + decimal
    DATA(lv_int) = lv_str.
    SPLIT lv_str AT '.' INTO lv_int lv_dec.

    "Fill decimal length
    IF strlen( lv_dec ) < lv_decimal_no.
      DO lv_decimal_no TIMES.
        lv_dec = lv_dec && '0'.
      ENDDO.
    ENDIF.

    "Insert thousand separators (.)
    DATA: lv_formatted_int TYPE string,
          lv_len           TYPE i,
          lv_pos           TYPE i.

    DATA(l_length) = strlen( lv_int ).
    lv_len = l_length.
    lv_pos = lv_len.

    WHILE lv_pos > 3.
      lv_pos = lv_pos - 3.

      lv_formatted_int = substring(
                           val = lv_int
                           off = lv_pos
                           len = 3    ) && lv_formatted_int.
      lv_formatted_int = '.' && lv_formatted_int.
      lv_int = substring( val = lv_int off = 0 len = lv_pos ).
    ENDWHILE.

    lv_formatted_int = lv_int && lv_formatted_int.

    " Combine integer + decimal using comma
    r_amount = COND #( WHEN lv_dec IS NOT INITIAL
                       THEN lv_formatted_int && ',' && lv_dec
                       ELSE lv_formatted_int ).
  ENDMETHOD.


  METHOD format_dyn_decimal.
    DATA: lv_amount TYPE zde_amount.
    DATA: lv_str TYPE string,
*          lv_dec TYPE c LENGTH 2.
          lv_dec TYPE string.

    "Handle for VND
    CASE i_currency.
      WHEN 'VND'.
        lv_amount = i_amount * 100.
*      WHEN 'USD'.
*        lv_amount = lv_amount.
*      WHEN 'EUR'.
*        lv_amount = lv_amount.
      WHEN OTHERS.
        lv_amount = i_amount.
    ENDCASE.

    " Convert number to string with dot as decimal separator
    lv_str = |{ lv_amount DECIMALS = i_decimal_no }|.


    " Split integer + decimal
    DATA(lv_int) = lv_str.
    SPLIT lv_str AT '.' INTO lv_int lv_dec.

    "Fill decimal length
    IF strlen( lv_dec ) < i_decimal_no.
      DO i_decimal_no TIMES.
        lv_dec = lv_dec && '0'.
      ENDDO.
    ENDIF.

    "Insert thousand separators (.)
    DATA: lv_formatted_int TYPE string,
          lv_len           TYPE i,
          lv_pos           TYPE i.

    DATA(l_length) = strlen( lv_int ).
    lv_len = l_length.
    lv_pos = lv_len.

    WHILE lv_pos > 3.
      lv_pos = lv_pos - 3.

      lv_formatted_int = substring(
                           val = lv_int
                           off = lv_pos
                           len = 3    ) && lv_formatted_int.
      lv_formatted_int = '.' && lv_formatted_int.
      lv_int = substring( val = lv_int off = 0 len = lv_pos ).
    ENDWHILE.

    lv_formatted_int = lv_int && lv_formatted_int.

    " Combine integer + decimal using comma
    r_amount = COND #( WHEN lv_dec IS NOT INITIAL
                       THEN lv_formatted_int && ',' && lv_dec
                       ELSE lv_formatted_int ).
  ENDMETHOD.


  METHOD format_amount.
    DATA: lv_amount TYPE ty_amount.
    DATA: lv_str TYPE string,
          lv_dec TYPE string.
    DATA: lv_decimal_no TYPE int4.

    CHECK i_amount IS NOT INITIAL.

    "Handle for VND
    CASE i_currency.
      WHEN 'VND'.
        lv_amount = i_amount * 100.
        lv_decimal_no = 0.
      WHEN OTHERS.
        lv_amount = i_amount.
        "Get number of decimals from system
        SELECT SINGLE decimals
          FROM i_currency
          WHERE currency = @i_currency
        INTO @lv_decimal_no.
    ENDCASE.

    " Convert number to string with dot as decimal separator
    lv_str = |{ lv_amount DECIMALS = lv_decimal_no }|.


    " Split integer + decimal
    DATA(lv_int) = lv_str.
    SPLIT lv_str AT '.' INTO lv_int lv_dec.

    "Fill decimal length
    IF strlen( lv_dec ) < lv_decimal_no.
      DO lv_decimal_no TIMES.
        lv_dec = lv_dec && '0'.
      ENDDO.
    ENDIF.

    "Insert thousand separators (.)
    DATA: lv_formatted_int TYPE string,
          lv_len           TYPE i,
          lv_pos           TYPE i,
          lv_decpos        TYPE i.

    DATA(l_length) = strlen( lv_int ).
    lv_len = l_length.
    lv_pos = lv_len.
    lv_decpos = COND #( WHEN lv_decimal_no IS INITIAL
                        THEN 3
                        ELSE lv_decimal_no ).


    WHILE lv_pos > lv_decpos.
      lv_pos = lv_pos - 3.
      lv_formatted_int = substring( val = lv_int off = lv_pos len = 3 ) && lv_formatted_int.
      lv_formatted_int = '.' && lv_formatted_int.
      lv_int = substring( val = lv_int off = 0 len = lv_pos ).
    ENDWHILE.

    lv_formatted_int = lv_int && lv_formatted_int.

    " Combine integer + decimal using comma
    r_amount = COND #( WHEN lv_dec IS NOT INITIAL
                       THEN lv_formatted_int && ',' && lv_dec
                       ELSE lv_formatted_int ).
  ENDMETHOD.
ENDCLASS.
