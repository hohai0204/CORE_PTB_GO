CLASS zcl_core_util_sample DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    CLASS-METHODS datetime
      IMPORTING !out TYPE REF TO if_oo_adt_classrun_out. " ADT console out

    CLASS-METHODS amount
      IMPORTING !out TYPE REF TO if_oo_adt_classrun_out. " ADT console out

    CLASS-METHODS convert
      IMPORTING !out TYPE REF TO if_oo_adt_classrun_out. " ADT console out

protected section.
private section.
ENDCLASS.



CLASS ZCL_CORE_UTIL_SAMPLE IMPLEMENTATION.


  METHOD amount.
    DATA lv_amount           TYPE zde_amount.
    DATA lv_amount_formatted TYPE string.
    DATA lv_word             TYPE zif_util_amount=>ty_text255.

    lv_amount = 123561011.
    TRY.
        lv_word = zcl_core_util=>amount_to_word( iv_amount   = lv_amount
                                                 iv_currency = 'VND'
                                                 iv_rate     = 1
                                                 iv_langu    = 'VI' ).
        out->write( |{ lv_amount } --> { lv_word }| ).
        out->write( |{ '' WIDTH = 80 PAD = '-' }| ).

        lv_word = zcl_core_util=>amount_to_word( iv_amount   = lv_amount
                                                 iv_currency = 'VND'
                                                 iv_rate     = 1
                                                 iv_langu    = 'EN' ).
        out->write( |{ lv_amount } --> { lv_word }| ).
        out->write( |{ '' WIDTH = 80 PAD = '-' }| ).

        lv_amount = '1234580.11'.
        lv_word = zcl_core_util=>amount_to_word( iv_amount   = lv_amount
                                                 iv_currency = 'USD'
                                                 iv_rate     = 1
                                                 iv_langu    = 'VI' ).
        out->write( |{ lv_amount } --> { lv_word }| ).
        out->write( |{ '' WIDTH = 80 PAD = '-' }| ).
        lv_word = zcl_core_util=>amount_to_word( iv_amount   = lv_amount
                                                 iv_currency = 'USD'
                                                 iv_rate     = 1
                                                 iv_langu    = 'EN' ).
        out->write( |{ lv_amount } --> { lv_word }| ).
        out->write( |{ '' WIDTH = 80 PAD = '-' }| ).

        lv_amount_formatted = zcl_core_util=>amount_format( iv_amount   = CONV #( lv_amount )
                                                            iv_currency = 'VND' ).
        out->write( |Format VND: { lv_amount } --> { lv_amount_formatted }| ).
        out->write( |{ '' WIDTH = 80 PAD = '-' }| ).

        lv_amount_formatted = zcl_core_util=>amount_format( iv_amount   = CONV #( lv_amount * -1 )
                                                            iv_currency = 'VND' ).
        out->write( |Format VND (negative): { lv_amount * -1 } --> { lv_amount_formatted }| ).
        out->write( |{ '' WIDTH = 80 PAD = '-' }| ).

        lv_amount_formatted = zcl_core_util=>amount_format( iv_amount              = CONV #( lv_amount * -1 )
                                                            iv_currency            = 'VND'
                                                            iv_is_negative_bracket = abap_true ).
        out->write( |Format VND (negative bracket): { lv_amount * -1 } --> { lv_amount_formatted }| ).
        out->write( |{ '' WIDTH = 80 PAD = '-' }| ).

        lv_amount_formatted = zcl_core_util=>amount_format( iv_amount   = CONV #( lv_amount )
                                                            iv_currency = 'USD' ).
        out->write( |Format USD: { lv_amount } --> { lv_amount_formatted }| ).
        out->write( |{ '' WIDTH = 80 PAD = '-' }| ).

        lv_amount_formatted = zcl_core_util=>amount_format( iv_amount   = CONV #( lv_amount * -1 )
                                                            iv_currency = 'USD' ).
        out->write( |Format USD (negative): { lv_amount * -1 } --> { lv_amount_formatted }| ).
        out->write( |{ '' WIDTH = 80 PAD = '-' }| ).

        lv_amount_formatted = zcl_core_util=>amount_format( iv_amount              = CONV #( lv_amount * -1 )
                                                            iv_currency            = 'USD'
                                                            iv_is_negative_bracket = abap_true ).
        out->write( |Format USD (negative bracket): { lv_amount * -1 } --> { lv_amount_formatted }| ).
        out->write( |{ '' WIDTH = 80 PAD = '-' }| ).

      ##NO_HANDLER
      CATCH zcx_util_error.

    ENDTRY.
  ENDMETHOD.


  METHOD convert.
    DATA lv_address       TYPE string.
    DATA lv_clean_address TYPE string.

    TYPES: BEGIN OF ty_case,
             in  TYPE string,
             out TYPE string,
           END OF ty_case.
    DATA cases TYPE STANDARD TABLE OF ty_case WITH EMPTY KEY.

    cases = VALUE #( ( in = `  , 01 Duong so 2, , ,P. ABC , `   out = `01 Duong so 2, P. ABC` )
                     ( in = `, 01 Duong so 2, , , P. ABC,`      out = `01 Duong so 2, P. ABC` )
                     ( in = `01 Duong so 2, , P. ABC`           out = `01 Duong so 2, P. ABC` )
                     ( in = `, , 01 Duong so 2`                 out = `01 Duong so 2` )
                     ( in = `01 Duong so 2 , ,`                 out = `01 Duong so 2` )
                     ( in = `01 Duong so 2,,,P. ABC`            out = `01 Duong so 2, P. ABC` )
                     ( in = `01 Duong so 2 ,  , P. ABC`         out = `01 Duong so 2, P. ABC` )
                     ( in = ` , , , `                           out = `` )
                     ( in = `01 Duong so 2`                     out = `01 Duong so 2` )
                     ( in = `01 Duong so 2 , P.ABC`             out = `01 Duong so 2, P.ABC` )
                     ( in = `01-Duong-so-2 , , P. ABC `         out = `01-Duong-so-2, P. ABC` )
                     ( in = `  , 01 Đường Số 2 , , P. ABC, `    out = `01 Đường Số 2, P. ABC` )
                     ( in = `01   Duong    so  2 ,  P.  ABC   ` out = `01   Duong    so  2, P.  ABC` )
                     ( in = `,01 Duong so 2,P. ABC,`            out = `01 Duong so 2, P. ABC` )
                     ( in = `01 Duong, P. ABC, ,`               out = `01 Duong, P. ABC` ) ).

    TRY.
        out->write( |{ 'Input' WIDTH = 40 ALIGN = CENTER }{ 'Output' WIDTH = 40 ALIGN = CENTER }| ).
        LOOP AT cases INTO DATA(case).
          lv_address = case-in.
          lv_clean_address = zcl_core_util=>clean_address( i_address = lv_address ).
          out->write( |{ lv_address WIDTH = 40 ALIGN = LEFT }{ lv_clean_address WIDTH = 40 ALIGN = LEFT }| ).
          out->write( |{ '' WIDTH = 80 PAD = '-' }| ).
        ENDLOOP.

      ##NO_HANDLER
      CATCH zcx_util_error.

    ENDTRY.
  ENDMETHOD.


  METHOD datetime.
    TRY.

        " demo nhiều pattern, với timezone HCM (UTC+7)
        out->write( |YYYY-MM-dd          => { zcl_core_util=>dt_format_tsl_to_str( i_pattern = 'YYYY-MM-dd'
                                                                                   i_tz      = 'UTC+7' ) }| ).

        out->write( |HH:mm:ss            => { zcl_core_util=>dt_format_tsl_to_str( i_pattern = 'HH:mm:ss'
                                                                                   i_tz      = 'UTC+7' ) }| ).

        out->write(
            |YYYY-MM-dd HH:mm:ss.SSS => { zcl_core_util=>dt_format_tsl_to_str( i_pattern = 'YYYY-MM-dd HH:mm:ss.SSS'
                                                                               i_tz      = 'UTC+7' ) }| ).

        out->write( |YYYY-MMM-ddTHH:mm:ss.sssuuun => { zcl_core_util=>dt_format_tsl_to_str(
                                                           i_pattern = 'YYYY-MMM-ddTHH:mm:ss.SSSUUUN'
                                                           i_tz      = 'UTC+7' ) }| ).

        out->write( |dd/MM/YYYY HH:mm:ss => { zcl_core_util=>dt_format_tsl_to_str( i_pattern = 'dd/MM/YYYY HH:mm:ss'
                                                                                   i_tz      = 'UTC+7' ) }| ).
        out->write( |YYYY-MM-ddTHH:mm:ss => { zcl_core_util=>dt_format_tsl_to_str( i_pattern = 'YYYY-MM-ddTHH:mm:ss'
                                                                                   i_tz      = 'UTC+7' ) }| ).
      ##NO_HANDLER
      CATCH zcx_util_error.

    ENDTRY.
  ENDMETHOD.
ENDCLASS.
