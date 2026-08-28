CLASS zcl_util_datetime DEFINITION PUBLIC FINAL CREATE PRIVATE GLOBAL FRIENDS zcl_core_util .

  PUBLIC SECTION.
    INTERFACES zif_util_datetime.

protected section.
  PRIVATE SECTION.

ENDCLASS.



CLASS ZCL_UTIL_DATETIME IMPLEMENTATION.


  METHOD zif_util_datetime~get_last_day_of_months.
    DATA: BEGIN OF date,
            j(4),
            m(2),
            t(2),
          END OF date.
    DATA: zahl TYPE i.
    date = day_in.
    IF date-m EQ '12'.
      zahl = date-j + 1.
      date-j = zahl.
      date-m = '01'.
    ELSE.
      date-m = date-m + 1.
    ENDIF.
    date-m = |{ date-m ALPHA = IN }|.
    date-t = '01'.
    last_day_of_month = date .
    last_day_of_month = last_day_of_month - 1.
  ENDMETHOD.


  METHOD zif_util_datetime~time_to_secs.
    rv = ( i_time(2) * 3600 )
       + ( i_time+2(2) * 60 )
       +   i_time+4(2).
  ENDMETHOD.


  METHOD zif_util_datetime~format_tsl_to_str.
    DATA: lv_utc_tsl     TYPE timestampl,
          lv_utc_tsl_str TYPE string.
    lv_utc_tsl = zif_util_datetime~to_utc(
        i_tsl = i_tsl
        i_tz   = i_tz
    ).
    lv_utc_tsl_str = lv_utc_tsl.

    DATA lv_all TYPE string.
    DATA lv_result TYPE string.
    "Chuẩn hóa input: bỏ dấu chấm, về 21 chữ số
    DATA(lv_norm) = replace( val = lv_utc_tsl_str sub = '.' with = '' occ = 0 ).
    lv_norm = |{ lv_norm WIDTH = 21 PAD = '0' ALIGN = RIGHT }|.

    "Cắt phần cơ bản
    DATA(lv_year)  = lv_norm(4).
    DATA(lv_month) = lv_norm+4(2).
    DATA(lv_day)   = lv_norm+6(2).
    DATA(lv_hour)  = lv_norm+8(2).
    DATA(lv_min)   = lv_norm+10(2).
    DATA(lv_sec)   = lv_norm+12(2).
    DATA(lv_ms)    = lv_norm+14(3).
    DATA(lv_us)    = lv_norm+17(3).
    DATA(lv_ns)    = lv_norm+20(1).

    TYPES ty_char3 TYPE c LENGTH 3.

    " 3) Tháng chữ
    DATA: lt_months TYPE STANDARD TABLE OF ty_char3 WITH DEFAULT KEY.
    lt_months = VALUE #(
        ( 'JAN' ) ( 'FEB' ) ( 'MAR' ) ( 'APR' ) ( 'MAY' ) ( 'JUN' )
        ( 'JUL' ) ( 'AUG' ) ( 'SEP' ) ( 'OCT' ) ( 'NOV' ) ( 'DEC' )
    ).
    DATA lv_mon_txt TYPE ty_char3.
    DATA(lv_mon_idx) = lv_month.
    IF lv_mon_idx >= 1 AND lv_mon_idx <= 12.
      READ TABLE lt_months INDEX lv_mon_idx INTO lv_mon_txt.
    ENDIF.

    TYPES: BEGIN OF ty_tok,
             token TYPE string,
             value TYPE string,
             len   TYPE i,
           END OF ty_tok.
    DATA lt_tokens TYPE STANDARD TABLE OF ty_tok WITH EMPTY KEY.

    lt_tokens = VALUE #(
      ( token = 'YYYY' value = lv_year     len = 4 )
      ( token = 'MMM'  value = lv_mon_txt  len = 3 )
      ( token = 'SSS'  value = lv_ms       len = 3 )
      ( token = 'UUU'  value = lv_us       len = 3 )
      ( token = 'MM'   value = lv_month    len = 2 )
      ( token = 'dd'   value = lv_day      len = 2 )
      ( token = 'HH'   value = lv_hour     len = 2 )
      ( token = 'mm'   value = lv_min      len = 2 )
      ( token = 'ss'   value = lv_sec      len = 2 )
      ( token = 'N'    value = lv_ns       len = 1 )
    ).
    SORT lt_tokens BY len DESCENDING token ASCENDING.

    " Làm việc với pattern, thay từ dài -> ngắn để tránh ghi đè
    DATA(lenp) = strlen( i_pattern ).
    DATA(i)   = 0.
    lv_result   = ``.


    WHILE i < lenp.
      DATA(rem) = i_pattern+i.
      DATA(matched) = abap_false.

      LOOP AT lt_tokens INTO DATA(ls_tok).
        IF strlen( rem ) >= ls_tok-len AND rem(ls_tok-len) = ls_tok-token.
          lv_result &&= ls_tok-value.
          i += ls_tok-len.
          matched = abap_true.
          EXIT.
        ENDIF.
      ENDLOOP.

      IF matched = abap_false.
        " Không khớp token nào → giữ literal
        lv_result &&= rem(1).
        i += 1.
      ENDIF.
    ENDWHILE.

    RETURN lv_result.
  ENDMETHOD.


  METHOD zif_util_datetime~get_time_epoch.
    RETURN lcl_epoch=>get_time( i_milisecond ).
  ENDMETHOD.


  METHOD zif_util_datetime~to_utc.
    DATA: lv_all                TYPE string,
          lv_date               TYPE d,
          lv_time               TYPE t,
          lv_datetime           TYPE string,
          lv_datetime_converted TYPE string,
          lv_frac               TYPE string,
          lv_tsl                TYPE timestampl,
          lv_utc_ts             TYPE timestamp.

    lv_tsl = i_tsl.

    IF lv_tsl IS INITIAL.
      GET TIME STAMP FIELD lv_tsl.
    ENDIF.

    lv_all = lv_tsl.
    SPLIT lv_all AT '.' INTO lv_datetime lv_frac.
    lv_datetime = |{ lv_datetime WIDTH = 14 PAD = '0' ALIGN = RIGHT }|. " YYYYMMDDhhmmss
    lv_frac = |{ lv_frac WIDTH = 7 PAD = '0' ALIGN = RIGHT }|. " mmmuuun

    TRY.
        CONVERT TIME STAMP lv_tsl TIME ZONE i_tz INTO DATE lv_date TIME lv_time.
        lv_datetime_converted = |{ lv_date }{ lv_time }|.
        DATA(lv_utc_str) = |{ lv_datetime_converted WIDTH = 14 PAD = '0' ALIGN = RIGHT }.{ lv_frac }|.
        rv_utc = CONV #( lv_utc_str ).
      CATCH cx_root.
        " Trường hợp timezone không tồn tại
        RAISE EXCEPTION NEW zcx_util_error( ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
