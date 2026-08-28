CLASS zcl_core_util DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.

    CONSTANTS gv_def_tz TYPE zif_util_datetime=>ty_tz VALUE 'UTC'.
    CONSTANTS: BEGIN OF default_version,
                 datetime TYPE string VALUE 'V1',
                 amount   TYPE string VALUE 'V1',
                 convert  TYPE string VALUE 'V1',
                 quantity TYPE string VALUE 'V1',
               END OF default_version.
*=============== DATE TIME ===============
    CLASS-METHODS dt_to_utc
      IMPORTING i_tsl     TYPE timestampl OPTIONAL
                i_tz      TYPE zif_util_datetime=>ty_tz DEFAULT gv_def_tz
                i_version TYPE string                   DEFAULT default_version-datetime
      RETURNING VALUE(r)  TYPE timestampl
      RAISING   zcx_util_error.

    CLASS-METHODS dt_format_tsl_to_str
      IMPORTING i_tsl     TYPE timestampl OPTIONAL
                i_pattern TYPE string DEFAULT 'YYYY-MM-dd'
                i_tz      TYPE zif_util_datetime=>ty_tz DEFAULT gv_def_tz
                i_version TYPE string                   DEFAULT default_version-datetime
      RETURNING VALUE(r)  TYPE string
      RAISING   zcx_util_error.

    CLASS-METHODS get_last_day_of_month
      IMPORTING i_day_in  TYPE datum OPTIONAL
                i_version TYPE string                   DEFAULT default_version-datetime
      RETURNING VALUE(r)  TYPE datum
      RAISING   zcx_util_error.

    CLASS-METHODS get_time_epoch
      IMPORTING i_milisecond TYPE abap_bool DEFAULT abap_false
                i_version    TYPE string                   DEFAULT default_version-datetime
      RETURNING VALUE(r)     TYPE zif_util_datetime=>char13
      RAISING   zcx_util_error.



*=============== AMOUNT ===============
    CLASS-METHODS amount_to_word
      IMPORTING iv_amount      TYPE zde_amount
                iv_currency    TYPE waers
                iv_rate        TYPE i
                iv_langu       TYPE char03 OPTIONAL
                i_version      TYPE string                   DEFAULT default_version-amount
      RETURNING VALUE(rv_text) TYPE string
      RAISING   zcx_util_error.
    CLASS-METHODS amount_format
      IMPORTING
                iv_amount              TYPE zif_util_amount=>ty_dec2
                iv_currency            TYPE waers
                iv_is_negative_bracket TYPE abap_bool DEFAULT abap_false
                i_version              TYPE string                   DEFAULT default_version-amount
      RETURNING VALUE(rv_text)         TYPE string
      RAISING   zcx_util_error.
*=============== QUANTITY ===============

    CLASS-METHODS quantity_format
      IMPORTING
                iv_quantity            TYPE menge_d
                iv_unit                TYPE meins
                iv_is_negative_bracket TYPE abap_bool DEFAULT abap_false
                i_version              TYPE string                   DEFAULT default_version-quantity
      RETURNING VALUE(rv_text)         TYPE string
      RAISING   zcx_util_error.
*=============== quantity ===============

    CLASS-METHODS number_format
      IMPORTING
                iv_number              TYPE zif_util_quantity=>ty_dec10
                iv_unit                TYPE meins
                iv_is_negative_bracket TYPE abap_bool DEFAULT abap_false
                i_version              TYPE string                   DEFAULT default_version-quantity
      RETURNING VALUE(rv_text)         TYPE string
      RAISING   zcx_util_error.
*=============== CONVERT ===============
    CLASS-METHODS clean_address
      IMPORTING i_address      TYPE string
                i_version      TYPE string                   DEFAULT default_version-convert
      RETURNING VALUE(rv_text) TYPE string
      RAISING   zcx_util_error.

    CLASS-METHODS abap2xml
      IMPORTING ia_abap            TYPE any
                i_version          TYPE string                   DEFAULT default_version-convert
      RETURNING VALUE(rv_xml_data) TYPE zif_util_convert=>xml
      RAISING   zcx_util_error.

    CLASS-METHODS abap2xml_xstring
      IMPORTING ia_abap            TYPE any
                i_version          TYPE string                   DEFAULT default_version-convert
      RETURNING VALUE(rv_xml_data) TYPE xstring
      RAISING   zcx_util_error.

    CLASS-METHODS abaptype2xml
      IMPORTING
                i_tabtype_name TYPE string                "Tên table type, ví dụ: 'ZTT_BP'
                i_rows         TYPE i      DEFAULT 0      "Số dòng giả để fill
                i_fill_dummy   TYPE abap_bool DEFAULT abap_false
                i_version      TYPE string                   DEFAULT default_version-convert
      RETURNING VALUE(r_xml)   TYPE string
      RAISING   zcx_util_error.

*============================================================
*    " Tuỳ chọn: set default version theo component (DT/AMT/...)
    CLASS-METHODS set_default_version
      IMPORTING i_component TYPE string
                i_version   TYPE string
      RAISING   zcx_util_error.

