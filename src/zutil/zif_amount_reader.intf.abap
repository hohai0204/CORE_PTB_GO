INTERFACE zif_amount_reader
  PUBLIC.
  TYPES:
    ty_numc15  TYPE n LENGTH 15,
    ty_numc1   TYPE n LENGTH 1,
    ty_numc2   TYPE n LENGTH 2,
    ty_numc3   TYPE n LENGTH 3,
    ty_numc20  TYPE n LENGTH 20,
    ty_char1   TYPE c LENGTH 1,
    ty_text255 TYPE zde_text255
    .

  METHODS read_raw IMPORTING lv_number TYPE zde_amount
                   CHANGING  lv_word   TYPE string.

  METHODS spell_amount IMPORTING iv_amount      TYPE zde_amount
                                 iv_currency    TYPE waers
                       RETURNING VALUE(rv_text) TYPE string.

  METHODS read_raw_number_usd IMPORTING iv_amount      TYPE zde_amount
                                        iv_currency    TYPE waers
                              RETURNING VALUE(rv_text) TYPE string.

  METHODS read_raw_usd IMPORTING lv_number TYPE ty_numc15
                       CHANGING  lv_word   TYPE string.

  METHODS amount_to_word
    IMPORTING iv_amount      TYPE zde_amount
              iv_currency    TYPE waers
              iv_rate        TYPE i
              iv_langu       TYPE char03 OPTIONAL
    RETURNING VALUE(rv_text) TYPE string
    RAISING   zcx_util_error.

  METHODS convert_number_to_words IMPORTING iv_number      TYPE i
                                  RETURNING VALUE(rv_text) TYPE string.

  METHODS convert_number_to_hundreds IMPORTING iv_number      TYPE i
                                     RETURNING VALUE(rv_text) TYPE string.

  METHODS convert_tens_and_units IMPORTING iv_number      TYPE i
                                 RETURNING VALUE(rv_text) TYPE string.

  METHODS read_raw_one_number IMPORTING amount1    TYPE ty_numc1
                              CHANGING  e_in_words TYPE string.

  METHODS read_raw_two_number IMPORTING amount2    TYPE ty_numc2
                                        read_tp    TYPE ty_char1
                              CHANGING  e_in_words TYPE string.

  METHODS read_raw_three_number IMPORTING amount3    TYPE ty_numc3
                                CHANGING  e_in_words TYPE string.

  METHODS read_raw_n_number IMPORTING amountn    TYPE ty_numc20
                            CHANGING  e_in_words TYPE string.
ENDINTERFACE.
