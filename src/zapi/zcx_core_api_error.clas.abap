CLASS zcx_core_api_error DEFINITION
  PUBLIC
  INHERITING FROM cx_static_check
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_t100_dyn_msg .
    INTERFACES if_t100_message .

    CONSTANTS:
      BEGIN OF destination_null,
        msgid TYPE symsgid VALUE 'ZMESS_CORE_API',
        msgno TYPE symsgno VALUE '001',
        attr1 TYPE scx_attrname VALUE '',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF destination_null,
      BEGIN OF http_client_error,
        msgid TYPE symsgid VALUE 'ZMESS_CORE_API',
        msgno TYPE symsgno VALUE '002',
        attr1 TYPE scx_attrname VALUE '',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF http_client_error,
*      BEGIN OF flatx,
*        msgid TYPE symsgid VALUE 'ZMESS_FLATX_SO',
*        msgno TYPE symsgno VALUE '001',
*        attr1 TYPE scx_attrname VALUE 'test',
*        attr2 TYPE scx_attrname VALUE '',
*        attr3 TYPE scx_attrname VALUE '',
*        attr4 TYPE scx_attrname VALUE '',
*      END OF flatx,
      BEGIN OF business_error,
      msgid TYPE symsgid VALUE '/IWBEP/CM_MGW_RT',
      msgno TYPE symsgno VALUE '022',
      attr1 TYPE scx_attrname VALUE 'MESSAGE',
      attr2 TYPE scx_attrname VALUE '',
      attr3 TYPE scx_attrname VALUE '',
      attr4 TYPE scx_attrname VALUE '',
      END OF business_error
    .



    METHODS constructor
      IMPORTING
        !textid   LIKE if_t100_message=>t100key OPTIONAL
        !previous LIKE previous OPTIONAL
        !MESSAGE type BAPI_MSG optional
      .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCX_CORE_API_ERROR IMPLEMENTATION.


METHOD constructor ##ADT_SUPPRESS_GENERATION.

  CALL METHOD super->constructor
    EXPORTING
      previous = previous.

  CLEAR me->textid.

  IF textid IS INITIAL.
    if_t100_message~t100key = if_t100_message=>default_textid.
  ELSE.
    if_t100_message~t100key = textid.
  ENDIF.

ENDMETHOD.
ENDCLASS.
