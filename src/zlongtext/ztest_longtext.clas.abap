CLASS ztest_longtext DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZTEST_LONGTEXT IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA: lo_api       TYPE REF TO zcl_get_long_text.
    TRY.
        lo_api = NEW #( ).
      CATCH   zcx_core_api_error.
        RETURN.
    ENDTRY.
    DATA: lt_longtext TYPE zcl_get_long_text=>tt_longtext_res.
    DATA: lt_longtext_out TYPE zcl_get_long_text=>tt_longtext_res.

    lo_api->get_longtext_product( EXPORTING productid = '20000000010'
                                  IMPORTING result    = lt_longtext ).

    lt_longtext_out = lt_longtext.

    CLEAR lt_longtext.

    lo_api->get_longtext_po_header( EXPORTING purchaseorder = '5100000003'
                                    IMPORTING result        = lt_longtext ).

    APPEND LINES OF lt_longtext TO lt_longtext_out.
    CLEAR lt_longtext.

    lo_api->get_longtext_po_items( EXPORTING purchaseorder     = '5100000009'
                                             purchaseorderitem = '10'
                                   IMPORTING result            = lt_longtext ).

    APPEND LINES OF lt_longtext TO lt_longtext_out.
    CLEAR lt_longtext.

    lo_api->get_longtext_pr_items( EXPORTING purchaserequisition     = '1200000000'
                                             purchaserequisitionitem = '10'
                                   IMPORTING result            = lt_longtext ).

    APPEND LINES OF lt_longtext TO lt_longtext_out.
    CLEAR lt_longtext.

    lo_api->get_longtext_so_header( EXPORTING salesorder = '2'
                                    IMPORTING result     = lt_longtext ).
    APPEND LINES OF lt_longtext TO lt_longtext_out.
    CLEAR lt_longtext.

    lo_api->get_longtext_so_items( EXPORTING salesorder     = '2'
                                             salesorderitem = '10'
                                   IMPORTING result         = lt_longtext ).
    APPEND LINES OF lt_longtext TO lt_longtext_out.
    CLEAR lt_longtext.

    lo_api->get_longtext_od_header( EXPORTING outbounddelivery = '80000000'
                                    IMPORTING result           = lt_longtext ).
    APPEND LINES OF lt_longtext TO lt_longtext_out.
    CLEAR lt_longtext.

    lo_api->get_longtext_od_items( EXPORTING outbounddelivery     = '80000000'
                                             outbounddeliveryitem = '10'
                                   IMPORTING result               = lt_longtext ).
    APPEND LINES OF lt_longtext TO lt_longtext_out.
    CLEAR lt_longtext.

    lo_api->get_longtext_billing_header( EXPORTING billingdocument = '90000000'
                                IMPORTING result           = lt_longtext ).
    APPEND LINES OF lt_longtext TO lt_longtext_out.
    CLEAR lt_longtext.

    lo_api->get_longtext_billing_items( EXPORTING billingdocument     = '90000000'
                                             billingdocumentitem = '10'
                                   IMPORTING result               = lt_longtext ).
    APPEND LINES OF lt_longtext TO lt_longtext_out.
    CLEAR lt_longtext.

    out->write( lt_longtext_out ).
  ENDMETHOD.
ENDCLASS.
