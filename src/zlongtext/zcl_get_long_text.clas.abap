CLASS zcl_get_long_text DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .
  PUBLIC SECTION.

    TYPES:
        ty_http_status TYPE if_web_http_response=>http_status.

    TYPES: BEGIN OF ty_longtext_res,
             objectid       TYPE string,
             objectitem     TYPE string,
             textobjecttype TYPE zde_tdobject,
             tdid           TYPE zde_tdid,
             language       TYPE sylangu,
             longtext       TYPE string,
           END OF ty_longtext_res.

    TYPES: tt_longtext_res TYPE STANDARD TABLE OF ty_longtext_res WITH EMPTY KEY.

    TYPES: BEGIN OF ty_inspect_meth_ver,
             inspectionmethodplant   TYPE i_inspectionmethodversion-inspectionmethodplant,
             inspectionmethod        TYPE i_inspectionmethodversion-inspectionmethod,
             inspectionmethodversion TYPE i_inspectionmethodversion-inspectionmethodversion,
             language                TYPE string,
             inspectionmethodtext    TYPE string,
             inspmethodhaslongtext   TYPE abap_boolean,
           END OF ty_inspect_meth_ver,
           tt_inspect_meth_ver TYPE STANDARD TABLE OF ty_inspect_meth_ver WITH EMPTY KEY.

    TYPES: BEGIN OF ty_inspect_catalog,
             selectedcodesetplant       TYPE I_InspectionCharacteristic-selectedcodesetplant,
             selectedcodeset            TYPE I_InspectionCharacteristic-selectedcodeset,
             language                   TYPE string,
             selectedcodesettext        TYPE string,
             selectedcodesethaslongtext TYPE abap_boolean,
           END OF ty_inspect_catalog,
           tt_inspect_catalog TYPE STANDARD TABLE OF ty_inspect_catalog WITH EMPTY KEY.

    METHODS constructor
      RAISING zcx_core_api_error.

    METHODS get_longtext_product
      IMPORTING productid TYPE matnr
      EXPORTING !result   TYPE tt_longtext_res.

    METHODS get_longtext_po_header
      IMPORTING purchaseorder TYPE i_purchaseorderapi01-purchaseorder
      EXPORTING !result       TYPE tt_longtext_res.

    METHODS get_longtext_po_items
      IMPORTING purchaseorder     TYPE i_purchaseorderapi01-purchaseorder
                purchaseorderitem TYPE i_purchaseorderitemapi01-purchaseorderitem
      EXPORTING !result           TYPE tt_longtext_res.

    METHODS get_longtext_pr_items
      IMPORTING purchaserequisition     TYPE i_purchaserequisitionitemapi01-purchaserequisition
                purchaserequisitionitem TYPE i_purchaserequisitionitemapi01-purchaserequisitionitem
      EXPORTING !result                 TYPE tt_longtext_res.

    METHODS get_longtext_so_header
      IMPORTING salesorder TYPE i_salesorder-salesorder
      EXPORTING !result    TYPE tt_longtext_res.

    METHODS get_longtext_so_items
      IMPORTING salesorder     TYPE i_salesorder-salesorder
                salesorderitem TYPE i_salesorderitem-salesorderitem
      EXPORTING !result        TYPE tt_longtext_res.

    METHODS get_longtext_od_header
      IMPORTING outbounddelivery TYPE i_outbounddeliverytp-outbounddelivery
      EXPORTING !result          TYPE tt_longtext_res.

    METHODS get_longtext_od_items
      IMPORTING outbounddelivery     TYPE i_outbounddeliverytp-outbounddelivery
                outbounddeliveryitem TYPE i_outbounddeliveryitemtp-outbounddeliveryitem
      EXPORTING !result              TYPE tt_longtext_res.

    METHODS get_longtext_billing_header
      IMPORTING billingdocument TYPE i_billingdocument-billingdocument
      EXPORTING !result         TYPE tt_longtext_res.

    METHODS get_longtext_billing_items
      IMPORTING billingdocument     TYPE i_billingdocument-billingdocument
                billingdocumentitem TYPE i_billingdocumentitem-billingdocumentitem
      EXPORTING !result             TYPE tt_longtext_res.

    METHODS get_inspection_method_text
      EXPORTING e_response    TYPE tt_inspect_meth_ver
                e_http_status TYPE ty_http_status
      RAISING   zcx_core_api_error.

    METHODS get_inspection_catalog_text
      EXPORTING e_response    TYPE tt_inspect_catalog
                e_http_status TYPE ty_http_status
      RAISING   zcx_core_api_error.

    METHODS get_inspection_method_text_d
      IMPORTING i_inspectionmethodplant   TYPE i_inspectionmethodversion-inspectionmethodplant
                i_inspectionmethod        TYPE i_inspectionmethodversion-inspectionmethod
                i_inspectionmethodversion TYPE i_inspectionmethodversion-inspectionmethodversion
      EXPORTING e_response                TYPE ty_inspect_meth_ver
                e_http_status             TYPE ty_http_status
      RAISING   zcx_core_api_error.

  PROTECTED SECTION.
  PRIVATE SECTION.
    CONSTANTS:

      BEGIN OF gc_s4hc,
        srv_name TYPE zif_api=>ty_service_name VALUE 'S4HC',
      END OF gc_s4hc,

      BEGIN OF gc_s4hc_api,
        BEGIN OF inspection,
          prefix_url         TYPE string VALUE '/sap/opu/odata/sap/API_INSPECTIONMETHOD_SRV',
          method_text        TYPE string VALUE '/A_InspectionMethodText',
          method_text_detail TYPE string VALUE `/A_InspectionMethodText(InspectionMethodPlant='$1',InspectionMethod='$2',InspectionMethodVersion='$3',Language='$4')`,
        END OF inspection,
        BEGIN OF inspection_catalog,
          prefix_url         TYPE string VALUE '/sap/opu/odata/sap/API_CHARCATTRIBUTECATALOG_SRV',
          method_text        TYPE string VALUE '/A_CharcAttribSeldSetT',
          method_text_detail TYPE string VALUE `/A_CharcAttribSeldSetT(SelectedCodeSetPlant='$1',SelectedCodeSet='$2',Language='$3')`,
        END OF inspection_catalog,
      END OF gc_s4hc_api,

      BEGIN OF mc_connection,
        com_scenario     TYPE string VALUE 'ZSCE_GET_LONGTEXT',
        outbound_service TYPE string VALUE 'ZOB_LONGTEXT_REST',
        comm_system_id   TYPE string VALUE 'ZSYS_LONGTEXT',
      END OF mc_connection,

      BEGIN OF c_product,
        comm_scenario    TYPE string VALUE 'ZSCE_GET_LONGTEXT',
        outbound_service TYPE string VALUE 'ZOB_PRODUCT_LONGTEXT_REST',
        comm_system_id   TYPE string VALUE 'ZSYS_LONGTEXT',
        api_path         TYPE string VALUE `/A_Product('productid')/to_ProductBasicText`,
      END OF c_product,

      BEGIN OF c_purchaseorder,
        comm_scenario    TYPE string VALUE 'ZSCE_GET_LONGTEXT',
        outbound_service TYPE string VALUE 'ZOB_PO_NOTE_LONGTEXT_REST',
        comm_system_id   TYPE string VALUE 'ZSYS_LONGTEXT',
        api_path_h       TYPE string VALUE '/PurchaseOrder/PO/_PurchaseOrderNote',
        api_path_i       TYPE string VALUE '/PurchaseOrderItem/PO/ITEM/_PurchaseOrderItemNote',
      END OF c_purchaseorder,

      BEGIN OF c_purchase_requisition,
        comm_scenario    TYPE string VALUE 'ZSCE_GET_LONGTEXT',
        outbound_service TYPE string VALUE 'ZOB_PR_ITEMS_LONGTEXT_REST',
        comm_system_id   TYPE string VALUE 'ZSYS_LONGTEXT',
        api_path_h       TYPE string VALUE '',
        api_path_i       TYPE string VALUE '/PurchaseReqnItem/PR/ITEM/_PurchaseReqnItemText',
      END OF c_purchase_requisition,

      BEGIN OF c_salesorder,
        comm_scenario    TYPE string VALUE 'ZSCE_GET_LONGTEXT',
        outbound_service TYPE string VALUE 'ZOB_SO_LONGTEXT_REST',
        comm_system_id   TYPE string VALUE 'ZSYS_LONGTEXT',
        api_path_h       TYPE string VALUE '/SalesOrder/SO/_Text',
        api_path_i       TYPE string VALUE '/SalesOrderItem/SO/ITEM/_ItemText',
      END OF c_salesorder,

      BEGIN OF c_outbound_delivery,
        comm_scenario    TYPE string VALUE 'ZSCE_GET_LONGTEXT',
        outbound_service TYPE string VALUE 'ZOB_OD_LONGTEXT_REST',
        comm_system_id   TYPE string VALUE 'ZSYS_LONGTEXT',
        api_path_h       TYPE string VALUE `/A_OutbDeliveryHeader('OD')/to_DeliveryDocumentText`,
        api_path_i       TYPE string VALUE `/A_OutbDeliveryItem(DeliveryDocument='OD',DeliveryDocumentItem='ITEM')/to_DeliveryDocumentItemText`,
      END OF c_outbound_delivery,

      BEGIN OF c_billing,
        comm_scenario    TYPE string VALUE 'ZSCE_GET_LONGTEXT',
        outbound_service TYPE string VALUE 'ZOB_BILLING_LONGTEXT_REST',
        comm_system_id   TYPE string VALUE 'ZSYS_LONGTEXT',
        api_path_h       TYPE string VALUE '/BillingDocument/BILL/_Text',
        api_path_i       TYPE string VALUE '/BillingDocumentItem/BILL/ITEM/_ItemText',
      END OF c_billing,

      BEGIN OF c_inspection,
        comm_scenario       TYPE string VALUE 'ZSCE_GET_LONGTEXT',
        outbound_service    TYPE string VALUE 'ZOB_INSPECTION_REST',
        comm_system_id      TYPE string VALUE 'ZSYS_LONGTEXT',
        inspect_method_text TYPE string VALUE '/A_InspectionMethodText',
      END OF c_inspection.


    DATA:
      mo_http_destination TYPE REF TO if_http_destination,
      mv_client           TYPE REF TO if_web_http_client,
      mv_access_token     TYPE string,
      mv_ex_message       TYPE string,
      mv_http_reason      TYPE string,
      mv_http_status_code TYPE i,
      mv_cookies          TYPE if_web_http_request=>cookies
      .
    METHODS __close_request.
    METHODS __get_request IMPORTING iv_comm_scenario    TYPE string
                                    iv_outbound_service TYPE string
                                    iv_comm_system_id   TYPE string
                          RETURNING VALUE(ro_request)   TYPE REF TO if_web_http_request.
    METHODS __execute IMPORTING i_method           TYPE if_web_http_client=>method
                      RETURNING VALUE(ro_response) TYPE REF TO if_web_http_response.

