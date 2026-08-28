CLASS zcl_format_utilities DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES: ty_char1 TYPE c LENGTH 1,
           ty_char2 TYPE c LENGTH 2,
           ty_char3 TYPE c LENGTH 3.
    TYPES: BEGIN OF ty_date,
             year  TYPE c LENGTH 4,
             month TYPE c LENGTH 2,
             date  TYPE c LENGTH 2,
           END OF ty_date.

    CLASS-METHODS get_longdatetxt
      IMPORTING
        i_date           TYPE datum
      RETURNING
        VALUE(r_datetxt) TYPE string.

    CLASS-METHODS format_date
      IMPORTING
        i_date        TYPE datum
        i_split       TYPE ty_char1 OPTIONAL
      RETURNING
        VALUE(r_date) TYPE string.

    CLASS-METHODS format_time
      IMPORTING
        i_time          TYPE string
      RETURNING
        VALUE(r_string) TYPE string.

    CLASS-METHODS concatmultifields
      IMPORTING
        i_fields        TYPE string
        i_split         TYPE ty_char3 DEFAULT ' - '
      RETURNING
        VALUE(r_string) TYPE string.

    CLASS-METHODS concatmultifields2
      IMPORTING
        it_data         TYPE string_table
        i_split         TYPE ty_char3 DEFAULT ' - '
      RETURNING
        VALUE(r_string) TYPE string.

    CLASS-METHODS clean_address
      IMPORTING
        i_address       TYPE string
      RETURNING
        VALUE(r_string) TYPE string.

    CLASS-METHODS abap2xml
      IMPORTING ia_abap       TYPE any
      RETURNING VALUE(rv_xml) TYPE string.

    CLASS-METHODS amount2words
      IMPORTING iv_amount      TYPE zde_amount
                iv_currency    TYPE waers
                iv_rate        TYPE i
                iv_langu       TYPE char03 OPTIONAL
      RETURNING VALUE(rv_text) TYPE string
      RAISING   zcx_util_error.

    CLASS-METHODS get_systdatetime
      RETURNING
        VALUE(r_string) TYPE string.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_FORMAT_UTILITIES IMPLEMENTATION.


  METHOD get_longdatetxt.
    DATA: ls_date TYPE ty_date.

    ls_date = i_date.
    r_datetxt = |Ngày { ls_date-date } tháng { ls_date-month } Năm { ls_date-year }|.
  ENDMETHOD.


  METHOD format_date.
    DATA: ls_date  TYPE ty_date,
          lv_split TYPE c LENGTH 1.

    CHECK i_date IS NOT INITIAL.
    lv_split = COND #( WHEN i_split IS NOT SUPPLIED
                       THEN '/'
                       ELSE i_split ).

    ls_date = i_date.
    CONCATENATE ls_date-date
                ls_date-month
                ls_date-year
           INTO r_date SEPARATED BY lv_split.
  ENDMETHOD.


  METHOD format_time.
    DATA: BEGIN OF ls_time,
            hour TYPE ty_char2,
            min  TYPE ty_char2,
            sec  TYPE ty_char2,
          END OF ls_time.

    ls_time = i_time.

    CONCATENATE ls_time-hour
                ls_time-min
                ls_time-sec
           INTO r_string
        SEPARATED BY ':'.
  ENDMETHOD.


  METHOD concatmultifields.
* Usage: Pass Fields into i_fields and separate by comma(,)
    DATA: l_comma TYPE string VALUE ','.
    DATA: lt_parts TYPE string_table,
          lv_part  TYPE string.

    "--- Split input string by separator ---
    SPLIT i_fields AT l_comma INTO TABLE lt_parts.

    "--- Concatenate parts with '-' ---
    IF i_split = space.
      LOOP AT lt_parts INTO lv_part WHERE table_line IS NOT INITIAL.
        CONDENSE lv_part.
        IF r_string IS INITIAL.
          r_string = lv_part.
        ELSE.
          CONCATENATE r_string
                      lv_part
                 INTO r_string
            SEPARATED BY space.
        ENDIF.
      ENDLOOP.
    ELSE.
      LOOP AT lt_parts INTO lv_part WHERE table_line IS NOT INITIAL.
        CONDENSE lv_part.
        IF r_string IS INITIAL.
          r_string = lv_part.
        ELSE.
          CONCATENATE r_string
                      lv_part
                 INTO r_string
            SEPARATED BY i_split.
        ENDIF.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.


  METHOD concatmultifields2.
* Usage: Pass data into String table and separate by comma(,)
    DATA: lv_part  TYPE string.

    "--- Concatenate parts with '-' ---
    IF i_split = space.
      LOOP AT it_data INTO lv_part WHERE table_line IS NOT INITIAL.
        CONDENSE lv_part.
        IF r_string IS INITIAL.
          r_string = lv_part.
        ELSE.
          CONCATENATE r_string
                      lv_part
                 INTO r_string
            SEPARATED BY space.
        ENDIF.
      ENDLOOP.
    ELSE.
      LOOP AT it_data INTO lv_part WHERE table_line IS NOT INITIAL.
        CONDENSE lv_part.
        IF r_string IS INITIAL.
          r_string = lv_part.
        ELSE.
          CONCATENATE r_string
                      lv_part
                 INTO r_string
            SEPARATED BY i_split.
        ENDIF.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.


  METHOD clean_address.
    DATA: lv_address TYPE string.

    lv_address = i_address.

    CONDENSE lv_address. ", 123, 12312 , , P.ABC ,
    " 1) Xoá dấu phẩy/space ở đầu và cuối
    REPLACE ALL OCCURRENCES OF PCRE `^[\s,]+|[\s,]+$` IN lv_address WITH ``.

    " 2) Nén mọi cụm phẩy (kèm space) liên tiếp thành đúng 1 phẩy
    REPLACE ALL OCCURRENCES OF PCRE `(\s*,\s*)+` IN lv_address WITH `, `.

    RETURN lv_address.
  ENDMETHOD.


  METHOD abap2xml.
    RETURN NEW zcl_format_transformer( )->zif_xml_converter~abap2xml( ia_abap ).
  ENDMETHOD.


  METHOD amount2words.
    RETURN NEW zcl_amount_reader( )->zif_amount_reader~amount_to_word(
                                    iv_amount   = iv_amount
                                    iv_currency = iv_currency
                                    iv_rate     = iv_rate
                                    iv_langu    = iv_langu
                                  ).
  ENDMETHOD.


  METHOD get_systdatetime.
    DATA(lv_systtime) = xco_cp=>sy->time(
                          xco_cp_time=>time_zone->user
                           )->as( xco_cp_time=>format->abap )->value.

    DATA(lv_date) = zcl_format_utilities=>format_date(
                      i_date  = cl_abap_context_info=>get_system_date( )
*                      i_split = '-'
                    ).

    DATA(lv_time) = zcl_format_utilities=>format_time(
                 CONV #( lv_systtime ) ).


    RETURN |{ lv_date } - { lv_time }|.
  ENDMETHOD.
ENDCLASS.
