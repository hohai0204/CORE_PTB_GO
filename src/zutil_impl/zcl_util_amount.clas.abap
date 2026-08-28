CLASS zcl_util_amount DEFINITION
  PUBLIC FINAL
  CREATE PRIVATE
  GLOBAL FRIENDS zcl_core_util.

  PUBLIC SECTION.
    INTERFACES zif_util_amount.

protected section.
  PRIVATE SECTION.
    CLASS-DATA: gt_currency_config TYPE TABLE OF zif_util_amount~ty_currency_config.
    CLASS-METHODS: initialize_config.

ENDCLASS.



CLASS ZCL_UTIL_AMOUNT IMPLEMENTATION.


  METHOD zif_util_amount~convert_number_to_hundreds.
    DATA lv_hundreds  TYPE i.
    DATA lv_remainder TYPE i.
    DATA lv_text      TYPE string.

    " Handle values from 1 to 999
    IF iv_number >= 100.
      lv_hundreds = iv_number DIV 100.
      lv_remainder = iv_number MOD 100.

      lv_text = |{ zif_util_amount~convert_tens_and_units( lv_hundreds ) } Hundred|.

      " Add remainder if any
      IF lv_remainder > 0.
        lv_text = |{ lv_text } { zif_util_amount~convert_tens_and_units( lv_remainder ) }|.
      ENDIF.
    ELSE.
      lv_text = zif_util_amount~convert_tens_and_units( iv_number ).
    ENDIF.

    rv_text = lv_text.
  ENDMETHOD.


  METHOD zif_util_amount~convert_number_to_words.
    DATA lv_number    TYPE i.
    DATA lv_part      TYPE i.
    DATA lv_position  TYPE i.
    DATA lv_text      TYPE string.
    DATA lv_unit_name TYPE string.

    CONSTANTS lc_large_units TYPE string VALUE 'Thousand Million Billion'.
    DATA lt_large_units   TYPE TABLE OF string WITH EMPTY KEY.
    DATA iv_fraction      TYPE i.
    DATA lv_fraction_text TYPE string.

    SPLIT lc_large_units AT space INTO TABLE lt_large_units.

    " Copy input number to local variable to avoid modifying iv_number
    lv_number = iv_number.

    " Special case for zero
    IF lv_number = 0.
      rv_text = 'Zero'.
      RETURN.
    ENDIF.

    " Process each group of three digits (units, thousands, millions, etc.)
    WHILE lv_number > 0.
      lv_part = lv_number MOD 1000.  " Get last 3 digits
      lv_number = lv_number DIV 1000. " Reduce number by 3 digits

      IF lv_part > 0.
        lv_text = zif_util_amount~convert_number_to_hundreds( lv_part ).

        " Append large unit name if applicable
        IF lv_position > 0.
          READ TABLE lt_large_units INTO lv_unit_name INDEX lv_position.
          IF sy-subrc = 0.
            lv_text = |{ lv_text } { lv_unit_name }|.
          ENDIF.
        ENDIF.

        " Combine parts
        IF rv_text IS INITIAL.
          rv_text = lv_text.
        ELSE.
          rv_text = |{ lv_text } { rv_text }|.
        ENDIF.
      ENDIF.

      lv_position += 1.

      " Handle fractional part (cents) if any
      IF iv_fraction IS NOT INITIAL.
        lv_fraction_text = zif_util_amount~convert_number_to_words( iv_fraction ).
        rv_text = |{ rv_text } and{ lv_fraction_text } cents|.
      ENDIF.
    ENDWHILE.
  ENDMETHOD.


  METHOD zif_util_amount~convert_tens_and_units.
    CONSTANTS lc_units TYPE string VALUE 'One Two Three Four Five Six Seven Eight Nine'.
    CONSTANTS lc_teens TYPE string VALUE 'Eleven Twelve Thirteen Fourteen Fifteen Sixteen Seventeen Eighteen Nineteen'.
    CONSTANTS lc_tens  TYPE string VALUE 'Ten Twenty Thirty Forty Fifty Sixty Seventy Eighty Ninety'.

    DATA lt_units TYPE TABLE OF string WITH EMPTY KEY.
    DATA lt_teens TYPE TABLE OF string WITH EMPTY KEY.
    DATA lt_tens  TYPE TABLE OF string WITH EMPTY KEY.
    DATA lv_text  TYPE string.

    SPLIT lc_units AT space INTO TABLE lt_units.
    SPLIT lc_teens AT space INTO TABLE lt_teens.
    SPLIT lc_tens  AT space INTO TABLE lt_tens.