protected section.
  PRIVATE SECTION.
    TYPES: ty_class_name TYPE c LENGTH 30.
    " ===== Component keys =====
    CONSTANTS c_comp_dt  TYPE string VALUE 'DT'.
    CONSTANTS c_comp_amt TYPE string VALUE 'AMT'.
    CONSTANTS c_comp_quant TYPE string VALUE 'QUA'.
    CONSTANTS c_comp_cvt TYPE string VALUE 'CVT'.
    CONSTANTS:
      BEGIN OF c_component,
        datetime TYPE string VALUE 'DATETIME',
        amount   TYPE string VALUE 'AMOUNT',
        quantity TYPE string VALUE 'QUANTITY',
        convert  TYPE string VALUE 'CONVERT',
      END OF c_component.

    " ===== Default versions (không phá vỡ: để V1) =====
    CLASS-DATA gv_def_dt_version  TYPE string VALUE default_version-datetime.
    CLASS-DATA gv_def_amt_version TYPE string VALUE default_version-amount.
    CLASS-DATA gv_def_cvt_version TYPE string VALUE default_version-convert.
    CLASS-DATA gv_def_qua_version TYPE string VALUE default_version-quantity.

    " ===== Caches =====
    CLASS-DATA go_dt_v1 TYPE REF TO zif_util_datetime.
    CLASS-DATA go_amt_v1 TYPE REF TO zif_util_amount.
    CLASS-DATA go_cvt_v1 TYPE REF TO zif_util_convert.
    CLASS-DATA go_qua_v1 TYPE REF TO zif_util_quantity.

    " ===== Registry: map component+version → class name (no DDIC) =====
    CLASS-METHODS get_classname
      IMPORTING i_component     TYPE string
                i_version       TYPE string
      RETURNING VALUE(rv_class) TYPE ty_class_name
      RAISING   zcx_util_error.

    " ===== Factories per component (dynamic create + cache) =====
    CLASS-METHODS get_dt_svc
      IMPORTING i_version TYPE string
      RETURNING VALUE(ro) LIKE go_dt_v1
      RAISING   zcx_util_error.

    CLASS-METHODS get_amt_svc
      IMPORTING i_version TYPE string
      RETURNING VALUE(ro) LIKE go_amt_v1
      RAISING   zcx_util_error.

    CLASS-METHODS get_quant_svc
      IMPORTING i_version TYPE string
      RETURNING VALUE(ro) LIKE go_qua_v1
      RAISING   zcx_util_error.

    CLASS-METHODS get_cvt_svc
      IMPORTING i_version TYPE string
      RETURNING VALUE(ro) LIKE go_cvt_v1
      RAISING   zcx_util_error.


ENDCLASS.



CLASS ZCL_CORE_UTIL IMPLEMENTATION.


  METHOD get_classname.

    "Sau này sẽ tạo table quản lý cho các class này

    DATA(lv_ver) = to_upper( i_version ).
    " Dùng default nếu caller không truyền version
    IF lv_ver IS INITIAL.
      lv_ver = SWITCH #( i_component
                         WHEN c_comp_dt  THEN gv_def_dt_version
                         WHEN c_comp_amt THEN gv_def_amt_version
                         WHEN c_comp_cvt THEN gv_def_cvt_version
                         WHEN c_comp_quant THEN gv_def_qua_version
                         ELSE                 '' ).
      lv_ver = SWITCH #( i_component
                         WHEN c_component-datetime THEN gv_def_dt_version
                         WHEN c_component-amount   THEN gv_def_amt_version
                         WHEN c_component-convert  THEN gv_def_cvt_version
                         WHEN c_component-quantity THEN gv_def_qua_version
                         ELSE                           '' ).
    ENDIF.

    CASE i_component.
      WHEN c_component-datetime.
        CASE lv_ver.
          WHEN 'V1'. rv_class = 'ZCL_UTIL_DATETIME'.
          WHEN 'V2'.
            rv_class = 'ZCL_UTIL_DATETIME_V2'.
          WHEN OTHERS.
            rv_class = 'ZCL_UTIL_DATETIME'. " fallback an toàn
        ENDCASE.

      WHEN c_component-amount.
        CASE lv_ver.
          WHEN 'V1'. rv_class = 'ZCL_UTIL_AMOUNT'.
          WHEN 'V2'.
            rv_class = 'ZCL_UTIL_AMOUNT_V2'.  " nếu sau này có
          WHEN OTHERS.
            rv_class = 'ZCL_UTIL_AMOUNT'.
        ENDCASE.
      WHEN c_component-convert.
        CASE lv_ver.
          WHEN 'V1'. rv_class = 'ZCL_UTIL_CONVERT'.
        ENDCASE.
      WHEN c_component-quantity.
        CASE lv_ver.
          WHEN 'V1'. rv_class = 'ZCL_UTIL_QUANTITY'.
        ENDCASE.
      WHEN OTHERS.
        RAISE EXCEPTION NEW zcx_util_error( ).
    ENDCASE.
  ENDMETHOD.


  METHOD get_dt_svc.
    DATA(lv_classname) = get_classname(
      EXPORTING
        i_component = c_component-datetime
        i_version   = i_version
    ).
