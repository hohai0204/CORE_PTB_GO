INTERFACE zif_util_datetime
  PUBLIC .
  TYPES: ty_tz TYPE timezone. "sy-zonlo.
  types char13 type c length 13.
  METHODS to_utc
    IMPORTING i_tsl         TYPE timestampl
              i_tz          TYPE ty_tz
    RETURNING VALUE(rv_utc) TYPE timestampl
    RAISING   zcx_util_error.
  METHODS format_tsl_to_str
    IMPORTING i_tsl     TYPE timestampl
              i_pattern TYPE string
              i_tz      TYPE ty_tz
    RETURNING VALUE(r)  TYPE string
    RAISING   zcx_util_error.
  METHODS time_to_secs
    IMPORTING i_time    TYPE t
    RETURNING VALUE(rv) TYPE i
    RAISING   zcx_util_error.

  METHODS get_last_day_of_months
    IMPORTING day_in                   TYPE datum
    RETURNING VALUE(last_day_of_month) TYPE datum
    RAISING   zcx_util_error.

  METHODS get_time_epoch
    IMPORTING i_milisecond   TYPE abap_bool default abap_false
    RETURNING VALUE(r_timeunix) TYPE char13
    RAISING   zcx_util_error.
ENDINTERFACE.