*    data(lv_text) = ''.

    IF iv_number BETWEEN 1 AND 9.
      lv_text = lt_units[ iv_number ]. " Units 1-9
    ELSEIF iv_number BETWEEN 11 AND 19.
      lv_text = lt_teens[ iv_number - 10 ]. " Teens 11-19
    ELSEIF iv_number >= 10 AND iv_number < 100.
      lv_text = lt_tens[ iv_number DIV 10 ].
      IF iv_number MOD 10 > 0.
        lv_text = |{ lv_text }-{ lt_units[ iv_number MOD 10 ] }|.
      ENDIF.
    ENDIF.

    rv_text = lv_text.
  ENDMETHOD.


  METHOD zif_util_amount~to_word.
    DATA lv_amount TYPE zde_amount.
    DATA lv_langu  TYPE char03.

    lv_amount = abs( iv_amount ).
    lv_amount *= iv_rate.
    IF iv_langu IS INITIAL.
      lv_langu = 'VI'.
    ELSE.
      lv_langu = iv_langu.
    ENDIF.
    IF lv_langu = 'VI'.
      IF iv_currency = 'VND'.

        zif_util_amount~read_raw( EXPORTING lv_number = lv_amount
                                  CHANGING  lv_word   = rv_text ).
      ELSE.
        rv_text = zif_util_amount~read_raw_number_usd( iv_amount = lv_amount
        iv_currency = iv_currency ).

      ENDIF.

    ELSE.

      rv_text = zif_util_amount~spell_amount( iv_amount   = lv_amount
                                              iv_currency = iv_currency ).
    ENDIF.
  ENDMETHOD.


  METHOD zif_util_amount~read_raw.
    DATA amount      TYPE zif_util_amount~ty_numc20.
    DATA amount1     TYPE zif_util_amount~ty_numc1.
    DATA amount2     TYPE zif_util_amount~ty_numc2.
    DATA amount3     TYPE zif_util_amount~ty_numc3.
    DATA read_tp     TYPE zif_util_amount~ty_char1.
    DATA lv_donvi    TYPE text1_016t VALUE 'đồng chẵn'.
    DATA lv_word_tmp TYPE zif_util_amount~ty_text255.

    amount = lv_number.
    SHIFT amount LEFT DELETING LEADING '0'.
    CASE strlen( amount ).
      WHEN 0.
        amount1 = 0.
        zif_util_amount~read_raw_one_number( EXPORTING amount1    = amount1
                                             CHANGING  e_in_words = lv_word ).

        lv_word = |{ lv_word } |.
      WHEN 1.
        amount1 = amount(1).
        zif_util_amount~read_raw_one_number( EXPORTING amount1    = amount1
                                             CHANGING  e_in_words = lv_word ).
        lv_word = |{ lv_word } |.
      WHEN 2.
        amount2 = amount(2).
        read_tp = 'N'.
        zif_util_amount~read_raw_two_number( EXPORTING amount2    = amount2
                                                       read_tp    = read_tp
                                             CHANGING  e_in_words = lv_word ).
        lv_word = |{ lv_word } |.
      WHEN 3.
        amount3 = amount(3).
        zif_util_amount~read_raw_three_number( EXPORTING amount3    = amount3
                                               CHANGING  e_in_words = lv_word ).
        lv_word = |{ lv_word } |.
      WHEN OTHERS.
        zif_util_amount~read_raw_n_number( EXPORTING amountn    = amount
                                           CHANGING  e_in_words = lv_word ).
    ENDCASE.
    CONCATENATE lv_word lv_donvi INTO lv_word.
    lv_word_tmp = lv_word.
    TRANSLATE lv_word_tmp(1) TO UPPER CASE.
    CONDENSE lv_word_tmp.
    lv_word = lv_word_tmp.
  ENDMETHOD.


  METHOD zif_util_amount~read_raw_number_usd.
    DATA num_nguyen    TYPE zif_util_amount~ty_numc15.
    DATA num_thapphan  TYPE zif_util_amount~ty_numc2.
    DATA thap_phan1    TYPE zif_util_amount~ty_numc1.
    DATA num_temp      TYPE string.
    DATA read_tp       TYPE char1_run_type.
    DATA read_thapphan TYPE string.
    DATA lv_text       TYPE string.
    DATA lv_word       TYPE zde_text255.
    DATA: lv_curr TYPE zde_text255.
    IF iv_currency = 'USD'.
      lv_curr = 'đô la Mỹ'.
    ELSEIF iv_currency = 'EUR'.
      lv_curr = 'Euro'.
    ENDIF.
    num_temp = iv_amount.

    SPLIT num_temp AT '.' INTO num_nguyen num_thapphan.

    zif_util_amount~read_raw_usd( EXPORTING lv_number = num_nguyen
                                  CHANGING  lv_word   = lv_text ).
    IF num_thapphan <> '00'.
      CASE num_thapphan(1).
        WHEN 0.
          thap_phan1 = num_thapphan+1(1).
          zif_util_amount~read_raw_one_number( EXPORTING amount1    = thap_phan1
                                               CHANGING  e_in_words = read_thapphan ).
        WHEN OTHERS.
          read_tp = 'Y'.
          zif_util_amount~read_raw_two_number( EXPORTING amount2    = num_thapphan
                                                         read_tp    = read_tp
                                               CHANGING  e_in_words = read_thapphan ).

      ENDCASE.
      CONCATENATE lv_text lv_curr 'và' read_thapphan 'cent' INTO lv_word SEPARATED BY space.
    ELSE.
      CONCATENATE lv_text lv_curr INTO lv_word SEPARATED BY space.
    ENDIF.
    TRANSLATE lv_word(1) TO UPPER CASE.
    CONDENSE lv_word.
    rv_text = lv_word.
  ENDMETHOD.


  METHOD zif_util_amount~read_raw_n_number.
    DATA amount1 TYPE zif_util_amount~ty_numc1.
    DATA amount2 TYPE zif_util_amount~ty_numc2.
    DATA amount3 TYPE zif_util_amount~ty_numc3.
    DATA in_temp TYPE string                   VALUE ''.
    DATA in_chen TYPE string                   VALUE ''.
    DATA dem     TYPE i                        VALUE 0.
    DATA dem0    TYPE i                        VALUE 0.
    DATA len     TYPE i.
    DATA dai     TYPE i.

    len = strlen( amountn ).
    WHILE len > 3.
      CASE dem.
        WHEN 1.
          in_chen = 'nghìn'.
        WHEN 2.
          in_chen = 'triệu'.
        WHEN 3.
          in_chen = 'tỷ'.
      ENDCASE.
      dai = len - 3.
      amount3 = amountn+dai(3).
      IF amount3 = '000'.
        dem0 += 1.
      ENDIF.
      IF amount3 <> '000'.
        zif_util_amount~read_raw_three_number( EXPORTING amount3    = amount3
                                               CHANGING  e_in_words = in_temp ).
        CONCATENATE in_temp in_chen e_in_words INTO e_in_words SEPARATED BY space.
      ELSEIF dem = 3.
        CONCATENATE in_chen e_in_words INTO e_in_words SEPARATED BY space.
      ELSEIF dem = dem0.
        CONCATENATE 'không' in_chen e_in_words INTO e_in_words SEPARATED BY space.
      ENDIF.
      dem += 1.
      IF dem > 3.
        dem = 1.
      ENDIF.
      IF len > 3.
        len -= 3.
      ENDIF.
    ENDWHILE.
    CASE dem.
      WHEN 1.
        in_chen = 'nghìn'.
      WHEN 2.
        in_chen = 'triệu'.
      WHEN 3.
        in_chen = 'tỷ'.
    ENDCASE.
    IF len = 1.
      amount1 = amountn(1).
      zif_util_amount~read_raw_one_number( EXPORTING amount1    = amount1
                                           CHANGING  e_in_words = in_temp ).
      CONCATENATE in_temp in_chen e_in_words INTO e_in_words SEPARATED BY space.
    ENDIF.
    IF len = 2.
      amount2 = amountn(2).
      zif_util_amount~read_raw_two_number( EXPORTING amount2    = amount2
                                                     read_tp    = 'N'
                                           CHANGING  e_in_words = in_temp ).
      CONCATENATE in_temp in_chen e_in_words INTO e_in_words SEPARATED BY space.
    ENDIF.
    IF len = 3.
      amount3 = amountn(3).
      zif_util_amount~read_raw_three_number( EXPORTING amount3    = amount3
                                             CHANGING  e_in_words = in_temp ).
      CONCATENATE in_temp in_chen e_in_words INTO e_in_words SEPARATED BY space.
    ENDIF.
  ENDMETHOD.


  METHOD zif_util_amount~read_raw_one_number.
    CASE amount1.
      WHEN '0'.
        e_in_words = 'không'.
      WHEN '1'.
        e_in_words = 'một'.
      WHEN '2'.
        e_in_words = 'hai'.
      WHEN '3'.
        e_in_words = 'ba'.
      WHEN '4'.
        e_in_words = 'bốn'.
      WHEN '5'.
        e_in_words = 'năm'.
      WHEN '6'.
        e_in_words = 'sáu'.
      WHEN '7'.
        e_in_words = 'bảy'.
      WHEN '8'.
        e_in_words = 'tám'.
      WHEN '9'.
        e_in_words = 'chín'.
      WHEN OTHERS.
    ENDCASE.
  ENDMETHOD.


  METHOD zif_util_amount~read_raw_three_number.
    DATA amount1     TYPE zif_util_amount~ty_numc1.
    DATA amount2     TYPE zif_util_amount~ty_numc2.
    DATA e_in_words1 TYPE string.

    e_in_words = 'trăm'.
    IF amount3+1(1) = '0'.
      IF amount3+2(1) = '0'.
        amount1 = amount3(1).
        zif_util_amount~read_raw_one_number( EXPORTING amount1    = amount1
                                             CHANGING  e_in_words = e_in_words ).
        CONCATENATE e_in_words 'trăm' INTO e_in_words SEPARATED BY space.
      ELSE.
        amount1 = amount3(1).
        zif_util_amount~read_raw_one_number( EXPORTING amount1    = amount1
                                             CHANGING  e_in_words = e_in_words ).
        amount1 = amount3+2(1).
        zif_util_amount~read_raw_one_number( EXPORTING amount1    = amount1
                                             CHANGING  e_in_words = e_in_words1 ).
        CONCATENATE e_in_words 'trăm lẻ' e_in_words1 INTO e_in_words SEPARATED BY space.
      ENDIF.
    ELSE.
      amount1 = amount3(1).
      zif_util_amount~read_raw_one_number( EXPORTING amount1    = amount1
                                           CHANGING  e_in_words = e_in_words ).
      amount2 = amount3+1(2).
      zif_util_amount~read_raw_two_number( EXPORTING amount2    = amount2
                                                     read_tp    = 'N'
                                           CHANGING  e_in_words = e_in_words1 ).
      CONCATENATE e_in_words 'trăm' e_in_words1 INTO e_in_words SEPARATED BY space.
    ENDIF.
  ENDMETHOD.


  METHOD zif_util_amount~read_raw_two_number.
    DATA amount1     TYPE zif_util_amount~ty_numc1.
    DATA e_in_words1 TYPE string.

    e_in_words = 'mười'.
    IF amount2+1(1) = '0' AND amount2(1) <> '1' AND read_tp = 'N'.
      amount1 = amount2(1).
      zif_util_amount~read_raw_one_number( EXPORTING amount1    = amount1
                                           CHANGING  e_in_words = e_in_words ).
      CONCATENATE e_in_words 'mươi' INTO e_in_words SEPARATED BY space.
    ENDIF.
    " Danh cho 2 chu so thap phan
    " khi 1,50 duoc doc la mot phay nam, khong phai la mot phay nam muoi.
    IF amount2+1(1) = '0' AND amount2(1) <> '0' AND read_tp = 'Y'.
      amount1 = amount2(1).
      zif_util_amount~read_raw_one_number( EXPORTING amount1    = amount1
                                           CHANGING  e_in_words = e_in_words ).
    ENDIF.
