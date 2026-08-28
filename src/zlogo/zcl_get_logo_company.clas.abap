CLASS zcl_get_logo_company DEFINITION
 PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    METHODS get_logo
      IMPORTING
                iv_company TYPE ZDE_char4
      EXPORTING lv_logo    TYPE string.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_GET_LOGO_COMPANY IMPLEMENTATION.


METHOD get_logo.
  " Initialize output
  lv_logo = ''.

  " Read attachment for the company. Use INLINE DATA and a guard for no data to avoid unnecessary work.
  SELECT SINGLE attachment
    FROM ztb_import_logo
    WHERE companycode = @iv_company
    INTO @DATA(lv_raw).

  " If nothing found, return empty string immediately (avoids unnecessary processing).
  IF lv_raw IS INITIAL.
    RETURN.
  ENDIF.

  " Convert whatever DB column type into an xstring and encode to base64 in one step.
  DATA(lv_binary_xstring) = CONV xstring( lv_raw ).

  lv_logo = cl_web_http_utility=>encode_x_base64( unencoded = lv_binary_xstring ).

ENDMETHOD.
ENDCLASS.
