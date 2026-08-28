CLASS zcl_s4hc_api DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES: ty_http_status TYPE if_web_http_response=>http_status.
    TYPES:
      BEGIN OF ty_metadata,
        id   TYPE string,
        uri  TYPE string,
        type TYPE string,
        etag TYPE string,
      END OF ty_metadata.
    TYPES:
      BEGIN OF ty_csrf,
        access_token TYPE string,
        cookies      TYPE if_web_http_request=>cookies,
      END OF ty_csrf.

    TYPES: BEGIN OF ty_error_resp_v2,
             BEGIN OF error,
               code TYPE string,
               BEGIN OF message,
                 lang  TYPE string,
                 value TYPE string,
               END OF message,
             END OF error,
           END OF ty_error_resp_v2.

    TYPES: BEGIN OF ty_condition_price_validate,
             conditionrecord            TYPE c LENGTH 10,
             conditionvaliditystartdate TYPE datum,
             conditionvalidityenddate   TYPE datum,
             conditiontype              TYPE string,
             material                   TYPE c LENGTH 100,

             " Price List FlatX Int
             salesorganization          TYPE c LENGTH 4,
             distributionchannel        TYPE c LENGTH 10,
             additionalcustomergroup3   TYPE c LENGTH 3,
             additionalcustomergroup1   TYPE c LENGTH 3,
             customer                   TYPE c LENGTH 10,
             customergroup              TYPE c LENGTH 2,
           END OF ty_condition_price_validate,
           tt_condition_price_validate TYPE STANDARD TABLE OF ty_condition_price_validate WITH EMPTY KEY.

    TYPES: BEGIN OF ty_condition_price_validity,
             conditionrecord            TYPE c LENGTH 10,
             conditionvaliditystartdate TYPE datum,
             conditionvalidityenddate   TYPE datum,
             conditiontype              TYPE c LENGTH 4,
             material                   TYPE c LENGTH 100,
             conditionisdeleted         TYPE abap_boolean,

             " Price List FlatX Int
             salesorganization          TYPE c LENGTH 4,
             distributionchannel        TYPE c LENGTH 10,
             additionalcustomergroup3   TYPE c LENGTH 3,
             additionalcustomergroup1   TYPE c LENGTH 3,
             customer                   TYPE kunnr, " c LENGTH 10,
             customergroup              TYPE c LENGTH 2,
           END OF ty_condition_price_validity,
           tt_condition_price_validity TYPE STANDARD TABLE OF ty_condition_price_validity WITH EMPTY KEY.

    TYPES: BEGIN OF ty_condition_price_record,
             conditiontype              TYPE kscha,
             conditionrecord            TYPE c LENGTH 10,
             conditiontable             TYPE c LENGTH 3,
             conditionvaliditystartdate TYPE datum,
             conditionvalidityenddate   TYPE datum,
             conditionrateamount        TYPE dmbtr,
             conditionquantityunit      TYPE meins,
           END OF ty_condition_price_record,
           tt_condition_price_record TYPE STANDARD TABLE OF ty_condition_price_record WITH EMPTY KEY.

    TYPES: BEGIN OF ty_batch_char_value,
             __metadata               TYPE ty_metadata,
             material                 TYPE c LENGTH 8,
             batchidentifyingplant    TYPE c LENGTH 4,
             batch                    TYPE c LENGTH 10,
             charcinternalid          TYPE string,
             charcvalue               TYPE string,
             classinternalid          TYPE string,
             charcpositionnumber      TYPE string,
             charcvaluepositionnumber TYPE string,

           END OF ty_batch_char_value,
           tt_batch_char_value TYPE STANDARD TABLE OF ty_batch_char_value WITH EMPTY KEY.

    TYPES: BEGIN OF ty_batch_char_value_post,
             material                    TYPE c LENGTH 8,
             batch_identifying_plant     TYPE c LENGTH 4,
             batch                       TYPE c LENGTH 10,
             charc_internal_i_d          TYPE string,
             charc_value_position_number TYPE string,
             charc_value_dependency      TYPE string,
             charc_value                 TYPE string,
           END OF ty_batch_char_value_post.

    TYPES: BEGIN OF ty_pr_header,
             purchase_requisition        TYPE string,
             purchase_requisition_type   TYPE string,
             pur_reqn_description        TYPE string,
             pur_reqn_header_note        TYPE string,
             source_determination        TYPE abap_bool,
             pur_reqn_do_only_validation TYPE abap_bool,
           END OF ty_pr_header.
    TYPES ty_pr        TYPE c LENGTH 10.
    TYPES tt_pr_header TYPE STANDARD TABLE OF ty_pr_header WITH EMPTY KEY.

    TYPES: BEGIN OF ty_mic_longtext,
             inspectionspecification        TYPE c LENGTH 8,
             inspectionspecificationversion TYPE c LENGTH 6,
             inspectionspecificationplant   TYPE c LENGTH 4,
             yy1_longtext_ish               TYPE string,
           END OF ty_mic_longtext,
           tt_mic_longtext TYPE STANDARD TABLE OF ty_mic_longtext WITH EMPTY KEY.

    TYPES: BEGIN OF ty_bom,
             plant                   TYPE werks_d,
             material                TYPE matnr,
             billofmaterialcomponent TYPE matnr,
             billofmaterial          TYPE c LENGTH 8,
             billofmaterialvariant   TYPE c LENGTH 2,
             billofmaterialcategory  TYPE c LENGTH 1,
           END OF ty_bom,
           tt_bom TYPE STANDARD TABLE OF ty_bom WITH EMPTY KEY.


    METHODS constructor
      RAISING zcx_core_api_error.

    METHODS get_condition_price_validate
      IMPORTING i_condition_type TYPE ty_condition_price_validity-conditiontype
      EXPORTING e_response       TYPE tt_condition_price_validate
                e_http_status    TYPE ty_http_status
      RAISING   zcx_core_api_error.

    METHODS get_condition_price_record
      IMPORTING i_condition_type TYPE ty_condition_price_validity-conditiontype
      EXPORTING e_response       TYPE tt_condition_price_record
                e_http_status    TYPE ty_http_status
      RAISING   zcx_core_api_error.

    METHODS get_condition_price_validate_2
      EXPORTING e_response    TYPE tt_condition_price_validate
                e_http_status TYPE ty_http_status
      RAISING   zcx_core_api_error.

    METHODS get_condition_price_validity
      IMPORTING it_condition  TYPE tt_condition_price_validity
      EXPORTING e_response    TYPE tt_condition_price_validity
                e_http_status TYPE ty_http_status
      RAISING   zcx_core_api_error.

    METHODS get_batch_charc_value
      IMPORTING it_condition  TYPE tt_batch_char_value
      EXPORTING e_response    TYPE tt_batch_char_value
                e_http_status TYPE ty_http_status
      RAISING   zcx_core_api_error.

    METHODS update_batch_charc_value
      IMPORTING is_param      TYPE ty_batch_char_value
      EXPORTING e_response    TYPE tt_batch_char_value
                e_http_status TYPE ty_http_status
      RAISING   zcx_core_api_error.

    METHODS update_batch_charc_value_2
      IMPORTING is_param      TYPE ty_batch_char_value
      EXPORTING e_response    TYPE tt_batch_char_value
                e_http_status TYPE ty_http_status
      RAISING   zcx_core_api_error.

    METHODS insert_batch_charc_value
      IMPORTING is_param      TYPE ty_batch_char_value_post
      EXPORTING e_response    TYPE ty_batch_char_value_post
                e_http_status TYPE ty_http_status
      RAISING   zcx_core_api_error.

    METHODS get_pr_header
      IMPORTING i_purchasereq TYPE ty_pr
      EXPORTING e_response    TYPE ty_pr_header
                e_http_status TYPE ty_http_status
      RAISING   zcx_core_api_error.


    METHODS get_mic_longtext
      IMPORTING i_inspspec      TYPE ty_mic_longtext-inspectionspecification
                i_inspspecver   TYPE ty_mic_longtext-inspectionspecificationversion
                i_inspspecplant TYPE ty_mic_longtext-inspectionspecificationplant
      EXPORTING e_response      TYPE ty_mic_longtext
                e_http_status   TYPE ty_http_status
      RAISING   zcx_core_api_error.

    METHODS get_bom
      EXPORTING e_response    TYPE tt_bom
                e_http_status TYPE ty_http_status
      RAISING   zcx_core_api_error.


    METHODS update_customer_return_deli
      IMPORTING i_customer_return_deli TYPE i_deliverydocument
      EXPORTING e_response             TYPE i_deliverydocument
                e_http_status          TYPE ty_http_status
                e_error                TYPE ty_error_resp_v2
      RAISING   zcx_core_api_error.


  PROTECTED SECTION.
  PRIVATE SECTION.
    CONSTANTS:

      BEGIN OF gc_s4hc,
        srv_name TYPE zif_api=>ty_service_name VALUE 'S4HC_API',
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

        BEGIN OF condition_price_validate,
          prefix_url                TYPE string VALUE '/sap/opu/odata/sap/API_SLSPRICINGCONDITIONRECORD_SRV',
          condition_price           TYPE string VALUE '/A_SlsPrcgCndnRecdValidity',
          condition_price_with_para TYPE string VALUE `/A_SlsPrcgCndnRecdValidity/?$filter=(ConditionType eq '$1')`,
          cond_price_with_para_2    TYPE string VALUE `/A_SlsPrcgCndnRecdValidity/?$filter=(ConditionType eq '$1' or ConditionType eq '$2' ) and ConditionValidityEndDate gt datetime'$3T00:00:00'`,
        END OF condition_price_validate,

        BEGIN OF condition_price_record,
          prefix_url                TYPE string VALUE '/sap/opu/odata/sap/API_SLSPRICINGCONDITIONRECORD_SRV',
          condition_price           TYPE string VALUE '/A_SlsPrcgConditionRecord',
          condition_price_with_para TYPE string VALUE `/A_SlsPrcgConditionRecord/?$filter=(ConditionType eq '$1')`,
        END OF condition_price_record,

        BEGIN OF cond_price_valid_select,
          field   TYPE string VALUE '&$select=ConditionRecord, ConditionValidityStartDate, ConditionValidityEndDate, ConditionType, ConditionApplication, Material, MaterialGroup',
          field_2 TYPE string VALUE ', SalesOrganization, DistributionChannel, Division, Plant, AdditionalCustomerGroup1, AdditionalCustomerGroup3, CustomerGroup, Customer',
        END OF cond_price_valid_select,

        BEGIN OF condition_price_validity,
          prefix_url               TYPE string VALUE '/sap/opu/odata/sap/API_SLSPRICINGCONDITIONRECORD_SRV',
          condition_price_validity TYPE string VALUE '/A_SlsPrcgCndnRecdValidity',
        END OF condition_price_validity,

        BEGIN OF batch,
          prefix_url            TYPE string VALUE '/sap/opu/odata/sap/API_BATCH_SRV',
          batch_plant           TYPE string VALUE '/BatchPlant',
          batch                 TYPE string VALUE '/Batch',
          batch_charc           TYPE string VALUE '/BatchCharc',
          batch_charc_value     TYPE string VALUE '/BatchCharcValue',
          batch_charc_value_cba TYPE string VALUE '/BatchCharc($keys)/to_BatchCharcValue', "/BatchCharc(Material='{Material}',BatchIdentifyingPlant='{BatchIdentifyingPlant}',Batch='{Batch}',CharcInternalID='{CharcInternalID}')/to_BatchCharcValue

        END OF batch,

        """ Purchase Requisition """
        BEGIN OF purchaserequisition,
          prefix_url TYPE string VALUE '/sap/opu/odata4/sap/API_PURCHASEREQUISITION_2/srvd_a2x/sap/purchaserequisition/0001',
          header     TYPE string VALUE `/PurchaseReqn(PurchaseRequisition='$1')`,
          item       TYPE string VALUE '/PurchaseReqnItem',
          accassgmt  TYPE string VALUE '/PurchaseReqnAcctAssgmt',
          deladd     TYPE string VALUE '/PurchaseReqnDelivAddress',
        END OF purchaserequisition,
        """ Master Inspection Characteric Long Text """
        BEGIN OF mic_longtext,
          prefix_url TYPE string VALUE '/sap/opu/odata/sap/API_MASTERINSPCHARACTERISTIC_SRV',
          header     TYPE string VALUE `/A_InspectionSpecification(InspectionSpecification='$1',InspectionSpecificationVersion='$2',InspectionSpecificationPlant='$3')`, "?$filter=YY1_LongText_ISH ne ''
        END OF mic_longtext,

        BEGIN OF customer_return_delivery,
          prefix_url              TYPE string VALUE '/sap/opu/odata/sap/API_CUSTOMER_RETURNS_DELIVERY_SRV;v=0002',
          returns_delivery_header TYPE string VALUE `/A_ReturnsDeliveryHeader('$1')`,
        END OF customer_return_delivery,

        """ get Bill Of material - BOM
        BEGIN OF bill_of_material,
          prefix_url TYPE string VALUE '/sap/opu/odata/sap/API_BILL_OF_MATERIAL_SRV;v=0002',
          item       TYPE string VALUE `/MaterialBOMItem`,
        END OF bill_of_material,


      END OF gc_s4hc_api.
*  *    New, Updated by TinhNN3/ 15.09.25/ Refactor code API
    DATA go_dest TYPE REF TO if_http_destination.
    DATA gt_connection TYPE zif_api=>tt_service_api.
    DATA gs_connection LIKE LINE OF gt_connection.
    DATA gt_header_fields TYPE if_web_http_request=>name_value_pairs.
    DATA gs_csrf TYPE ty_csrf.

    METHODS __get_access_token
      IMPORTING i_api_url     TYPE string
                i_request     TYPE REF TO if_web_http_request OPTIONAL
      EXPORTING e_csrf        TYPE ty_csrf
                e_http_status TYPE ty_http_status

      RAISING   zcx_core_api_error.

    METHODS __fill_token_and_cookies
      IMPORTING i_api_url     TYPE string
                i_request     TYPE REF TO if_web_http_request
                i_insert      TYPE abap_boolean DEFAULT abap_false
      EXPORTING e_http_status TYPE ty_http_status
      RETURNING VALUE(r)      TYPE REF TO if_web_http_request
      RAISING   zcx_core_api_error.
ENDCLASS.



CLASS ZCL_S4HC_API IMPLEMENTATION.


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


  METHOD get_condition_price_validate.

    TYPES: BEGIN OF ty_struc_response,
             BEGIN OF d,
               results TYPE tt_condition_price_validate,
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


    lv_method = if_web_http_client=>get.
    lv_uri_path_prefix = gc_s4hc_api-condition_price_validate-prefix_url.
    lv_uri_path = |{ lv_uri_path_prefix }{ gc_s4hc_api-condition_price_validate-condition_price_with_para }|.
    REPLACE ALL OCCURRENCES OF '$1' IN lv_uri_path WITH i_condition_type.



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


  METHOD get_condition_price_record.

    TYPES: BEGIN OF ty_struc_response,
             BEGIN OF d,
               results TYPE tt_condition_price_record,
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
    lv_uri_path_prefix = gc_s4hc_api-condition_price_record-prefix_url.
    lv_uri_path = |{ lv_uri_path_prefix }{ gc_s4hc_api-condition_price_record-condition_price_with_para }|.
    REPLACE ALL OCCURRENCES OF '$1' IN lv_uri_path WITH i_condition_type.

*    lv_uri_path = |{ lv_uri_path_prefix }{ gc_s4hc_api-condition_price_validate-condition_price }|.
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


  METHOD get_condition_price_validate_2.
    TYPES: BEGIN OF ty_struc_response,
             BEGIN OF d,
               results TYPE tt_condition_price_validate,
             END OF d,
           END OF ty_struc_response.

    TYPES:
      BEGIN OF ty_st_date,
        zyear  TYPE c LENGTH 4,
        zmonth TYPE c LENGTH 2,
        zdate  TYPE c LENGTH 2,
      END OF ty_st_date.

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
    DATA: l_date TYPE ty_st_date. "zst_sc_date.

    lv_method = if_web_http_client=>get.
    lv_uri_path_prefix = gc_s4hc_api-condition_price_validate-prefix_url.
    lv_uri_path = |{ lv_uri_path_prefix }{ gc_s4hc_api-condition_price_validate-cond_price_with_para_2 }{
                       gc_s4hc_api-cond_price_valid_select-field }{ gc_s4hc_api-cond_price_valid_select-field_2 }|.
    l_date = cl_abap_context_info=>get_system_date( ).
    DATA(lv_date) = |{ l_date-zyear }-{ l_date-zmonth }-{ l_date-zdate }|.
    REPLACE ALL OCCURRENCES OF '$1' IN lv_uri_path WITH 'ZCK1'.
    REPLACE ALL OCCURRENCES OF '$2' IN lv_uri_path WITH 'ZPR0'.
    REPLACE ALL OCCURRENCES OF '$3' IN lv_uri_path WITH lv_date.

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


  METHOD get_condition_price_validity.
    TYPES: BEGIN OF ty_struc_response,
             BEGIN OF d,
               results LIKE e_response,
             END OF d,
           END OF ty_struc_response.

    TYPES:
      BEGIN OF ty_fields_select,
        field_name TYPE string,
      END OF ty_fields_select,
      tt_fields_select TYPE STANDARD TABLE OF ty_fields_select WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_filter,
        field_name TYPE string,
        option     TYPE c LENGTH 2,
        value      TYPE string,
      END OF ty_filter,
      tt_filter TYPE STANDARD TABLE OF ty_filter WITH EMPTY KEY.

  TYPES:
      BEGIN OF ty_st_date,
        zyear  TYPE c LENGTH 4,
        zmonth TYPE c LENGTH 2,
        zdate  TYPE c LENGTH 2,
      END OF ty_st_date.
    DATA lo_request     TYPE REF TO if_web_http_request.
    DATA lo_response    TYPE REF TO if_web_http_response.
    DATA ls_http_status TYPE if_web_http_response=>http_status.
    DATA lv_method      TYPE if_web_http_client=>method.
    DATA lv_uri_path    TYPE string.
    DATA lv_query    TYPE string.
    DATA lv_escape_query    TYPE string.
    DATA lv_uri_path_prefix    TYPE string.
    DATA json_request   TYPE string.
    DATA json_response  TYPE string.
    DATA lt_nmap_req    TYPE /ui2/cl_json=>name_mappings.
    DATA lt_nmap_res    TYPE /ui2/cl_json=>name_mappings.
    DATA: structure_response TYPE ty_struc_response.
    DATA: l_date TYPE ty_st_date. "zst_sc_date.

    DATA lt_filter   TYPE tt_filter.
    DATA lt_select  TYPE tt_fields_select.
    DATA lv_filter   TYPE string.
    DATA lv_select   TYPE string.
    DATA lv_enddate  TYPE string.

    lv_method = if_web_http_client=>get.
    lv_uri_path_prefix = gc_s4hc_api-condition_price_validate-prefix_url.
    lv_uri_path = |{ lv_uri_path_prefix }{ gc_s4hc_api-condition_price_validity-condition_price_validity }|.

    TRY.

        lt_filter = VALUE #(
            ( field_name = 'ConditionType' option = 'eq' value = 'CONDITIONTYPE' )
            ( field_name = 'ConditionValidityEndDate' option = 'eq' value = 'CONDITIONVALIDITYENDDATE' )
        ).

        LOOP AT it_condition INTO DATA(condition).
          "condition-conditiontype
          lv_enddate = zcl_core_util=>dt_format_tsl_to_str(
            EXPORTING
              i_tsl     = CONV #( |{ condition-conditionvalidityenddate }000000| )
              i_pattern = 'YYYY-MM-ddTHH:mm:ss'
          ).

          IF lv_filter IS NOT INITIAL.
            lv_filter = |{ lv_filter } or |.
          ENDIF.
*          IF condition-conditionrecord IS NOT INITIAL.
*            lv_filter = |{ lv_filter }(ConditionRecord eq '{ condition-conditionrecord }' and ConditionValidityEndDate ge datetime'{ cl_web_http_utility=>escape_url( lv_enddate ) }')|.
*          ELSE.
*            lv_filter = |{ lv_filter }(ConditionType eq '{ condition-conditiontype }' and ConditionValidityEndDate ge datetime'{ cl_web_http_utility=>escape_url( lv_enddate ) }')|.
*          ENDIF.
          IF condition-conditionrecord IS NOT INITIAL.
            lv_filter = |{ lv_filter }ConditionRecord eq '{ condition-conditionrecord }'|.
          ELSE.
            lv_filter = |{ lv_filter }ConditionType eq '{ condition-conditiontype }'|.
          ENDIF.
        ENDLOOP.
        lv_filter = |({ lv_filter }) and ConditionValidityEndDate ge datetime'{ cl_web_http_utility=>escape_url( lv_enddate ) }'|.

        lv_select = |ConditionRecord, ConditionValidityStartDate, ConditionValidityEndDate, ConditionType, ConditionApplication, Material, MaterialGroup, |
                 && |SalesOrganization, DistributionChannel, Division, Plant, AdditionalCustomerGroup1, AdditionalCustomerGroup3, CustomerGroup, Customer|.
        lv_query = |$filter={ lv_filter }&$select={ lv_select }|.

        " ---- GET, SET REQUEST
        lo_request = zcl_core_api=>get_request( ).
        lo_request->set_uri_path( i_uri_path = lv_uri_path ).
        lo_request->set_header_fields( i_fields = gt_header_fields ).
        lo_request->set_query( lv_query ).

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

      CATCH zcx_core_api_error zcx_util_error
                  cx_web_message_error INTO DATA(exc).
        e_http_status = VALUE #( code   = '999'
                                 reason = |Exception: { exc->get_longtext( ) }| ).


    ENDTRY.
  ENDMETHOD.


  METHOD get_batch_charc_value.
    TYPES: BEGIN OF ty_struc_response,
             BEGIN OF d,
               results LIKE e_response,
             END OF d,
           END OF ty_struc_response.

    TYPES:
      BEGIN OF ty_fields_select,
        field_name TYPE string,
      END OF ty_fields_select,
      tt_fields_select TYPE STANDARD TABLE OF ty_fields_select WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_filter,
        field_name  TYPE string,
        option      TYPE c LENGTH 2,
        value       TYPE string,
        filter_name TYPE string,
      END OF ty_filter,
      tt_filter TYPE STANDARD TABLE OF ty_filter WITH EMPTY KEY.

    DATA lo_request         TYPE REF TO if_web_http_request.
    DATA lo_response        TYPE REF TO if_web_http_response.
    DATA ls_http_status     TYPE if_web_http_response=>http_status.
    DATA lv_method          TYPE if_web_http_client=>method.
    DATA lv_uri_path        TYPE string.
    DATA lv_query           TYPE string.
    DATA lv_uri_path_prefix TYPE string.
    DATA json_response      TYPE string.
    DATA structure_response TYPE ty_struc_response.

    DATA lt_filter          TYPE tt_filter.
    DATA lv_filter          TYPE string.
    DATA lv_sub_filter      TYPE string.
    DATA lv_select          TYPE string.
    DATA lv_value TYPE string.

    lv_method = if_web_http_client=>get.
    lv_uri_path_prefix = gc_s4hc_api-batch-prefix_url.
    lv_uri_path = |{ lv_uri_path_prefix }{ gc_s4hc_api-batch-batch_charc_value }|.

    TRY.

        lt_filter = VALUE #(
            ( field_name = 'CharcInternalID' filter_name = 'CharcInternalID' option = 'eq' value = '' )  " 830 - Z_SO_NGAY_BIET_TRU_CL
            ( field_name = 'CharcValue' filter_name = 'CharcValue' option = 'ne' value = '' )
            ( field_name = 'CharcValue1' filter_name = 'CharcValue' option = 'ne' value = '0' )
            ( field_name = 'BatchIsMarkedForDeletion' filter_name = 'to_BatchCharc/to_Batch/BatchIsMarkedForDeletion' option = 'eq' value = 'false' )
            ( field_name = 'ClassInternalID' filter_name = 'to_BatchCharc/to_Batch/to_BatchClass/ClassInternalID' option = 'eq' value = '' ) ). " 17 - ZB_BATCH_SX

        " CharcInternalID eq '830' and CharcValue ne '' and to_BatchCharc/to_Batch/BatchIsMarkedForDeletion eq false
        " and to_BatchCharc/to_Batch/to_BatchClass/ClassInternalID eq '17'
        LOOP AT it_condition INTO DATA(condition).

          LOOP AT lt_filter INTO DATA(ls_filter).
            "Default value
            lv_value = ls_filter-value.

            ASSIGN COMPONENT to_upper( ls_filter-field_name ) OF STRUCTURE condition TO FIELD-SYMBOL(<lfs_filter_value>).
            IF <lfs_filter_value> IS ASSIGNED.
              "Value param
              lv_value = <lfs_filter_value>.
              UNASSIGN <lfs_filter_value>.
            ENDIF.

            CONDENSE: lv_value.

            CASE lv_value.
              WHEN 'true' OR 'false'.
              WHEN OTHERS.
                lv_value = |'{ lv_value }'|.
            ENDCASE.

            IF lv_sub_filter IS NOT INITIAL.
              lv_sub_filter = |{ lv_sub_filter } and |.
            ENDIF.

            lv_sub_filter = |{ lv_sub_filter }{ ls_filter-filter_name } { ls_filter-option } { lv_value }|. " CharcInternalID eq 830 and CharcValue ne ''

          ENDLOOP.

          IF lv_filter IS NOT INITIAL.
            lv_filter = |{ lv_filter } or |.
          ENDIF.

          lv_filter = |{ lv_filter }({ lv_sub_filter })|.
        ENDLOOP.

        lv_select = |Material, BatchIdentifyingPlant, Batch, CharcInternalID, CharcValue|.
        lv_query = |$filter={ lv_filter }&$select={ lv_select }|.

        " ---- GET, SET REQUEST
        lo_request = zcl_core_api=>get_request( ).
        lo_request->set_uri_path( i_uri_path = lv_uri_path ).
        lo_request->set_header_fields( i_fields = gt_header_fields ).
        lo_request->set_query( lv_query ).

        " ---- CALL API
        lo_response = zcl_core_api=>execute( i_method = lv_method ).

        " ---- RECEIVER RESPONSE
        json_response = lo_response->get_text( ).
        ls_http_status = lo_response->get_status( ).

        " Parse JSON -> ABAP
        /ui2/cl_json=>deserialize( EXPORTING json        = json_response
                                             pretty_name = /ui2/cl_json=>pretty_mode-pascal_case
*                                             name_mappings = lt_nmap_res
                                   CHANGING  data        = structure_response ).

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
            zcx_util_error
            cx_web_message_error INTO DATA(exc).
        e_http_status = VALUE #( code   = '999'
                                 reason = |Exception: { exc->get_longtext( ) }| ).

    ENDTRY.
  ENDMETHOD.


  METHOD update_batch_charc_value.

    TYPES:
      BEGIN OF ty_batch_charc_value_update,
        charc_value TYPE string,
      END OF ty_batch_charc_value_update.

    DATA lo_request     TYPE REF TO if_web_http_request.
    DATA lo_response    TYPE REF TO if_web_http_response.
    DATA ls_http_status TYPE if_web_http_response=>http_status.
    DATA ls_status_token TYPE if_web_http_response=>http_status.
    DATA lv_method      TYPE if_web_http_client=>method.
    DATA lv_uri_path    TYPE string.
    DATA lv_uri_path_token    TYPE string.
    DATA lv_query    TYPE string.
    DATA lv_escape_query    TYPE string.
    DATA lv_uri_path_prefix    TYPE string.
    DATA json_request   TYPE string.
    DATA json_response  TYPE string.
    DATA key_combine TYPE string.
    DATA structure_request TYPE ty_batch_charc_value_update.


    lv_method = if_web_http_client=>patch.
    lv_uri_path_prefix = gc_s4hc_api-batch-prefix_url.
    lv_uri_path = |{ lv_uri_path_prefix }{ gc_s4hc_api-batch-batch_charc_value }|.

    TRY.
        structure_request-charc_value = is_param-charcvalue.
        CONDENSE structure_request-charc_value.

        key_combine = is_param-__metadata-id.
        REPLACE ALL OCCURRENCES OF PCRE |^.+{ gc_s4hc_api-batch-batch_charc_value }| IN key_combine WITH ``.

        "regex ".*BatchCharcValue
        lv_uri_path = |{ lv_uri_path }{ key_combine }|.

        " ---- GET, SET REQUEST
        lo_request = zcl_core_api=>get_request( ).

        "Process token
        __fill_token_and_cookies(
          EXPORTING
            i_api_url     = lv_uri_path_prefix
            i_request     = lo_request
          IMPORTING
            e_http_status = ls_status_token
        ).
        DATA(hdr1) = lo_request->get_header_fields( ).
        lo_request->set_uri_path( i_uri_path = lv_uri_path ).
        lo_request->set_header_fields( i_fields = gt_header_fields ).
        DATA(hdr2) = lo_request->get_header_fields( ).

*       Stringify ABAP -> JSON
        json_request = /ui2/cl_json=>serialize( data        = structure_request
                                                pretty_name = /ui2/cl_json=>pretty_mode-pascal_case
*                                                name_mappings = lt_nmap_req
                                              ).
        lo_request->set_text( json_request ).

        " ---- CALL API
        lo_response = zcl_core_api=>execute( i_method = lv_method ).

        " ---- RECEIVER RESPONSE
        json_response = lo_response->get_text( ).
        ls_http_status = lo_response->get_status( ).

*       Parse JSON -> ABAP
        /ui2/cl_json=>deserialize( EXPORTING json          = json_response
                                             pretty_name   = /ui2/cl_json=>pretty_mode-pascal_case
*                                             name_mappings = lt_nmap_res
                                   CHANGING  data          = e_response ).


        " ---- PROCESS RESPONSE
        IF ls_http_status-code >= 500.
        ELSE.

        ENDIF.

*        lt_logger = VALUE #( ( ) ).
*        ls_logger_result = logger( EXPORTING it_data   = lt_logger ).
        zcl_core_api=>close_request( ).

        e_http_status = ls_http_status.

      CATCH zcx_core_api_error zcx_util_error
                  cx_web_message_error INTO DATA(exc).
        e_http_status = VALUE #( code   = '999'
                                 reason = |Exception: { exc->get_longtext( ) }| ).


    ENDTRY.
  ENDMETHOD.


  METHOD insert_batch_charc_value.
    TYPES:
      BEGIN OF ty_structure_request,
        charc_value_dependency TYPE string,
        charc_value            TYPE string,
      END OF ty_structure_request,
      BEGIN OF ty_structure_response,
        charc_value_dependency TYPE string,
        charc_value            TYPE string,
      END OF ty_structure_response.


    DATA lo_request     TYPE REF TO if_web_http_request.
    DATA lo_response    TYPE REF TO if_web_http_response.
    DATA ls_http_status TYPE if_web_http_response=>http_status.
    DATA ls_status_token TYPE if_web_http_response=>http_status.
    DATA lv_method      TYPE if_web_http_client=>method.
    DATA lv_uri_path    TYPE string.
    DATA lv_uri_path_token    TYPE string.
    DATA lv_query    TYPE string.
    DATA lv_escape_query    TYPE string.
    DATA lv_uri_path_prefix    TYPE string.
    DATA json_request   TYPE string.
    DATA json_response  TYPE string.
    DATA key_combine TYPE string.
*    DATA structure_request type ty_structure_request.
    DATA structure_request LIKE is_param.


    lv_method = if_web_http_client=>post.
    lv_uri_path_prefix = gc_s4hc_api-batch-prefix_url.
*    lv_uri_path = |{ lv_uri_path_prefix }{ gc_s4hc_api-batch-batch_charc_value_cba }|.
    lv_uri_path = |{ lv_uri_path_prefix }{ gc_s4hc_api-batch-batch_charc_value }|.


    TRY.
        structure_request = CORRESPONDING #( is_param ).
        CONDENSE structure_request-charc_value.
        "(Material='50000006',BatchIdentifyingPlant='',Batch='2222222222',CharcInternalID='830',CharcValuePositionNumber='1')
*        key_combine = |Material='$1',BatchIdentifyingPlant='$2',Batch='$3',CharcInternalID='$4'|.
*        REPLACE ALL OCCURRENCES OF PCRE '$1' IN key_combine WITH is_param-material.
*        REPLACE ALL OCCURRENCES OF PCRE '$2' IN key_combine WITH is_param-batch_identifying_plant.
*        REPLACE ALL OCCURRENCES OF PCRE '$3' IN key_combine WITH is_param-batch.
*        REPLACE ALL OCCURRENCES OF PCRE '$4' IN key_combine WITH is_param-charc_internal_i_d.
*        REPLACE ALL OCCURRENCES OF PCRE '$keys' IN lv_uri_path WITH key_combine.

        " ---- GET, SET REQUEST
        lo_request = zcl_core_api=>get_request( ).

        "Process token
        __fill_token_and_cookies( EXPORTING i_api_url     = lv_uri_path_prefix
                                            i_request     = lo_request
                                            i_insert      = abap_true
                                  IMPORTING e_http_status = ls_status_token ).
        DATA(hdr1) = lo_request->get_header_fields( ).
        lo_request->set_uri_path( i_uri_path = lv_uri_path ).
        lo_request->set_header_fields( i_fields = gt_header_fields ).
        DATA(hdr2) = lo_request->get_header_fields( ).

*       Stringify ABAP -> JSON
        json_request = /ui2/cl_json=>serialize( data        = structure_request
                                                pretty_name = /ui2/cl_json=>pretty_mode-pascal_case
*                                                name_mappings = lt_nmap_req
                                              ).
        lo_request->set_text( json_request ).

        " ---- CALL API
        lo_response = zcl_core_api=>execute( i_method = lv_method ).

        " ---- RECEIVER RESPONSE
        json_response = lo_response->get_text( ).
        ls_http_status = lo_response->get_status( ).

*       Parse JSON -> ABAP
        /ui2/cl_json=>deserialize( EXPORTING json          = json_response
                                             pretty_name   = /ui2/cl_json=>pretty_mode-pascal_case
*                                             name_mappings = lt_nmap_res
                                   CHANGING  data          = e_response ).


        " ---- PROCESS RESPONSE
        IF ls_http_status-code >= 500.
        ELSE.

        ENDIF.

*        lt_logger = VALUE #( ( ) ).
*        ls_logger_result = logger( EXPORTING it_data   = lt_logger ).
        zcl_core_api=>close_request( ).

        e_http_status = ls_http_status.

      CATCH zcx_core_api_error zcx_util_error
                  cx_web_message_error INTO DATA(exc).
        e_http_status = VALUE #( code   = '999'
                                 reason = |Exception: { exc->get_longtext( ) }| ).


    ENDTRY.

  ENDMETHOD.


  METHOD get_mic_longtext.

    TYPES: BEGIN OF ty_struc_response,
             d LIKE e_response,
           END OF ty_struc_response.

    DATA: lv_method      TYPE if_web_http_client=>method,
          ls_http_status TYPE if_web_http_response=>http_status.
    DATA: lv_uri_path_prefix TYPE string,
          lv_uri_path        TYPE string.
    DATA: lo_request  TYPE REF TO if_web_http_request,
          lo_response TYPE REF TO if_web_http_response.
    DATA: json_request  TYPE string,
          json_response TYPE string.
    DATA: structure_response TYPE ty_struc_response.

    lv_method = if_web_http_client=>get.
    lv_uri_path_prefix = gc_s4hc_api-mic_longtext-prefix_url.
    lv_uri_path = |{ lv_uri_path_prefix }{ gc_s4hc_api-mic_longtext-header }|.
    REPLACE ALL OCCURRENCES OF '$1' IN lv_uri_path WITH i_inspspec.
    REPLACE ALL OCCURRENCES OF '$2' IN lv_uri_path WITH i_inspspecver.
    REPLACE ALL OCCURRENCES OF '$3' IN lv_uri_path WITH i_inspspecplant.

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
                                   CHANGING  data          = structure_response ).


        " ---- PROCESS RESPONSE
        IF ls_http_status-code >= 500.
        ELSE.
          e_response = structure_response-d.
        ENDIF.

        zcl_core_api=>close_request( ).

        e_http_status = ls_http_status.
      CATCH zcx_core_api_error
                   cx_web_message_error INTO DATA(exc).
        e_http_status = VALUE #( code   = '999'
                                 reason = |Exception: { exc->get_longtext( ) }| ).
    ENDTRY.
  ENDMETHOD.


  METHOD __get_access_token.
    DATA lo_request     TYPE REF TO if_web_http_request.
    DATA lo_response    TYPE REF TO if_web_http_response.
    DATA ls_http_status TYPE if_web_http_response=>http_status.
    DATA lv_method      TYPE if_web_http_client=>method VALUE if_web_http_client=>get.
    DATA json_response  TYPE string.
    DATA lv_access_token  TYPE string.
    DATA lt_cookies  TYPE if_web_http_request=>cookies.
    TRY.

        " ---- GET, SET REQUEST

        IF i_request IS NOT INITIAL.
          lo_request = i_request.
        ELSE.
          lo_request = zcl_core_api=>get_request( ).
        ENDIF.

        DATA(lt_hdr) = i_request->get_header_fields( ).
        lo_request->set_uri_path( i_uri_path = i_api_url ).
        lo_request->set_header_fields( VALUE #( ( name = 'x-csrf-token'  value = 'fetch' ) ) ).

        " ---- CALL API
        lo_response = zcl_core_api=>execute( i_method = lv_method ).

        " ---- RECEIVER RESPONSE
        json_response = lo_response->get_text( ).
        ls_http_status = lo_response->get_status( ).

        lv_access_token = lo_response->get_header_field( 'x-csrf-token' ).
        lt_cookies      = lo_response->get_cookies( ).


        DATA(lt_hdr1) = i_request->get_header_fields( ).

        gs_csrf = VALUE #(
            access_token = lv_access_token
            cookies = lt_cookies
        ).
        e_csrf = gs_csrf.
        e_http_status = ls_http_status.


        IF i_request IS INITIAL.
          zcl_core_api=>close_request( ).
        ENDIF.
      CATCH zcx_core_api_error zcx_util_error
                  cx_web_message_error INTO DATA(exc).
        e_http_status = VALUE #( code   = '999'
                                 reason = |Exception: { exc->get_longtext( ) }| ).
    ENDTRY.

  ENDMETHOD.


  METHOD get_pr_header.
    DATA: lv_method      TYPE if_web_http_client=>method,
          ls_http_status TYPE if_web_http_response=>http_status.
    DATA: lv_uri_path_prefix TYPE string,
          lv_uri_path        TYPE string.
    DATA: lo_request  TYPE REF TO if_web_http_request,
          lo_response TYPE REF TO if_web_http_response.
    DATA: json_request  TYPE string,
          json_response TYPE string.

    lv_method = if_web_http_client=>get.
    lv_uri_path_prefix = gc_s4hc_api-purchaserequisition-prefix_url.
    lv_uri_path = |{ lv_uri_path_prefix }{ gc_s4hc_api-purchaserequisition-header }|.
    REPLACE ALL OCCURRENCES OF '$1' IN lv_uri_path WITH i_purchasereq.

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
                                   CHANGING  data          = e_response ).


        " ---- PROCESS RESPONSE
        IF ls_http_status-code >= 500.
        ELSE.
*          e_response = structure_response-d-results.
        ENDIF.

        zcl_core_api=>close_request( ).

        e_http_status = ls_http_status.
      CATCH zcx_core_api_error
                   cx_web_message_error INTO DATA(exc).
        e_http_status = VALUE #( code   = '999'
                                 reason = |Exception: { exc->get_longtext( ) }| ).
    ENDTRY.
  ENDMETHOD.


  METHOD update_customer_return_deli.

    TYPES:
      BEGIN OF ty_deli_update,
        yy1_trngthiodapp_dlh TYPE c LENGTH 2,
      END OF ty_deli_update.

    DATA lo_request     TYPE REF TO if_web_http_request.
    DATA lo_response    TYPE REF TO if_web_http_response.
    DATA ls_http_status TYPE if_web_http_response=>http_status.
    DATA ls_status_token TYPE if_web_http_response=>http_status.
    DATA lv_method      TYPE if_web_http_client=>method.
    DATA lv_uri_path    TYPE string.
    DATA lv_uri_path_token    TYPE string.
    DATA lv_query    TYPE string.
    DATA lv_escape_query    TYPE string.
    DATA lv_uri_path_prefix    TYPE string.
    DATA json_request   TYPE string.
    DATA json_response  TYPE string.
    DATA key_combine TYPE string.
    DATA structure_request TYPE ty_deli_update.


    lv_method = if_web_http_client=>patch.
    lv_uri_path_prefix = gc_s4hc_api-customer_return_delivery-prefix_url.
    lv_uri_path = |{ lv_uri_path_prefix }{ gc_s4hc_api-customer_return_delivery-returns_delivery_header }|.

    TRY.
*        structure_request-yy1_trngthiodapp_dlh = i_customer_return_deli-yy1_trngthiodapp_dlh.
        CONDENSE structure_request-yy1_trngthiodapp_dlh.
        REPLACE ALL OCCURRENCES OF '$1' IN lv_uri_path WITH i_customer_return_deli-deliverydocument.

        " ---- GET, SET REQUEST
        lo_request = zcl_core_api=>get_request( ).

        "Process token
        __fill_token_and_cookies(
          EXPORTING
            i_api_url     = lv_uri_path_prefix
            i_request     = lo_request
          IMPORTING
            e_http_status = ls_status_token
        ).
        DATA(hdr1) = lo_request->get_header_fields( ).
        lo_request->set_uri_path( i_uri_path = lv_uri_path ).
        lo_request->set_header_fields( i_fields = gt_header_fields ).
        DATA(hdr2) = lo_request->get_header_fields( ).

*       Stringify ABAP -> JSON
        json_request = /ui2/cl_json=>serialize( data        = structure_request
*                                                pretty_name = /ui2/cl_json=>pretty_mode-pascal_case
                                                name_mappings = VALUE #( ( abap = to_upper( 'YY1_TrngthiODApp_DLH' ) json = 'YY1_TrngthiODApp_DLH' ) )
                                              ).
        lo_request->set_text( json_request ).

        " ---- CALL API
        lo_response = zcl_core_api=>execute( i_method = lv_method ).

        " ---- RECEIVER RESPONSE
        json_response = lo_response->get_text( ).
        ls_http_status = lo_response->get_status( ).



        " ---- PROCESS RESPONSE
        IF ls_http_status-code <> 204.
          " Parse JSON -> ABAP
          /ui2/cl_json=>deserialize( EXPORTING json        = json_response
                                               pretty_name = /ui2/cl_json=>pretty_mode-pascal_case
*                                               name_mappings = lt_nmap_res
                                     CHANGING  data        = e_error ).
          IF e_error IS INITIAL.
            e_error-error-code = ls_http_status-code.
            e_error-error-message-value = ls_http_status-reason.
          ENDIF.

        ELSE.
          " Parse JSON -> ABAP
          /ui2/cl_json=>deserialize( EXPORTING json        = json_response
                                               pretty_name = /ui2/cl_json=>pretty_mode-pascal_case
*                                               name_mappings = lt_nmap_res
                                     CHANGING  data        = e_response ).

        ENDIF.

*        lt_logger = VALUE #( ( ) ).
*        ls_logger_result = logger( EXPORTING it_data   = lt_logger ).
        zcl_core_api=>close_request( ).

        e_http_status = ls_http_status.

      CATCH zcx_core_api_error zcx_util_error
                  cx_web_message_error INTO DATA(exc).
        e_http_status = VALUE #( code   = '999'
                                 reason = |Exception: { exc->get_longtext( ) }| ).


    ENDTRY.

  ENDMETHOD.


  METHOD get_bom.
    TYPES: BEGIN OF ty_struc_response,
             BEGIN OF d,
               results LIKE e_response,
             END OF d,
           END OF ty_struc_response.

    DATA: lv_method      TYPE if_web_http_client=>method,
          ls_http_status TYPE if_web_http_response=>http_status.
    DATA: lv_uri_path_prefix TYPE string,
          lv_uri_path        TYPE string.
    DATA: lo_request  TYPE REF TO if_web_http_request,
          lo_response TYPE REF TO if_web_http_response.
    DATA: json_request  TYPE string,
          json_response TYPE string.
    DATA: structure_response TYPE ty_struc_response.

    lv_method = if_web_http_client=>get.
    lv_uri_path_prefix = gc_s4hc_api-bill_of_material-prefix_url.
    lv_uri_path = |{ lv_uri_path_prefix }{ gc_s4hc_api-bill_of_material-item }|.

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
                                   CHANGING  data          = structure_response ).


        " ---- PROCESS RESPONSE
        IF ls_http_status-code >= 500.
        ELSE.
          e_response = structure_response-d-results.
        ENDIF.

        zcl_core_api=>close_request( ).

        e_http_status = ls_http_status.
      CATCH zcx_core_api_error
                   cx_web_message_error INTO DATA(exc).
        e_http_status = VALUE #( code   = '999'
                                 reason = |Exception: { exc->get_longtext( ) }| ).
    ENDTRY.
  ENDMETHOD.


  METHOD update_batch_charc_value_2.

    TYPES:
      BEGIN OF ty_batch_charc_value_update,
        charc_value TYPE string,
      END OF ty_batch_charc_value_update.

    DATA lo_request     TYPE REF TO if_web_http_request.
    DATA lo_response    TYPE REF TO if_web_http_response.
    DATA ls_http_status TYPE if_web_http_response=>http_status.
    DATA ls_status_token TYPE if_web_http_response=>http_status.
    DATA lv_method      TYPE if_web_http_client=>method.
    DATA lv_uri_path    TYPE string.
    DATA lv_uri_path_token    TYPE string.
    DATA lv_query    TYPE string.
    DATA lv_escape_query    TYPE string.
    DATA lv_uri_path_prefix    TYPE string.
    DATA json_request   TYPE string.
    DATA json_response  TYPE string.
    DATA key_combine TYPE string.
    DATA structure_request TYPE ty_batch_charc_value_update.


    lv_method = if_web_http_client=>patch.
    lv_uri_path_prefix = gc_s4hc_api-batch-prefix_url.
    lv_uri_path = |{ lv_uri_path_prefix }{ gc_s4hc_api-batch-batch_charc_value }|.

    TRY.
        structure_request-charc_value = is_param-charcvalue.
        CONDENSE structure_request-charc_value.

*        key_combine = is_param-__metadata-id.
*        REPLACE ALL OCCURRENCES OF PCRE |^.+{ gc_s4hc_api-batch-batch_charc_value }| IN key_combine WITH ``.

        "(Material='50000006',BatchIdentifyingPlant='',Batch='2222222222',CharcInternalID='830',CharcValuePositionNumber='1')
        key_combine = |(Material='$1',BatchIdentifyingPlant='$2',Batch='$3',CharcInternalID='$4',CharcValuePositionNumber='$5')|.
        REPLACE ALL OCCURRENCES OF '$1' IN key_combine WITH is_param-material.
        REPLACE ALL OCCURRENCES OF '$2' IN key_combine WITH is_param-batchidentifyingplant.
        REPLACE ALL OCCURRENCES OF '$3' IN key_combine WITH is_param-batch.
        REPLACE ALL OCCURRENCES OF '$4' IN key_combine WITH is_param-charcinternalid.
        REPLACE ALL OCCURRENCES OF '$5' IN key_combine WITH is_param-charcvaluepositionnumber.

        "regex ".*BatchCharcValue
        lv_uri_path = |{ lv_uri_path }{ key_combine }|.

        " ---- GET, SET REQUEST
        lo_request = zcl_core_api=>get_request( ).

        "Process token
        __fill_token_and_cookies(
          EXPORTING
            i_api_url     = lv_uri_path_prefix
            i_request     = lo_request
          IMPORTING
            e_http_status = ls_status_token
        ).
        DATA(hdr1) = lo_request->get_header_fields( ).
        lo_request->set_uri_path( i_uri_path = lv_uri_path ).
        lo_request->set_header_fields( i_fields = gt_header_fields ).
        DATA(hdr2) = lo_request->get_header_fields( ).

*       Stringify ABAP -> JSON
        json_request = /ui2/cl_json=>serialize( data        = structure_request
                                                pretty_name = /ui2/cl_json=>pretty_mode-pascal_case
*                                                name_mappings = lt_nmap_req
                                              ).
        lo_request->set_text( json_request ).

        " ---- CALL API
        lo_response = zcl_core_api=>execute( i_method = lv_method ).

        " ---- RECEIVER RESPONSE
        json_response = lo_response->get_text( ).
        ls_http_status = lo_response->get_status( ).

*       Parse JSON -> ABAP
        /ui2/cl_json=>deserialize( EXPORTING json          = json_response
                                             pretty_name   = /ui2/cl_json=>pretty_mode-pascal_case
*                                             name_mappings = lt_nmap_res
                                   CHANGING  data          = e_response ).


        " ---- PROCESS RESPONSE
        IF ls_http_status-code >= 500.
        ELSE.

        ENDIF.

*        lt_logger = VALUE #( ( ) ).
*        ls_logger_result = logger( EXPORTING it_data   = lt_logger ).
        zcl_core_api=>close_request( ).

        e_http_status = ls_http_status.

      CATCH zcx_core_api_error zcx_util_error
                  cx_web_message_error INTO DATA(exc).
        e_http_status = VALUE #( code   = '999'
                                 reason = |Exception: { exc->get_longtext( ) }| ).


    ENDTRY.
  ENDMETHOD.


  METHOD __fill_token_and_cookies.
    DATA lv_uri_path TYPE string.
    DATA ls_http_status TYPE ty_http_status.

    TRY.

        lv_uri_path = i_api_url.

        __get_access_token( i_api_url = lv_uri_path
                            i_request = i_request ).

        DATA(lt_hdr_fields) = i_request->get_header_fields( ).
        "Clear header fields.
*        LOOP AT lt_hdr_fields INTO DATA(ls_hdr_fields).
*          i_request->delete_header_field( name = ls_hdr_fields-name ).
*        ENDLOOP.

        IF gs_csrf IS NOT INITIAL.
          IF i_insert = abap_true.
            i_request->set_header_fields(
                i_fields = VALUE #( ( name = 'x-csrf-token' value = gs_csrf-access_token ) ) ).
          ELSE.
            i_request->set_header_fields(
                i_fields = VALUE #( ( name = 'If-Match' value = '*' )
                                    ( name = 'x-csrf-token' value = gs_csrf-access_token ) ) ).
          ENDIF.

          " Set cookies
          LOOP AT gs_csrf-cookies INTO DATA(ls_cookie).
            i_request->set_cookie( i_name    = ls_cookie-name
                                      i_path    = ls_cookie-path
                                      i_value   = ls_cookie-value
                                      i_domain  = ls_cookie-domain
                                      i_expires = ls_cookie-expires
                                      i_secure  = ls_cookie-secure ).
          ENDLOOP.

          ls_http_status = VALUE #(
              code = 200
              reason = 'OK'
          ).
        ELSE.
          ls_http_status-code = 400.
          ls_http_status-reason = 'gs_csrf is initial'.
        ENDIF.

        e_http_status = ls_http_status.

        RETURN i_request.

      CATCH zcx_core_api_error zcx_util_error
                  cx_web_message_error INTO DATA(exc).
        e_http_status = VALUE #( code   = '999'
                                 reason = |Exception: { exc->get_longtext( ) }| ).
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