*    New, Updated by TinhNN3/ 15.09.25/ Refactor code API
    DATA go_dest TYPE REF TO if_http_destination.
    DATA gt_connection TYPE zif_api=>tt_service_api.
    DATA gs_connection LIKE LINE OF gt_connection.
    DATA gt_header_fields TYPE if_web_http_request=>name_value_pairs.


ENDCLASS.



CLASS ZCL_GET_LONG_TEXT IMPLEMENTATION.


  METHOD constructor.
    go_dest = zcl_core_api=>create_destination_by_service( i_service_name = gc_s4hc-srv_name ).
    zcl_core_api=>receive_connection_info( EXPORTING i_service_name = gc_s4hc-srv_name
                                           IMPORTING et_connection  = gt_connection ).
    IF gt_connection IS NOT INITIAL.
      gs_connection = gt_connection[ 1 ].
      DATA(basic_auth) = |{ gs_connection-auth_user }:{ gs_connection-auth_pass }|.
      DATA(base64) = cl_web_http_utility=>encode_base64( basic_auth ).
      gt_header_fields = VALUE #( ( name = 'Authorization' value = |Basic { base64 }| ) ).
    ENDIF.

  ENDMETHOD.


  METHOD get_longtext_billing_header.
    TYPES: BEGIN OF ty_result,
             billingdocument TYPE i_salesorder-salesorder,
             longtextid      TYPE zde_tdid,
             language        TYPE char03,
             longtext        TYPE string,
           END OF ty_result.

    TYPES: tt_result TYPE STANDARD TABLE OF ty_result WITH EMPTY KEY.
    TYPES: BEGIN OF ty_wrapper,
             value TYPE tt_result,
           END OF ty_wrapper.
    DATA results       TYPE tt_result.
    DATA ls_data   TYPE ty_wrapper.

    DATA response_json      TYPE string.
    DATA request_http       TYPE REF TO if_web_http_request.
    DATA response_http      TYPE REF TO if_web_http_response.
    DATA http_status        TYPE if_web_http_response=>http_status.
    DATA lv_uri_path TYPE string.
    DATA ls_response TYPE string.

    TRY.
        lv_uri_path = c_billing-api_path_h.
        REPLACE ALL OCCURRENCES OF 'BILL' IN lv_uri_path WITH billingdocument.

        " Create client
        request_http = __get_request( iv_comm_scenario = c_billing-comm_scenario
                                    iv_comm_system_id = c_billing-comm_system_id
                                    iv_outbound_service = c_billing-outbound_service ).
        request_http->set_uri_path( lv_uri_path ).

        " Send and receive Response
        response_http = __execute( i_method = if_web_http_client=>get ).

        response_json = response_http->get_text( ).
        http_status = response_http->get_status( ).

        __close_request( ).

        IF  http_status-code = 200.
          /ui2/cl_json=>deserialize( EXPORTING json          = response_json
                                               pretty_name = /ui2/cl_json=>pretty_mode-camel_case
*                                               name_mappings = name_mappings_response-headerprelement
                                     CHANGING  data          = ls_data ).
          IF lines( ls_data-value ) > 0.
            result = VALUE #( FOR ls_r IN ls_data-value
                                      ( objectid   = ls_r-billingdocument
                                        textobjecttype = 'Biling'
                                        tdid = ls_r-longtextid
                                        language  = ls_r-language
                                        longtext  = ls_r-longtext ) ).
          ENDIF.
        ENDIF.
      CATCH cx_root INTO DATA(exc).

        mv_ex_message = |__get_longtext: { exc->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.


  METHOD get_longtext_billing_items.
    TYPES: BEGIN OF ty_result,
             billingdocument     TYPE i_billingdocument-billingdocument,
             billingdocumentitem TYPE i_billingdocumentitem-billingdocumentitem,
             longtextid          TYPE zde_tdid,
             language            TYPE char03,
             longtext            TYPE string,
           END OF ty_result.

    TYPES: tt_result TYPE STANDARD TABLE OF ty_result WITH EMPTY KEY.
    TYPES: BEGIN OF ty_wrapper,
             value TYPE tt_result,
           END OF ty_wrapper.
    DATA results       TYPE tt_result.
    DATA ls_data   TYPE ty_wrapper.

    DATA response_json      TYPE string.
    DATA request_http       TYPE REF TO if_web_http_request.
    DATA response_http      TYPE REF TO if_web_http_response.
    DATA http_status        TYPE if_web_http_response=>http_status.
    DATA lv_uri_path TYPE string.
    DATA ls_response TYPE string.

    TRY.
        lv_uri_path = c_billing-api_path_i.
        REPLACE ALL OCCURRENCES OF 'BILL' IN lv_uri_path WITH billingdocument.
        REPLACE ALL OCCURRENCES OF 'ITEM' IN lv_uri_path WITH billingdocumentitem.

        " Create client
        request_http = __get_request( iv_comm_scenario = c_billing-comm_scenario
                                    iv_comm_system_id = c_billing-comm_system_id
                                    iv_outbound_service = c_billing-outbound_service ).
        request_http->set_uri_path( lv_uri_path ).

        " Send and receive Response
        response_http = __execute( i_method = if_web_http_client=>get ).

        response_json = response_http->get_text( ).
        http_status = response_http->get_status( ).

        __close_request( ).

        IF  http_status-code = 200.
          /ui2/cl_json=>deserialize( EXPORTING json          = response_json
                                               pretty_name = /ui2/cl_json=>pretty_mode-camel_case
*                                               name_mappings = name_mappings_response-headerprelement
                                     CHANGING  data          = ls_data ).
          IF lines( ls_data-value ) > 0.
            result = VALUE #( FOR ls_r IN ls_data-value
                                      ( objectid   = ls_r-billingdocument
                                        objectitem = ls_r-billingdocumentitem
                                        textobjecttype = 'Billing'
                                        tdid = ls_r-longtextid
                                        language  = ls_r-language
                                        longtext  = ls_r-longtext ) ).
          ENDIF.
        ENDIF.
      CATCH cx_root INTO DATA(exc).

        mv_ex_message = |__get_longtext: { exc->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.


  METHOD get_longtext_od_header.
    TYPES: BEGIN OF ty_result,
             deliverydocument       TYPE i_outbounddeliverytp-outbounddelivery,
             textelementdescription TYPE zde_tdobject,
             textelement            TYPE zde_tdid,
             language               TYPE sylangu,
             textelementtext        TYPE string,
           END OF ty_result.

    TYPES: tt_result TYPE STANDARD TABLE OF ty_result WITH EMPTY KEY.

    TYPES: BEGIN OF ty_wrapper,
             results TYPE tt_result,
           END OF ty_wrapper.

    TYPES: BEGIN OF ty_root,
             d TYPE ty_wrapper,
           END OF ty_root.

    DATA ls_json_obj   TYPE ty_root.
    DATA results       TYPE tt_result.

    DATA response_json      TYPE string.
    DATA request_http       TYPE REF TO if_web_http_request.
    DATA response_http      TYPE REF TO if_web_http_response.
    DATA http_status        TYPE if_web_http_response=>http_status.
    DATA lv_uri_path TYPE string.
    DATA ls_response TYPE string.

    TRY.
        lv_uri_path = c_outbound_delivery-api_path_h.
        REPLACE ALL OCCURRENCES OF 'OD' IN lv_uri_path WITH outbounddelivery.

        " Create client
        request_http = __get_request( iv_comm_scenario = c_outbound_delivery-comm_scenario
                                      iv_outbound_service = c_outbound_delivery-outbound_service
                                      iv_comm_system_id = c_outbound_delivery-comm_system_id ).
        request_http->set_uri_path( lv_uri_path ).

        " Send and receive Response
        response_http = __execute( i_method = if_web_http_client=>get ).

        response_json = response_http->get_text( ).
        http_status = response_http->get_status( ).
        __close_request( ).

        IF  http_status-code = 200.
          /ui2/cl_json=>deserialize( EXPORTING json          = response_json
*                                               name_mappings = name_mappings_response-headerprelement
                                     CHANGING  data          = ls_json_obj ).
          IF lines( ls_json_obj-d-results ) > 0.

            result = VALUE #( FOR <ls_d> IN ls_json_obj-d-results
                                      ( objectid   = <ls_d>-deliverydocument
                                        textobjecttype = <ls_d>-textelementdescription
                                        tdid = <ls_d>-textelement
                                        language  = <ls_d>-language
                                        longtext  = <ls_d>-textelementtext ) ).
          ENDIF.
        ENDIF.
      CATCH cx_root INTO DATA(exc).

        mv_ex_message = |__get_longtext: { exc->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.


  METHOD get_longtext_od_items.
    TYPES: BEGIN OF ty_result,
             deliverydocument       TYPE i_outbounddeliverytp-outbounddelivery,
             deliverydocumentitem   TYPE i_outbounddeliveryitemtp-outbounddeliveryitem,
             textelementdescription TYPE zde_tdobject,
             textelement            TYPE zde_tdid,
             language               TYPE sylangu,
             textelementtext        TYPE string,
           END OF ty_result.

    TYPES: tt_result TYPE STANDARD TABLE OF ty_result WITH EMPTY KEY.

    TYPES: BEGIN OF ty_wrapper,
             results TYPE tt_result,
           END OF ty_wrapper.

    TYPES: BEGIN OF ty_root,
             d TYPE ty_wrapper,
           END OF ty_root.

    DATA ls_json_obj   TYPE ty_root.
    DATA results       TYPE tt_result.

    DATA response_json      TYPE string.
    DATA request_http       TYPE REF TO if_web_http_request.
    DATA response_http      TYPE REF TO if_web_http_response.
    DATA http_status        TYPE if_web_http_response=>http_status.
    DATA lv_uri_path TYPE string.
    DATA ls_response TYPE string.

    TRY.
        lv_uri_path = c_outbound_delivery-api_path_i.
        REPLACE ALL OCCURRENCES OF 'OD' IN lv_uri_path WITH outbounddelivery.
        REPLACE ALL OCCURRENCES OF 'ITEM' IN lv_uri_path WITH outbounddeliveryitem.

        " Create client
        request_http = __get_request( iv_comm_scenario = c_outbound_delivery-comm_scenario
                                      iv_outbound_service = c_outbound_delivery-outbound_service
                                      iv_comm_system_id = c_outbound_delivery-comm_system_id ).
        request_http->set_uri_path( lv_uri_path ).

        " Send and receive Response
        response_http = __execute( i_method = if_web_http_client=>get ).

        response_json = response_http->get_text( ).
        http_status = response_http->get_status( ).
        __close_request( ).

        IF  http_status-code = 200.
          /ui2/cl_json=>deserialize( EXPORTING json          = response_json
*                                               name_mappings = name_mappings_response-headerprelement
                                     CHANGING  data          = ls_json_obj ).
          IF lines( ls_json_obj-d-results ) > 0.

            result = VALUE #( FOR <ls_d> IN ls_json_obj-d-results
                                      ( objectid   = <ls_d>-deliverydocument
                                        objectitem = <ls_d>-deliverydocumentitem
                                        textobjecttype = <ls_d>-textelementdescription
                                        tdid = <ls_d>-textelement
                                        language  = <ls_d>-language
                                        longtext  = <ls_d>-textelementtext ) ).
          ENDIF.
        ENDIF.
      CATCH cx_root INTO DATA(exc).

        mv_ex_message = |__get_longtext: { exc->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.


  METHOD get_longtext_po_header.
    TYPES: BEGIN OF ty_result,
             purchaseorder  TYPE i_purchaseorderapi01-purchaseorder,
             textobjecttype TYPE zde_tdobject,
             language       TYPE char03,
             plainlongtext  TYPE string,
           END OF ty_result.

    TYPES: tt_result TYPE STANDARD TABLE OF ty_result WITH EMPTY KEY.
    TYPES: BEGIN OF ty_wrapper,
             value TYPE tt_result,
           END OF ty_wrapper.
    DATA results       TYPE tt_result.
    DATA ls_data   TYPE ty_wrapper.

    DATA response_json      TYPE string.
    DATA request_http       TYPE REF TO if_web_http_request.
    DATA response_http      TYPE REF TO if_web_http_response.
    DATA http_status        TYPE if_web_http_response=>http_status.
    DATA lv_uri_path TYPE string.
    DATA ls_response TYPE string.

    TRY.
        lv_uri_path = c_purchaseorder-api_path_h.
        REPLACE ALL OCCURRENCES OF 'PO' IN lv_uri_path WITH purchaseorder.

        " Create client
        request_http = __get_request( iv_comm_scenario = c_purchaseorder-comm_scenario
                                    iv_comm_system_id = c_purchaseorder-comm_system_id
                                    iv_outbound_service = c_purchaseorder-outbound_service ).
        request_http->set_uri_path( lv_uri_path ).

        " Send and receive Response
        response_http = __execute( i_method = if_web_http_client=>get ).

        response_json = response_http->get_text( ).
        http_status = response_http->get_status( ).

        __close_request( ).

        IF  http_status-code = 200.
          /ui2/cl_json=>deserialize( EXPORTING json          = response_json
                                               pretty_name = /ui2/cl_json=>pretty_mode-camel_case
*                                               name_mappings = name_mappings_response-headerprelement
                                     CHANGING  data          = ls_data ).
          IF ls_data-value IS NOT INITIAL.
            result = VALUE #( FOR ls_r IN ls_data-value
                                      ( objectid   = ls_r-purchaseorder
                                        tdid = ls_r-textobjecttype
                                        language  = ls_r-language
                                        longtext  = ls_r-plainlongtext ) ).
          ENDIF.
        ENDIF.
      CATCH cx_root INTO DATA(exc).

        mv_ex_message = |__get_longtext: { exc->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.


  METHOD get_longtext_po_items.
    TYPES: BEGIN OF ty_result,
             purchaseorder     TYPE i_purchaseorderapi01-purchaseorder,
             purchaseorderitem TYPE i_purchaseorderitemapi01-purchaseorderitem,
             textobjecttype    TYPE zde_tdobject,
             language          TYPE char03,
             plainlongtext     TYPE string,
           END OF ty_result.

    TYPES: tt_result TYPE STANDARD TABLE OF ty_result WITH EMPTY KEY.
    TYPES: BEGIN OF ty_wrapper,
             value TYPE tt_result,
           END OF ty_wrapper.
    DATA results       TYPE tt_result.
    DATA ls_data   TYPE ty_wrapper.

    DATA response_json      TYPE string.
    DATA request_http       TYPE REF TO if_web_http_request.
    DATA response_http      TYPE REF TO if_web_http_response.
    DATA http_status        TYPE if_web_http_response=>http_status.
    DATA lv_uri_path TYPE string.
    DATA ls_response TYPE string.

    TRY.
        lv_uri_path = c_purchaseorder-api_path_i.
        REPLACE ALL OCCURRENCES OF 'PO' IN lv_uri_path WITH purchaseorder.
        REPLACE ALL OCCURRENCES OF 'ITEM' IN lv_uri_path WITH purchaseorderitem.

        " Create client
        request_http = __get_request( iv_comm_scenario = c_purchaseorder-comm_scenario
                                    iv_comm_system_id = c_purchaseorder-comm_system_id
                                    iv_outbound_service = c_purchaseorder-outbound_service ).
        request_http->set_uri_path( lv_uri_path ).

        " Send and receive Response
        response_http = __execute( i_method = if_web_http_client=>get ).

        response_json = response_http->get_text( ).
        http_status = response_http->get_status( ).

        __close_request( ).

        IF  http_status-code = 200.
          /ui2/cl_json=>deserialize( EXPORTING json          = response_json
                                               pretty_name = /ui2/cl_json=>pretty_mode-camel_case
*                                               name_mappings = name_mappings_response-headerprelement
                                     CHANGING  data          = ls_data ).
          IF lines( ls_data-value ) > 0.
            result = VALUE #( FOR ls_r IN ls_data-value
                                      ( objectid   = ls_r-purchaseorder
                                        objectitem = ls_r-purchaseorderitem
                                        tdid = ls_r-textobjecttype
                                        language  = ls_r-language
                                        longtext  = ls_r-plainlongtext ) ).
          ENDIF.
        ENDIF.
      CATCH cx_root INTO DATA(exc).

        mv_ex_message = |__get_longtext: { exc->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.


  METHOD get_longtext_product.

    TYPES: BEGIN OF ty_result,
             product  TYPE matnr,
             language TYPE sylangu,
             longtext TYPE string,
           END OF ty_result.

    TYPES: tt_result TYPE STANDARD TABLE OF ty_result WITH EMPTY KEY.

    TYPES: BEGIN OF ty_wrapper,
             results TYPE tt_result,
           END OF ty_wrapper.

    TYPES: BEGIN OF ty_root,
             d TYPE ty_wrapper,
           END OF ty_root.

    DATA ls_json_obj   TYPE ty_root.
    DATA results       TYPE tt_result.

    DATA response_json      TYPE string.
    DATA request_http       TYPE REF TO if_web_http_request.
    DATA response_http      TYPE REF TO if_web_http_response.
    DATA http_status        TYPE if_web_http_response=>http_status.
    DATA lv_uri_path TYPE string.
    DATA ls_response TYPE string.

    TRY.
        lv_uri_path = c_product-api_path.
        REPLACE ALL OCCURRENCES OF 'productid' IN lv_uri_path WITH productid.

        " Create client
        request_http = __get_request( iv_comm_scenario = c_product-comm_scenario
                                      iv_outbound_service = c_product-outbound_service
                                      iv_comm_system_id = c_product-comm_system_id ).
        request_http->set_uri_path( lv_uri_path ).

        " Send and receive Response
        response_http = __execute( i_method = if_web_http_client=>get ).

        response_json = response_http->get_text( ).
        http_status = response_http->get_status( ).
        __close_request( ).

        IF  http_status-code = 200.
          /ui2/cl_json=>deserialize( EXPORTING json          = response_json
*                                               name_mappings = name_mappings_response-headerprelement
                                     CHANGING  data          = ls_json_obj ).
          IF lines( ls_json_obj-d-results ) > 0.

            result = VALUE #( FOR <ls_d> IN ls_json_obj-d-results
                                      ( objectid   = <ls_d>-product
                                        textobjecttype = 'PRODUCTBASICTEXT'
                                        language  = <ls_d>-language
                                        longtext  = <ls_d>-longtext ) ).
          ENDIF.
        ENDIF.
      CATCH cx_root INTO DATA(exc).

        mv_ex_message = |__get_longtext: { exc->get_text( ) }|.
    ENDTRY.

  ENDMETHOD.


  METHOD get_longtext_pr_items.
    TYPES: BEGIN OF ty_result,
             purchaserequisition     TYPE i_purchaserequisitionitemapi01-purchaserequisition,
             purchaserequisitionitem TYPE i_purchaserequisitionitemapi01-purchaserequisitionitem,
             textobjecttype          TYPE zde_tdobject,
             language                TYPE char03,
             plainlongtext           TYPE string,
           END OF ty_result.

    TYPES: tt_result TYPE STANDARD TABLE OF ty_result WITH EMPTY KEY.
    TYPES: BEGIN OF ty_wrapper,
             value TYPE tt_result,
           END OF ty_wrapper.
    DATA results       TYPE tt_result.
    DATA ls_data   TYPE ty_wrapper.

    DATA response_json      TYPE string.
    DATA request_http       TYPE REF TO if_web_http_request.
    DATA response_http      TYPE REF TO if_web_http_response.
    DATA http_status        TYPE if_web_http_response=>http_status.
    DATA lv_uri_path TYPE string.
    DATA ls_response TYPE string.

    TRY.
        lv_uri_path = c_purchase_requisition-api_path_i.
        REPLACE ALL OCCURRENCES OF 'PR' IN lv_uri_path WITH purchaserequisition.
        REPLACE ALL OCCURRENCES OF 'ITEM' IN lv_uri_path WITH purchaserequisitionitem.

        " Create client
        request_http = __get_request( iv_comm_scenario = c_purchase_requisition-comm_scenario
                                    iv_comm_system_id = c_purchase_requisition-comm_system_id
                                    iv_outbound_service = c_purchase_requisition-outbound_service ).
        request_http->set_uri_path( lv_uri_path ).

        " Send and receive Response
        response_http = __execute( i_method = if_web_http_client=>get ).

        response_json = response_http->get_text( ).
        http_status = response_http->get_status( ).

        __close_request( ).

        IF  http_status-code = 200.
          /ui2/cl_json=>deserialize( EXPORTING json          = response_json
                                               pretty_name = /ui2/cl_json=>pretty_mode-camel_case
*                                               name_mappings = name_mappings_response-headerprelement
                                     CHANGING  data          = ls_data ).
          IF lines( ls_data-value ) > 0.
            result = VALUE #( FOR ls_r IN ls_data-value
                                      ( objectid   = ls_r-purchaserequisition
                                        objectitem = ls_r-purchaserequisitionitem
                                        tdid = ls_r-textobjecttype
                                        language  = ls_r-language
                                        longtext  = ls_r-plainlongtext ) ).
          ENDIF.
        ENDIF.
      CATCH cx_root INTO DATA(exc).
        mv_ex_message = |__get_longtext: { exc->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.


  METHOD get_longtext_so_header.
    TYPES: BEGIN OF ty_result,
             salesorder     TYPE i_salesorder-salesorder,
             textobjecttype TYPE zde_tdobject,
             longtextid     TYPE zde_tdid,
             language       TYPE char03,
             longtext       TYPE string,
           END OF ty_result.

    TYPES: tt_result TYPE STANDARD TABLE OF ty_result WITH EMPTY KEY.
    TYPES: BEGIN OF ty_wrapper,
             value TYPE tt_result,
           END OF ty_wrapper.
    DATA results       TYPE tt_result.
    DATA ls_data   TYPE ty_wrapper.

    DATA response_json      TYPE string.
    DATA request_http       TYPE REF TO if_web_http_request.
    DATA response_http      TYPE REF TO if_web_http_response.
    DATA http_status        TYPE if_web_http_response=>http_status.
    DATA lv_uri_path TYPE string.
    DATA ls_response TYPE string.

    TRY.
        lv_uri_path = c_salesorder-api_path_h.
        REPLACE ALL OCCURRENCES OF 'SO' IN lv_uri_path WITH salesorder.

        " Create client
        request_http = __get_request( iv_comm_scenario = c_salesorder-comm_scenario
                                    iv_comm_system_id = c_salesorder-comm_system_id
                                    iv_outbound_service = c_salesorder-outbound_service ).
        request_http->set_uri_path( lv_uri_path ).

        " Send and receive Response
        response_http = __execute( i_method = if_web_http_client=>get ).

        response_json = response_http->get_text( ).
        http_status = response_http->get_status( ).

        __close_request( ).

        IF  http_status-code = 200.
          /ui2/cl_json=>deserialize( EXPORTING json          = response_json
                                               pretty_name = /ui2/cl_json=>pretty_mode-camel_case
*                                               name_mappings = name_mappings_response-headerprelement
                                     CHANGING  data          = ls_data ).
          IF ls_data-value IS NOT INITIAL.
            result = VALUE #( FOR ls_r IN ls_data-value
                                      ( objectid   = ls_r-salesorder
                                        textobjecttype = ls_r-textobjecttype
                                        tdid = ls_r-longtextid
                                        language  = ls_r-language
                                        longtext  = ls_r-longtext ) ).
          ENDIF.
        ENDIF.
      CATCH cx_root INTO DATA(exc).

        mv_ex_message = |__get_longtext: { exc->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.


  METHOD get_longtext_so_items.
    TYPES: BEGIN OF ty_result,
             salesorder     TYPE i_salesorder-salesorder,
             salesorderitem TYPE i_salesorderitem-salesorderitem,
             textobjecttype TYPE zde_tdobject,
             longtextid     TYPE zde_tdid,
             language       TYPE char03,
             longtext       TYPE string,
           END OF ty_result.

    TYPES: tt_result TYPE STANDARD TABLE OF ty_result WITH EMPTY KEY.
    TYPES: BEGIN OF ty_wrapper,
             value TYPE tt_result,
           END OF ty_wrapper.
    DATA results       TYPE tt_result.
    DATA ls_data   TYPE ty_wrapper.

    DATA response_json      TYPE string.
    DATA request_http       TYPE REF TO if_web_http_request.
    DATA response_http      TYPE REF TO if_web_http_response.
    DATA http_status        TYPE if_web_http_response=>http_status.
    DATA lv_uri_path TYPE string.
    DATA ls_response TYPE string.

    TRY.
        lv_uri_path = c_salesorder-api_path_i.
        REPLACE ALL OCCURRENCES OF 'SO' IN lv_uri_path WITH salesorder.
        REPLACE ALL OCCURRENCES OF 'ITEM' IN lv_uri_path WITH salesorderitem.

        " Create client
        request_http = __get_request( iv_comm_scenario = c_salesorder-comm_scenario
                                    iv_comm_system_id = c_salesorder-comm_system_id
                                    iv_outbound_service = c_salesorder-outbound_service ).
        request_http->set_uri_path( lv_uri_path ).

        " Send and receive Response
        response_http = __execute( i_method = if_web_http_client=>get ).

        response_json = response_http->get_text( ).
        http_status = response_http->get_status( ).

        __close_request( ).

        IF  http_status-code = 200.
          /ui2/cl_json=>deserialize( EXPORTING json          = response_json
                                               pretty_name = /ui2/cl_json=>pretty_mode-camel_case
*                                               name_mappings = name_mappings_response-headerprelement
                                     CHANGING  data          = ls_data ).
          IF lines( ls_data-value ) > 0.
            result = VALUE #( FOR ls_r IN ls_data-value
                                      ( objectid   = ls_r-salesorder
                                        objectitem = ls_r-salesorderitem
                                        textobjecttype = ls_r-textobjecttype
                                        tdid = ls_r-longtextid
                                        language  = ls_r-language
                                        longtext  = ls_r-longtext ) ).
          ENDIF.
        ENDIF.
      CATCH cx_root INTO DATA(exc).

        mv_ex_message = |__get_longtext: { exc->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.


  METHOD __close_request.
    DATA: message TYPE string.
    TRY.
        IF mv_client IS BOUND.
          mv_client->close( ).
        ENDIF.
      CATCH cx_root INTO DATA(exc).
        message = |__close_request|.
        mv_ex_message = |{ message }: { exc->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.


  METHOD __execute.
    DATA: message TYPE string.

    TRY.
        ro_response = mv_client->execute( i_method = i_method ).

        IF ro_response IS BOUND.
          mv_http_status_code = ro_response->get_status( )-code.
          mv_http_reason = ro_response->get_status( )-reason.
        ENDIF.

      CATCH cx_root INTO DATA(exc).
        message = |__execute|.
        mv_ex_message = |{ message }: { exc->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.


  METHOD __get_request.
    DATA: message TYPE string.
    TRY.
        IF mv_client IS NOT INITIAL AND mv_client IS NOT BOUND.
          mv_client->close(  ).
        ENDIF.
        mo_http_destination = cl_http_destination_provider=>create_by_comm_arrangement(
          comm_scenario  = CONV #( iv_comm_scenario )
          service_id     = CONV #( iv_outbound_service )
          comm_system_id = CONV #( iv_comm_system_id )
        ).
        mv_client = cl_web_http_client_manager=>create_by_http_destination( mo_http_destination ).

        ro_request = mv_client->get_http_request( ).
        ro_request->set_header_fields( VALUE #(
          ( name = if_web_http_header=>accept       value = if_web_http_header=>accept_application_json )
          ( name = if_web_http_header=>content_type value = if_web_http_header=>accept_application_json )
        ) ).

      CATCH cx_root INTO DATA(exc).
        message = |__get_request|.

        mv_ex_message = |{ message }: { exc->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.


  METHOD get_inspection_method_text.

    TYPES: BEGIN OF ty_struc_response,
             BEGIN OF d,
               results TYPE tt_inspect_meth_ver,
             END OF d,
           END OF ty_struc_response.

    DATA lo_request     TYPE REF TO if_web_http_request.
    DATA lo_response    TYPE REF TO if_web_http_response.
    DATA ls_http_status TYPE if_web_http_response=>http_status.
    DATA lv_method      TYPE if_web_http_client=>method.
    DATA lv_uri_path    TYPE string.
    DATA lv_uri_path_prefix    TYPE string.
    DATA json_request   TYPE string.
    DATA json_response  TYPE string.
    DATA lt_nmap_req    TYPE /ui2/cl_json=>name_mappings.
    DATA lt_nmap_res    TYPE /ui2/cl_json=>name_mappings.
    DATA: structure_response TYPE ty_struc_response.
*    DATA lt_logger    TYPE tt_logger.
*    DATA ls_logger_result    TYPE ty_logger_result.

    lv_method = if_web_http_client=>get.
    lv_uri_path_prefix = gc_s4hc_api-inspection-prefix_url.
    lv_uri_path = |{ lv_uri_path_prefix }{ gc_s4hc_api-inspection-method_text }|.
    TRY.
        " ---- GET, SET REQUEST
        lo_request = zcl_core_api=>get_request( ).
        lo_request->set_uri_path( i_uri_path = lv_uri_path ).
        lo_request->set_header_fields( i_fields = gt_header_fields ).

        " ---- CALL API
        lo_response = zcl_core_api=>execute( i_method = lv_method ).

        " ---- RECEIVER RESPONSE
        json_response = lo_response->get_text( ).
        ls_http_status = lo_response->get_status( ).

*       Parse JSON -> ABAP
        /ui2/cl_json=>deserialize( EXPORTING json          = json_response
                                             pretty_name   = /ui2/cl_json=>pretty_mode-pascal_case
*                                             name_mappings = lt_nmap_res
                                   CHANGING  data          = structure_response ).


        " ---- PROCESS RESPONSE
        IF ls_http_status-code >= 500.
        ELSE.
          e_response = structure_response-d-results.
        ENDIF.

*        lt_logger = VALUE #( ( ) ).
*        ls_logger_result = logger( EXPORTING it_data   = lt_logger ).
        zcl_core_api=>close_request( ).

        e_http_status = ls_http_status.

      CATCH zcx_core_api_error
                  cx_web_message_error INTO DATA(exc).
        e_http_status = VALUE #( code   = '999'
                                 reason = |Exception: { exc->get_longtext( ) }| ).


    ENDTRY.
  ENDMETHOD.


  METHOD get_inspection_method_text_d.

    TYPES: BEGIN OF ty_struc_response,
             d TYPE ty_inspect_meth_ver,
           END OF ty_struc_response.

    DATA lo_request     TYPE REF TO if_web_http_request.
    DATA lo_response    TYPE REF TO if_web_http_response.
    DATA ls_http_status TYPE if_web_http_response=>http_status.
    DATA lv_method      TYPE if_web_http_client=>method.
    DATA lv_uri_path    TYPE string.
    DATA lv_uri_path_prefix    TYPE string.
    DATA json_request   TYPE string.
    DATA json_response  TYPE string.
    DATA lt_nmap_req    TYPE /ui2/cl_json=>name_mappings.
    DATA lt_nmap_res    TYPE /ui2/cl_json=>name_mappings.
    DATA: structure_response TYPE ty_struc_response.
*    DATA lt_logger    TYPE tt_logger.
*    DATA ls_logger_result    TYPE ty_logger_result.

    lv_method = if_web_http_client=>get.
    lv_uri_path_prefix = gc_s4hc_api-inspection-prefix_url.
    lv_uri_path = |{ lv_uri_path_prefix }{ gc_s4hc_api-inspection-method_text_detail }|.

    REPLACE ALL OCCURRENCES OF '$1' IN lv_uri_path WITH i_inspectionmethodplant.
    REPLACE ALL OCCURRENCES OF '$2' IN lv_uri_path WITH i_inspectionmethod.
    REPLACE ALL OCCURRENCES OF '$3' IN lv_uri_path WITH i_inspectionmethodversion.
    TRY.
        REPLACE ALL OCCURRENCES OF '$4' IN lv_uri_path WITH cl_abap_context_info=>get_user_language_iso_format( ).
      ##NO_HANDLER
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.


    TRY.
        " ---- GET, SET REQUEST
        lo_request = zcl_core_api=>get_request( ).
        lo_request->set_uri_path( i_uri_path = lv_uri_path ).
        lo_request->set_header_fields( i_fields = gt_header_fields ).

        " ---- CALL API
        lo_response = zcl_core_api=>execute( i_method = lv_method ).

        " ---- RECEIVER RESPONSE
        json_response = lo_response->get_text( ).
        ls_http_status = lo_response->get_status( ).

*       Parse JSON -> ABAP
        /ui2/cl_json=>deserialize( EXPORTING json          = json_response
                                             pretty_name   = /ui2/cl_json=>pretty_mode-pascal_case
*                                             name_mappings = lt_nmap_res
                                   CHANGING  data          = structure_response ).


        " ---- PROCESS RESPONSE
        IF ls_http_status-code >= 500.
        ELSE.
          e_response = structure_response-d.
        ENDIF.

*        lt_logger = VALUE #( ( ) ).
*        ls_logger_result = logger( EXPORTING it_data   = lt_logger ).
        zcl_core_api=>close_request( ).

        e_http_status = ls_http_status.

      CATCH zcx_core_api_error
                  cx_web_message_error INTO DATA(exc).
        e_http_status = VALUE #( code   = '999'
                                 reason = |Exception: { exc->get_longtext( ) }| ).


    ENDTRY.

  ENDMETHOD.


  METHOD get_inspection_catalog_text.

    TYPES: BEGIN OF ty_struc_response,
             BEGIN OF d,
               results TYPE tt_inspect_catalog,
             END OF d,
           END OF ty_struc_response.

    DATA lo_request     TYPE REF TO if_web_http_request.
    DATA lo_response    TYPE REF TO if_web_http_response.
    DATA ls_http_status TYPE if_web_http_response=>http_status.
    DATA lv_method      TYPE if_web_http_client=>method.
    DATA lv_uri_path    TYPE string.
    DATA lv_uri_path_prefix    TYPE string.
    DATA json_request   TYPE string.
    DATA json_response  TYPE string.
    DATA lt_nmap_req    TYPE /ui2/cl_json=>name_mappings.
    DATA lt_nmap_res    TYPE /ui2/cl_json=>name_mappings.
    DATA: structure_response TYPE ty_struc_response.
*    DATA lt_logger    TYPE tt_logger.
*    DATA ls_logger_result    TYPE ty_logger_result.

    lv_method = if_web_http_client=>get.
    lv_uri_path_prefix = gc_s4hc_api-inspection_catalog-prefix_url.
    lv_uri_path = |{ lv_uri_path_prefix }{ gc_s4hc_api-inspection_catalog-method_text }|.
    TRY.
        " ---- GET, SET REQUEST
        lo_request = zcl_core_api=>get_request( ).
        lo_request->set_uri_path( i_uri_path = lv_uri_path ).
        lo_request->set_header_fields( i_fields = gt_header_fields ).

        " ---- CALL API
        lo_response = zcl_core_api=>execute( i_method = lv_method ).

        " ---- RECEIVER RESPONSE
        json_response = lo_response->get_text( ).
        ls_http_status = lo_response->get_status( ).

*       Parse JSON -> ABAP
        /ui2/cl_json=>deserialize( EXPORTING json          = json_response
                                             pretty_name   = /ui2/cl_json=>pretty_mode-pascal_case
*                                             name_mappings = lt_nmap_res
                                   CHANGING  data          = structure_response ).


        " ---- PROCESS RESPONSE
        IF ls_http_status-code >= 500.
        ELSE.
          e_response = structure_response-d-results.
        ENDIF.

*        lt_logger = VALUE #( ( ) ).
*        ls_logger_result = logger( EXPORTING it_data   = lt_logger ).
        zcl_core_api=>close_request( ).

        e_http_status = ls_http_status.

      CATCH zcx_core_api_error
                  cx_web_message_error INTO DATA(exc).
        e_http_status = VALUE #( code   = '999'
                                 reason = |Exception: { exc->get_longtext( ) }| ).


    ENDTRY.

  ENDMETHOD.
ENDCLASS.
