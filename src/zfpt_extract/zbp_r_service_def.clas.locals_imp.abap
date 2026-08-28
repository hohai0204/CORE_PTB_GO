CLASS lhc_serviceatm DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS getdata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR serviceatm~getdata.

ENDCLASS.

CLASS lhc_serviceatm IMPLEMENTATION.

  METHOD getdata.
*    READ ENTITIES OF zr_service_def IN LOCAL MODE
*         ENTITY ServiceAtm
*         ALL FIELDS WITH CORRESPONDING #( keys )
*         RESULT DATA(lt_services).
*
*DELETE lt_services WHERE filename <> ''.
*CHECK lt_services IS NOT INITIAL.
*
*    DATA(ls_service) = lt_services[ 1 ].
*    DATA(lv_data) = ls_service-FileData.
*
*    MODIFY ENTITIES OF zr_service_def IN LOCAL MODE
*    ENTITY ServiceAtm
*    UPDATE FIELDS ( Filename FileData Mimetype )
*    WITH VALUE #( ( %tky =  ls_service-%tky
*                    filename = 'test.xml'
*                    mimetype = 'application/octet-stream'
*                    filedata = lv_data ) )
*    FAILED DATA(lt_f)
*    REPORTED DATA(lt_r).
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zr_service_def DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR service
        RESULT result,
      get_instance_authorizations FOR INSTANCE AUTHORIZATION
        IMPORTING keys REQUEST requested_authorizations FOR service RESULT result,
      get_instance_features FOR INSTANCE FEATURES
        IMPORTING keys REQUEST requested_features FOR service RESULT result.

    METHODS getfile FOR MODIFY
      IMPORTING keys FOR ACTION service~getfile.
    METHODS generatexmlfromddic FOR MODIFY
      IMPORTING keys FOR ACTION service~generatexmlfromddic.
    METHODS earlynumbering_cba_serviceform FOR NUMBERING
      IMPORTING entities FOR CREATE service\_serviceform.
ENDCLASS.

CLASS lhc_zr_service_def IMPLEMENTATION.
  METHOD get_global_authorizations.
  ENDMETHOD.
  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_instance_features.
  ENDMETHOD.

  METHOD getfile.

    DATA:
      lt_fields        TYPE zbp_r_service_def=>tt_fileds,
      lv_instance_name TYPE zr_service_def-servicename,
      lv_root_node     TYPE znode_name,
      ls_file          TYPE zbp_r_service_def=>ty_file.

    DATA:
      lv_message    TYPE string,
      lv_error_flag TYPE abap_boolean.



    DATA create_service TYPE TABLE FOR CREATE zr_service_def.
    DATA create_service_attachment TYPE TABLE FOR CREATE zr_service_def\_serviceattachment.

    READ ENTITIES OF zr_service_def IN LOCAL MODE
         ENTITY service
         ALL FIELDS WITH CORRESPONDING #( keys )
         RESULT DATA(lt_services)
         FAILED failed.

    READ ENTITIES OF zr_service_def IN LOCAL MODE
         ENTITY service BY \_servicefield
         ALL FIELDS WITH CORRESPONDING #( keys )
         RESULT DATA(lt_service_fields)
         FAILED DATA(lt_fields_failed)
         REPORTED DATA(lt_fields_reported).

    lt_fields = VALUE #( FOR ls_service IN lt_service_fields
        (
            name = ls_service-fieldname
            value = COND #( WHEN ls_service-value = 'TRUE' THEN 'X'
                            WHEN ls_service-value = 'FALSE' THEN 'X'
                            ELSE ls_service-value )
        )
    ).
    lv_instance_name = lt_services[ 1 ]-servicename.
    lv_root_node = lt_services[ 1 ]-rootnodename.
    DATA(lw_service) = lt_services[ 1 ].
    zbp_r_service_def=>get_file( EXPORTING it_fields       = lt_fields
                                           i_instance_name = lv_instance_name
                                           i_root_node     = lv_root_node
                                           i_is_draft      = lw_service-isactivedraft
                                 IMPORTING es_file         = ls_file
                                           ev_message      = lv_message
                                           ev_error_flag   = lv_error_flag ).


    create_service = VALUE #( FOR ls_srv IN lt_services
        ( %cid = ls_srv-servicename
         servicename = ls_srv-servicename )
    ).

    DATA lv_xsd_text TYPE string.
    DATA lv_xdp_text TYPE string.
    DATA lv_xml TYPE string.

    lv_xsd_text = xco_cp=>xstring( ls_file-xsd )->as_string( xco_cp_character=>code_page->utf_8 )->value.
    lv_xml = xco_cp=>xstring( ls_file-xml )->as_string( xco_cp_character=>code_page->utf_8 )->value.
*
    DATA: lv_xml_base64 TYPE string,
          lv_xml_text   TYPE string.
    lv_xml_text = lv_xml.
    lv_xml_base64 = cl_web_http_utility=>encode_base64( lv_xml_text ).