*  IF AMOUNT+1(1) = '0' AND AMOUNT(1) = '1' AND READ_TP EQ 'Y'.
*    E_IN_WORDS = 'mười'.
*  ENDIF.
***************************
    IF amount2+1(1) = '0'.
*      RETURN.
    ENDIF.

    CASE amount2+1(1).
      WHEN '5'.
        IF amount2(1) = '1'.
          e_in_words = 'mười lăm'.
        ELSE.
          amount1 = amount2(1).
          zif_util_amount~read_raw_one_number( EXPORTING amount1    = amount1
                                               CHANGING  e_in_words = e_in_words ).
          CONCATENATE e_in_words 'mươi lăm' INTO e_in_words SEPARATED BY space.
        ENDIF.
      WHEN '1'.
        IF amount2(1) = '1'.
          e_in_words = 'mười một'.
        ELSE.
          amount1 = amount2(1).
          zif_util_amount~read_raw_one_number( EXPORTING amount1    = amount1
                                               CHANGING  e_in_words = e_in_words ).
          CONCATENATE e_in_words 'mươi mốt' INTO e_in_words SEPARATED BY space.
        ENDIF.
      WHEN OTHERS.
        IF amount2(1) = '1'.
          e_in_words = 'mười'.
          amount1 = amount2+1(1).
          IF amount1 <> '0'.
            zif_util_amount~read_raw_one_number( EXPORTING amount1    = amount1
                                                 CHANGING  e_in_words = e_in_words ).
            CONCATENATE 'mười' e_in_words INTO e_in_words SEPARATED BY space.
          ENDIF.
        ELSE.
          amount1 = amount2(1).
          zif_util_amount~read_raw_one_number( EXPORTING amount1    = amount1
                                               CHANGING  e_in_words = e_in_words ).
          amount1 = amount2+1(1).
          zif_util_amount~read_raw_one_number( EXPORTING amount1    = amount1
                                               CHANGING  e_in_words = e_in_words1 ).
          IF e_in_words1 <> 'không'.
            CONCATENATE e_in_words 'mươi' e_in_words1 INTO e_in_words SEPARATED BY space.
          ELSE.
            CONCATENATE e_in_words 'mươi' INTO e_in_words SEPARATED BY space.
          ENDIF.
        ENDIF.
    ENDCASE.
  ENDMETHOD.


  METHOD zif_util_amount~read_raw_usd.
    DATA amount  TYPE zif_util_amount~ty_numc20.
    DATA amount1 TYPE zif_util_amount~ty_numc1.
    DATA amount2 TYPE zif_util_amount~ty_numc2.
    DATA amount3 TYPE zif_util_amount~ty_numc3.
    DATA read_tp TYPE zif_util_amount~ty_char1.

    amount = lv_number.
    SHIFT amount LEFT DELETING LEADING '0'.
    CASE strlen( amount ).
      WHEN 0.
        amount1 = 0.
        zif_util_amount~read_raw_one_number( EXPORTING amount1    = amount1
                                             CHANGING  e_in_words = lv_word ).
        lv_word = |{ lv_word } |.
      WHEN 1.
        amount1 = amount(1).
        zif_util_amount~read_raw_one_number( EXPORTING amount1    = amount1
                                             CHANGING  e_in_words = lv_word ).
        lv_word = |{ lv_word } |.
      WHEN 2.
        amount2 = amount(2).
        read_tp = 'N'.
        zif_util_amount~read_raw_two_number( EXPORTING amount2    = amount2
                                                       read_tp    = read_tp
                                             CHANGING  e_in_words = lv_word ).
        lv_word = |{ lv_word } |.
      WHEN 3.
        amount3 = amount(3).
        zif_util_amount~read_raw_three_number( EXPORTING amount3    = amount3
                                               CHANGING  e_in_words = lv_word ).
        lv_word = |{ lv_word } |.
      WHEN OTHERS.
        zif_util_amount~read_raw_n_number( EXPORTING amountn    = amount
                                           CHANGING  e_in_words = lv_word ).
    ENDCASE.
  ENDMETHOD.


  METHOD zif_util_amount~spell_amount.
    DATA lv_integer_part   TYPE i.
    DATA lv_fraction_part  TYPE i.
    DATA lv_integer_words  TYPE string.
    DATA lv_fraction_words TYPE string.
    DATA lv_text           TYPE zde_text255.
    DATA lv_currency       TYPE text1_016t.

    IF iv_currency = 'USD'.
      lv_currency = 'dollar'.
    ELSE.
      lv_currency = 'Vietnamese Dong'.
    ENDIF.
    lv_integer_part = floor( iv_amount ).
    lv_fraction_part = floor( ( iv_amount - lv_integer_part ) * 100 + 5 / 10 ).
    lv_integer_words = zif_util_amount~convert_number_to_words( lv_integer_part ).
    lv_fraction_words = zif_util_amount~convert_number_to_words( lv_fraction_part ).
    IF iv_currency = 'USD'.
      lv_text = |{ lv_integer_words } { lv_currency } and { lv_fraction_words } cents|.
    ELSE.
      lv_text = |{ lv_integer_words } { lv_currency }|.
    ENDIF.
    TRANSLATE lv_text TO LOWER CASE.
    TRANSLATE lv_text(1) TO UPPER CASE.
    rv_text = lv_text.
  ENDMETHOD.


  METHOD zif_util_amount~format_currency.
    DATA: lv_amount_str   TYPE string,
          lv_integer_part TYPE string,
          lv_decimal_part TYPE string,
          lv_temp         TYPE string,
          lv_len          TYPE i,
          lv_pos          TYPE i,
          lv_is_negative  TYPE abap_bool,
          lv_abs_amount   TYPE p DECIMALS 2,
          ls_config       TYPE zif_util_amount~ty_currency_config.

    " Get currency configuration
    ls_config = zif_util_amount~get_currency_config( iv_currency ).


    " Check if amount is negative
    IF iv_amount < 0.
      lv_is_negative = abap_true.
      lv_abs_amount = abs( iv_amount ).
    ELSE.
      lv_is_negative = abap_false.
      lv_abs_amount = iv_amount.
    ENDIF.

    " Convert amount to string with proper decimal places
    IF ls_config-decimal_places = 0.
      " For VND - no decimal places
      lv_amount_str = |{ lv_abs_amount DECIMALS = 0 }|.
      CONDENSE lv_amount_str NO-GAPS.
    ELSE.
      " For USD - with decimal places
      lv_amount_str = |{ lv_abs_amount DECIMALS = 2 }|.
      CONDENSE lv_amount_str NO-GAPS.
    ENDIF.

    " Split integer and decimal parts
    IF ls_config-decimal_places > 0.
