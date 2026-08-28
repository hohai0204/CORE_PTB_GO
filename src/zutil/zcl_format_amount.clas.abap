CLASS zcl_format_amount DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
        TYPES: ty_curr TYPE ZDE_AMOUNT23.
    CLASS-METHODS format_amount
      IMPORTING
        i_amount        TYPE ty_curr
        i_currency      TYPE waers
      RETURNING
        VALUE(r_amount) TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_FORMAT_AMOUNT IMPLEMENTATION.


 METHOD format_amount.

    DATA: lv_str      TYPE string,
          lv_dec      TYPE string,
          lv_amount   TYPE ZDE_AMOUNT23,
          lv_sign type abap_boolean,
          lv_decimals TYPE i.
if i_amount >= 0.
lv_amount = abs( i_amount ).
ELSE.
lv_sign = abap_true.
lv_amount = abs( i_amount ).
ENDIF.
    " --- Nhân theo loại tiền ---
    CASE i_currency.
      WHEN 'VND'.
        lv_amount   = lv_amount * 100.
        lv_decimals = 0.
      WHEN 'USD'.
        lv_amount   = lv_amount.
        lv_decimals = 2.
      WHEN OTHERS.
        lv_amount   = lv_amount * 100.
        lv_decimals = 0.
    ENDCASE.

    " --- Convert sang string theo số decimal ---
    lv_str = |{ lv_amount DECIMALS = lv_decimals }|.

    " --- Split integer + decimal ---
    DATA(lv_int) = lv_str.
    CLEAR lv_dec.

    IF lv_decimals > 0.
      SPLIT lv_str AT '.' INTO lv_int lv_dec.

      " đảm bảo đủ số decimal
      WHILE strlen( lv_dec ) < lv_decimals.
        lv_dec = lv_dec && '0'.
      ENDWHILE.

    ELSE.
      lv_int = lv_str.
    ENDIF.

    " --- Insert thousand separator (.) ---
    DATA lv_formatted_int TYPE string.
    DATA(l_length) = strlen( lv_int ).
    DATA lv_len TYPE i.
    lv_len = l_length.

    DATA lv_pos TYPE i.
    lv_pos = lv_len.

    WHILE lv_pos > 3.
      lv_pos = lv_pos - 3.
      lv_formatted_int = substring( val = lv_int off = lv_pos len = 3 ) && lv_formatted_int.
      lv_formatted_int = '.' && lv_formatted_int.
      lv_int = substring( val = lv_int off = 0 len = lv_pos ).
    ENDWHILE.

    lv_formatted_int = lv_int && lv_formatted_int.

    " --- Combine ---
    IF lv_decimals > 0.
      r_amount = lv_formatted_int && ',' && lv_dec.

    ELSE.
      r_amount = lv_formatted_int.
    ENDIF.
    If lv_sign is not inITIAL.
     r_amount = |({ r_amount })|.
    ELSE.

    ENDIF.
  ENDMETHOD.
ENDCLASS.