*    ls_file-xml = xco_cp=>string( lv_xml_base64 )->as_xstring( xco_cp_binary=>text_encoding->base64 )->value.
*    ls_file-xml = xco_cp=>string( lv_xml )->as_xstring( xco_cp_character=>code_page->utf_8 )->value.


    DATA(lv_mime_type) = 'application/octet-stream'.
    lv_mime_type = 'application/xml'.
    "application/octet-stream "là dữ liệu nhị phân, kh thể view trên trình duyệt, hoặc sử dụng khi bắt buộc tải file
    "text/xml "là dữ liệu dạng text, có thể view trên trình duyệt

*    create_service_attachment = VALUE #( ( %tky    = lt_services[ 1 ]-%tky
*                                           %target = VALUE #( servicename = lv_instance_name
*                                                              ( %cid        = |{ lv_instance_name }_xsd|
*                                                                ext         = 'xsd'
*                                                                FileName    = |{ lv_instance_name }_sample_schema.xsd|
*                                                                MimeType    = lv_mime_type
*                                                                FileData    = ls_file-xsd
*                                                                filecontent = lv_xsd_text )
*                                                              ( %cid        = |{ lv_instance_name }_xml|
*                                                                ext         = 'xml'
*                                                                FileName    = |{ lv_instance_name }_sample_xml_data.xml|
*                                                                MimeType    = lv_mime_type
*                                                                FileData    = lv_test "ls_file-xml
*                                                                filecontent = lv_xml ) ) ) ).
    create_service_attachment = VALUE #( ( %tky    = lt_services[ 1 ]-%tky
                                           %target = VALUE #( servicename = lv_instance_name
                                                              ( %cid        = |{ lv_instance_name }_xsd|
                                                                ext         = 'xsd'
                                                                filename    = |{ lv_instance_name }_sample_schema.xsd|
                                                                mimetype    = lv_mime_type
                                                                filedata    = ls_file-xsd
                                                                filecontent = lv_xsd_text )
                                                              ( %cid        = |{ lv_instance_name }_xml|
                                                                ext         = 'xml'
                                                                filename    = |{ lv_instance_name }_sample_xml_data.xml|
                                                                mimetype    = lv_mime_type
                                                                filedata    = ls_file-xml
                                                                filecontent = lv_xml ) ) ) ).

    CASE lv_error_flag.
      WHEN abap_true.
        failed-service = VALUE #( FOR key IN keys
                                  ( %tky = key-%tky ) ).
        reported-service = VALUE #( FOR key IN keys
                                    ( %tky = key-%tky
                                      %msg = new_message_with_text( text = lv_message ) ) ).

      WHEN abap_false.

        lv_message = |File content .xml, .xsd of Service '{ lv_instance_name }' successfully created.|.

        READ ENTITIES OF zr_service_def IN LOCAL MODE
             ENTITY service BY \_serviceattachment
             ALL FIELDS WITH CORRESPONDING #( keys )
             RESULT DATA(lt_service_attachment)
             " TODO: variable is assigned but never used (ABAP cleaner)
             FAILED DATA(lt_attachment_failed)
             " TODO: variable is assigned but never used (ABAP cleaner)
             REPORTED DATA(lt_attachment_reported).
        IF lt_service_attachment IS NOT INITIAL.
          MODIFY ENTITIES OF zr_service_def IN LOCAL MODE
                 ENTITY serviceatm
                 DELETE FROM VALUE #( FOR ls_srv_atm IN lt_service_attachment
                                      ( %tky = ls_srv_atm-%tky ) )

                 " TODO: variable is assigned but never used (ABAP cleaner)
                 REPORTED DATA(reported_delete)
                 " TODO: variable is assigned but never used (ABAP cleaner)
                 MAPPED DATA(mapped_delete)
                 " TODO: variable is assigned but never used (ABAP cleaner)
                 FAILED DATA(failed_delete).

        ENDIF.

        MODIFY ENTITIES OF zr_service_def IN LOCAL MODE
               ENTITY service
*        create FIELDS ( ServiceName )
*            WITH create_service
               CREATE BY \_serviceattachment
               FIELDS ( ext
                        servicename
                        filename
                        mimetype
                        filedata
                        filecontent
                        )
               WITH create_service_attachment

               " TODO: variable is assigned but never used (ABAP cleaner)
               REPORTED DATA(reported_create)
               " TODO: variable is assigned but never used (ABAP cleaner)
               MAPPED DATA(mapped_create)
               " TODO: variable is assigned but never used (ABAP cleaner)
               FAILED DATA(failed_create).

        reported-service = VALUE #( FOR key IN keys
                                    ( %tky = key-%tky
                                      %msg = new_message_with_text( text = lv_message severity = if_abap_behv_message=>severity-success )
                                      %action-getfile = if_abap_behv=>mk-on
                                    ) ).
*        result = VALUE #( FOR log IN lt_services
*                          ( %tky   = log-%tky
*                            %param = log ) ).

    ENDCASE.

  ENDMETHOD.

  METHOD earlynumbering_cba_serviceform.