*    CATCH zcx_util_error.
    DATA lo TYPE REF TO object.
    CREATE OBJECT lo TYPE (lv_classname).
    go_dt_v1 ?= lo.
    ro = go_dt_v1.
  ENDMETHOD.


  METHOD amount_format.

    rv_text = get_amt_svc( i_version )->format_currency(
                                       iv_amount              = iv_amount
                                       iv_currency            = iv_currency
                                       iv_is_negative_bracket = iv_is_negative_bracket
                                     ).
  ENDMETHOD.


  METHOD abap2xml.
    rv_xml_data = get_cvt_svc( i_version )->abap2xml( ia_abap = ia_abap ).
  ENDMETHOD.


  METHOD quantity_format.
    rv_text = get_quant_svc( i_version )->format_quantity(
                                         iv_quantity            = iv_quantity
                                         iv_unit                = iv_unit
                                         iv_is_negative_bracket = iv_is_negative_bracket
                                       ).
  ENDMETHOD.


  METHOD set_default_version.
    CASE i_component.
      WHEN c_comp_dt.
        IF i_version = 'V1' OR i_version = 'V2'.
          gv_def_dt_version = i_version.
        ELSE.
          RAISE EXCEPTION NEW zcx_util_error( ).
        ENDIF.
      WHEN c_comp_amt.
        IF i_version = 'V1' OR i_version = 'V2'.
          gv_def_amt_version = i_version.
        ELSE.
          RAISE EXCEPTION NEW zcx_util_error( ).
        ENDIF.
      WHEN c_comp_quant.
        IF i_version = 'V1' OR i_version = 'V2'.
          gv_def_qua_version = i_version.
        ELSE.
          RAISE EXCEPTION NEW zcx_util_error( ).
        ENDIF.
      WHEN OTHERS.
        RAISE EXCEPTION NEW zcx_util_error( ).
    ENDCASE.
  ENDMETHOD.


  METHOD dt_to_utc.
    r = get_dt_svc( i_version )->to_utc( i_tsl = i_tsl
                                         i_tz = i_tz ).
  ENDMETHOD.


  METHOD amount_to_word.

    rv_text = get_amt_svc( i_version )->to_word(
                                 iv_amount   = iv_amount
                                 iv_currency = iv_currency
                                 iv_rate     = iv_rate
                                 iv_langu    = iv_langu
                               ).
  ENDMETHOD.


  METHOD get_time_epoch.
    r = get_dt_svc( i_version )->get_time_epoch( i_milisecond ).
  ENDMETHOD.


  METHOD get_quant_svc.
    DATA(lv_classname) = get_classname(
         EXPORTING
           i_component = c_component-quantity
           i_version   = i_version
       ).
*    CATCH zcx_util_error.
    DATA lo TYPE REF TO object.
    CREATE OBJECT lo TYPE (lv_classname).

    "Cast class to interface
    go_qua_v1 ?= lo.
    ro = go_qua_v1.
  ENDMETHOD.


  METHOD get_amt_svc.
    DATA(lv_classname) = get_classname(
      EXPORTING
        i_component = c_component-amount
        i_version   = i_version
    ).
*    CATCH zcx_util_error.
    DATA lo TYPE REF TO object.
    CREATE OBJECT lo TYPE (lv_classname).

    "Cast class to interface
    go_amt_v1 ?= lo.
    ro = go_amt_v1.
  ENDMETHOD.


  METHOD clean_address.
    rv_text = get_cvt_svc( i_version )->clean_address( i_address = i_address ).
  ENDMETHOD.


  METHOD get_cvt_svc.
    DATA(lv_classname) = get_classname(
      EXPORTING
        i_component = c_component-convert
        i_version   = i_version
    ).
*    CATCH zcx_util_error.
    DATA lo TYPE REF TO object.
    CREATE OBJECT lo TYPE (lv_classname).

    "Cast class to interface
    go_cvt_v1 ?= lo.
    ro = go_cvt_v1.
  ENDMETHOD.


  METHOD abap2xml_xstring.
    rv_xml_data = get_cvt_svc( i_version )->abap2xml_xstring( ia_abap = ia_abap ).
  ENDMETHOD.


  METHOD abaptype2xml.
    r_xml = get_cvt_svc( i_version )->abaptype2xml( i_tabtype_name = i_tabtype_name
                                                    i_rows         = i_rows
                                                    i_fill_dummy   = i_fill_dummy ).

  ENDMETHOD.


  METHOD get_last_day_of_month.
    r = get_dt_svc( i_version )->get_last_day_of_months( day_in = i_day_in ).
  ENDMETHOD.


  METHOD number_format.
    rv_text = get_quant_svc( i_version )->format_number(
                                         iv_number            = iv_number
                                         iv_unit                = iv_unit
                                         iv_is_negative_bracket = iv_is_negative_bracket
                                       ).
  ENDMETHOD.


  METHOD dt_format_tsl_to_str.
    r = get_dt_svc( i_version )->format_tsl_to_str( i_tsl     = i_tsl
                                         i_pattern = i_pattern
                                         i_tz      = i_tz ).
  ENDMETHOD.
ENDCLASS.