*      SPLIT lv_amount_str AT ls_config-decimal_sep INTO lv_integer_part lv_decimal_part.
      SPLIT lv_amount_str AT '.' INTO lv_integer_part lv_decimal_part.
    ELSE.
      " Remove any decimal part for VND
      SPLIT lv_amount_str AT '.' INTO lv_integer_part lv_decimal_part.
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


  METHOD zif_util_amount~get_currency_config.
    " Initialize config if not done yet
    IF gt_currency_config IS INITIAL.
      initialize_config( ).
    ENDIF.

    " Find configuration for currency
    READ TABLE gt_currency_config INTO rs_config
      WITH KEY currency = iv_currency.

    " Default to USD format if not found
    IF sy-subrc <> 0.
      rs_config-currency = iv_currency.
      rs_config-decimal_places = 2.
      rs_config-thousand_sep = '.'.
      rs_config-decimal_sep = ','.
    ENDIF.
  ENDMETHOD.


  METHOD initialize_config.
    DATA: ls_config TYPE zif_util_amount~ty_currency_config.
* ===== Format default
*    " VND Configuration
*    ls_config-currency = 'VND'.
*    ls_config-decimal_places = 0.
*    ls_config-thousand_sep = ','.
*    ls_config-decimal_sep = '.'.
*    APPEND ls_config TO gt_currency_config.
*
*    " USD Configuration
*    ls_config-currency = 'USD'.
*    ls_config-decimal_places = 2.
*    ls_config-thousand_sep = ','.
*    ls_config-decimal_sep = '.'.
*    APPEND ls_config TO gt_currency_config.
*
*    " EUR Configuration (bonus)
*    ls_config-currency = 'EUR'.
*    ls_config-decimal_places = 2.
*    ls_config-thousand_sep = '.'.
*    ls_config-decimal_sep = ','.
*    APPEND ls_config TO gt_currency_config.

* ===== Format PMC
    " VND Configuration
    ls_config-currency = 'VND'.
    ls_config-decimal_places = 0.
    ls_config-thousand_sep = '.'.
    ls_config-decimal_sep = ','.
    APPEND ls_config TO gt_currency_config.

    " USD Configuration
    ls_config-currency = 'USD'.
    ls_config-decimal_places = 2.
    ls_config-thousand_sep = '.'.
    ls_config-decimal_sep = ','.
    APPEND ls_config TO gt_currency_config.
  ENDMETHOD.
ENDCLASS.