*    servicename = ls_entity-servicename
    DATA(ls_target) = entities[ 1 ]-%target[ 1 ].
    ls_target-uuid = xco_cp=>uuid( )->value.
    APPEND CORRESPONDING #( ls_target ) TO mapped-serviceform.
  ENDMETHOD.

  METHOD generatexmlfromddic.
    DATA lv_service_name     TYPE zr_service_def-servicename.
    DATA lv_mime_type        TYPE string VALUE 'application/xml'.
    DATA lv_filedata         TYPE xstring.

    DATA create_service_form TYPE TABLE FOR CREATE zr_service_def\_serviceform.
    DATA update_service_form TYPE TABLE FOR UPDATE zr_service_def\\serviceform.

    READ ENTITIES OF zr_service_def IN LOCAL MODE
         ENTITY service
         ALL FIELDS WITH CORRESPONDING #( keys )
         RESULT DATA(lt_services)
*         ENTITY service BY \_serviceform
*         ALL FIELDS WITH CORRESPONDING #( keys )
*         RESULT DATA(lt_service_forms)
         " TODO: variable is assigned but never used (ABAP cleaner)
         FAILED DATA(lt_failed)
         " TODO: variable is assigned but never used (ABAP cleaner)
         REPORTED DATA(lt_reported).

    LOOP AT lt_services INTO DATA(ls_service).

      CLEAR lv_filedata.
      lv_service_name = ls_service-servicename.

      IF ls_service-typename IS INITIAL.
        APPEND VALUE #( %tky              = ls_service-%tky
                        %state_area       = 'VALIDATE_TYPENAME'
                        %msg              = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                                                   text     = |Nhập Type Name| )
                        %element-typename = if_abap_behv=>mk-on )
               TO reported-service.
        APPEND VALUE #( %tky = ls_service-%tky )
               TO failed-service.
        CONTINUE.
      ENDIF.

      TRY.
          DATA(data_string) = zcl_core_util=>abaptype2xml( i_tabtype_name = CONV #( ls_service-typename )
                                                     i_rows         = 2
                                                     i_fill_dummy   = abap_false ).
*            data_string = |<?xml version="1.0" encoding="utf-8"?>{ data_string }|.
          lv_filedata =  xco_cp=>string( data_string )->as_xstring( xco_cp_character=>code_page->utf_8 )->value.
        CATCH zcx_util_error.
          " handle exception
          CONTINUE.
      ENDTRY.

      IF lv_filedata IS INITIAL.
        CONTINUE.
      ENDIF.

      READ ENTITIES OF zr_service_def IN LOCAL MODE
           ENTITY service BY \_serviceform
           ALL FIELDS WITH VALUE #( ( CORRESPONDING #( ls_service ) ) )
           RESULT DATA(lt_service_forms).

      IF lt_service_forms IS NOT INITIAL.
*        APPEND VALUE #( %tky    = ls_service-%tky
*                                               %target = VALUE #( servicename = lv_service_name
*                                                                  ( %cid        = |{ sy-index }|
*                                                                    filename    = |{ ls_service-typename }_sample_data.xml|
*                                                                    mimetype    = lv_mime_type
*                                                                    filedata    = ls_file-xsd
*                                                                    note = lv_xsd_text )
*                                                                   ) ) TO create_service_form.

        APPEND VALUE #( %tky     = lt_service_forms[ 1 ]-%tky
                        filename = |{ ls_service-typename }_sample_data.xml|
                        mimetype = lv_mime_type
                        filedata = lv_filedata
                        note     = |Generate DDIC Type to XML ({ ls_service-typename })| )

               TO update_service_form.
      ELSE.
        APPEND VALUE #( %tky    = ls_service-%tky
                        %target = VALUE #( servicename = lv_service_name
                                           ( %cid     = |{ sy-index }|
                                             filename = |{ ls_service-typename }_sample_data.xml|
                                             mimetype = lv_mime_type
                                             filedata = lv_filedata
                                             note     = |Generate DDIC Type to XML ({ ls_service-typename })| ) ) )
               TO create_service_form.
      ENDIF.
    ENDLOOP.

    IF create_service_form IS NOT INITIAL.
      MODIFY ENTITIES OF zr_service_def IN LOCAL MODE
             ENTITY service
             CREATE BY \_serviceform
             FIELDS ( filename
                      mimetype
                      filedata
                      note )
             WITH create_service_form

             " TODO: variable is assigned but never used (ABAP cleaner)
             REPORTED DATA(reported_create)
             " TODO: variable is assigned but never used (ABAP cleaner)
             MAPPED DATA(mapped_create)
             " TODO: variable is assigned but never used (ABAP cleaner)
             FAILED DATA(failed_create).
    ENDIF.

    IF update_service_form IS NOT INITIAL.
      MODIFY ENTITIES OF zr_service_def IN LOCAL MODE
             ENTITY serviceform
             UPDATE FIELDS ( filename
                      mimetype
                      filedata
                      note )
             WITH update_service_form

             " TODO: variable is assigned but never used (ABAP cleaner)
             REPORTED DATA(reported_update)
             " TODO: variable is assigned but never used (ABAP cleaner)
             MAPPED DATA(mapped_update)
             " TODO: variable is assigned but never used (ABAP cleaner)
             FAILED DATA(failed_update).

    ENDIF.
  ENDMETHOD.

ENDCLASS.
