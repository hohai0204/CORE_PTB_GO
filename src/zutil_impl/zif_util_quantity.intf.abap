INTERFACE zif_util_quantity
  PUBLIC .
  TYPES: BEGIN OF ty_unit_config,
           meins          TYPE meins,
           decimal_places TYPE i,
           thousand_sep   TYPE c LENGTH 1,
           decimal_sep    TYPE c LENGTH 1,
         END OF ty_unit_config.
  TYPES: ty_dec2 TYPE p LENGTH 16 DECIMALS 2.
  TYPES: ty_dec10 TYPE p LENGTH 16 DECIMALS 10.
  METHODS
    format_quantity
      IMPORTING
                iv_quantity            TYPE menge_d
                iv_unit                TYPE meins
                iv_is_negative_bracket TYPE abap_bool
      RETURNING
                VALUE(rv_formatted)    TYPE string.
*      RAISING   zcx_util_error.

  METHODS
    format_number
      IMPORTING
                iv_number              TYPE ty_dec10
                iv_unit                TYPE meins
                iv_is_negative_bracket TYPE abap_bool
      RETURNING
                VALUE(rv_formatted)    TYPE string
      RAISING   zcx_util_error.

  METHODS get_unit_config
    IMPORTING
              iv_meins         TYPE meins
    RETURNING
              VALUE(rs_config) TYPE ty_unit_config
    RAISING   zcx_util_error.


  CLASS-METHODS format_dyn_quantity
    IMPORTING
      iv_quantity            TYPE menge_d
      iv_decimal_no          TYPE int4
      iv_is_negative_bracket TYPE abap_bool OPTIONAL
    RETURNING
      VALUE(rv_formatted)    TYPE string.
*    RAISING   zcx_util_error.
ENDINTERFACE.
