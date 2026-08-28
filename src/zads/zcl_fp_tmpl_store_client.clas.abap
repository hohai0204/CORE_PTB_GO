CLASS zcl_fp_tmpl_store_client DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    DATA:
      mo_http_destination TYPE REF TO if_http_destination,
      mv_client           TYPE REF TO if_web_http_client.
    TYPES :
      BEGIN OF ty_schema_body,
        xsd_schema  TYPE xstring,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body,
      BEGIN OF ty_schema_body_in,
        xsd_schema  TYPE string,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body_in,
      BEGIN OF ty_version_history,
        version_object_id      TYPE string,
        version_number         TYPE string,
        is_latest_version      TYPE abap_boolean,
        last_modification_date TYPE string,
      END OF ty_version_history,
      tt_versions TYPE STANDARD TABLE OF ty_version_history WITH KEY version_object_id,
      BEGIN OF ty_meta_template,
        object_id              TYPE string,
        version_number         TYPE string,
        is_latest_version      TYPE abap_boolean,
        content_length         TYPE string,
        mime_type              TYPE string,
        creation_date          TYPE string,
        last_modification_date TYPE string,
        managed_by             TYPE string,
      END OF ty_meta_template,
      BEGIN OF ty_template_body,
        xdp_template        TYPE xstring,
        template_name       TYPE c LENGTH 30,
        description         TYPE c LENGTH 280,
        note                TYPE c LENGTH 280,
        locale              TYPE c LENGTH 6,
        language            TYPE c LENGTH 280,
        master_language     TYPE c LENGTH 280,
        business_area       TYPE c LENGTH 280,
        business_department TYPE c LENGTH 280,
        meta_data           TYPE ty_meta_template,
        versions            TYPE tt_versions,
      END OF ty_template_body,
      BEGIN OF ty_template_body_in,
        xdp_template        TYPE string,
        template_name       TYPE c LENGTH 30,
        description         TYPE c LENGTH 280,
        note                TYPE c LENGTH 280,
        locale              TYPE c LENGTH 6,
        language            TYPE c LENGTH 280,
        master_language     TYPE c LENGTH 280,
        business_area       TYPE c LENGTH 280,
        business_department TYPE c LENGTH 280,
      END OF ty_template_body_in,
      tt_templates TYPE STANDARD TABLE OF ty_template_body WITH KEY template_name,
      BEGIN OF ty_meta_form,
        creation_date          TYPE abp_creation_tstmpl,
        last_modification_date TYPE abp_lastchange_tstmpl,
        managed_by             TYPE string,
      END OF ty_meta_form,
      BEGIN OF ty_form_body,
        form_name   TYPE c LENGTH 30,
        description TYPE c LENGTH 280,
        note        TYPE c LENGTH 280,
        meta_data   TYPE ty_meta_form,
        templates   TYPE tt_templates,
      END OF ty_form_body,
      tt_forms TYPE STANDARD TABLE OF ty_form_body WITH KEY form_name.
    TYPES: BEGIN OF ty_abap_template,
             form_name         TYPE string,
             template_name     TYPE string,
             version_number    TYPE string,
             language          TYPE string,
             note              TYPE string,
             tcode             TYPE string,
             xdp_template      TYPE xstring,
             is_latest_version TYPE abap_boolean,
           END OF ty_abap_template.
    METHODS:
      constructor
        IMPORTING
          iv_use_destination_service TYPE abap_boolean DEFAULT abap_false
          iv_name                    TYPE string OPTIONAL
          iv_service_instance_name   TYPE string OPTIONAL
        RAISING
          zcx_fp_tmpl_store_error,
      list_forms
        IMPORTING
                  iv_limit        TYPE i DEFAULT 10
                  iv_offset       TYPE i DEFAULT 0
        RETURNING VALUE(rt_forms) TYPE tt_forms
        RAISING
                  zcx_fp_tmpl_store_error,
      get_form_by_name
        IMPORTING
                  iv_name        TYPE string
        RETURNING VALUE(rs_form) TYPE ty_form_body
        RAISING
                  zcx_fp_tmpl_store_error,
      list_templates
        IMPORTING
                  iv_form_name           TYPE string
                  iv_locale              TYPE string OPTIONAL
                  iv_language            TYPE string OPTIONAL
                  iv_template_name       TYPE string OPTIONAL
                  iv_master_language     TYPE string OPTIONAL
                  iv_business_area       TYPE string OPTIONAL
                  iv_business_department TYPE string OPTIONAL
                  iv_limit               TYPE i DEFAULT 10
                  iv_offset              TYPE i DEFAULT 0
        RETURNING VALUE(rt_templates)    TYPE tt_templates
        RAISING
                  zcx_fp_tmpl_store_error,
      get_template_history_by_name
        IMPORTING
                  iv_form_name       TYPE string
                  iv_template_name   TYPE string
        RETURNING VALUE(rt_versions) TYPE tt_versions
        RAISING
                  zcx_fp_tmpl_store_error,
      get_template_by_name
        IMPORTING
                  iv_get_binary      TYPE abap_boolean DEFAULT abap_false
                  iv_form_name       TYPE string
                  iv_template_name   TYPE string
        RETURNING VALUE(rs_template) TYPE ty_template_body
        RAISING
                  zcx_fp_tmpl_store_error,
      get_template_by_id
        IMPORTING
                  iv_form_name       TYPE string
                  iv_object_id       TYPE string
        RETURNING VALUE(rs_template) TYPE ty_template_body
        RAISING
                  zcx_fp_tmpl_store_error,
      get_schema_history_by_name
        IMPORTING
                  iv_form_name       TYPE string
        RETURNING VALUE(rt_versions) TYPE tt_versions
        RAISING
                  zcx_fp_tmpl_store_error,
      get_schema_by_name
        IMPORTING
                  iv_get_binary    TYPE abap_boolean DEFAULT abap_false
                  iv_form_name     TYPE string
        RETURNING VALUE(rs_schema) TYPE ty_schema_body
        RAISING
                  zcx_fp_tmpl_store_error,
      get_schema_by_id
        IMPORTING
                  iv_form_name     TYPE string
                  iv_object_id     TYPE string
        RETURNING VALUE(rs_schema) TYPE ty_schema_body
        RAISING
                  zcx_fp_tmpl_store_error,
      set_form
        IMPORTING
          iv_form_name TYPE string
          is_form      TYPE ty_form_body
        RAISING
          zcx_fp_tmpl_store_error,
      set_template
        IMPORTING
          iv_template_name TYPE string
          iv_form_name     TYPE string
          is_template      TYPE ty_template_body
        RAISING
          zcx_fp_tmpl_store_error,
      set_schema
        IMPORTING
          iv_form_name TYPE string
          is_data      TYPE ty_schema_body
        RAISING
          zcx_fp_tmpl_store_error,
      delete_form
        IMPORTING
          iv_form_name TYPE string
        RAISING
          zcx_fp_tmpl_store_error,
      delete_template_in_form
        IMPORTING
          iv_form_name     TYPE string
          iv_template_name TYPE string
        RAISING
          zcx_fp_tmpl_store_error,
      delete_schema_in_form
        IMPORTING
          iv_form_name TYPE string
        RAISING
          zcx_fp_tmpl_store_error.

    METHODS:
      get_template_by_tcode
        IMPORTING
                  iv_tcode           TYPE string
        RETURNING VALUE(rs_template) TYPE ty_abap_template
        RAISING
                  zcx_fp_tmpl_store_error.

  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA:
      mv_use_dest_srv  TYPE abap_boolean,
      mv_name          TYPE string,
      mv_instance_name TYPE string.

    CONSTANTS: BEGIN OF mc_communication,
                 service_instance_name TYPE string VALUE 'ZSCE_ADSTEMPLSTORE', "comm _scenario
               END OF mc_communication.

    METHODS:
      __close_request,
      __conv_path
        IMPORTING
                  iv_path        TYPE string
        RETURNING VALUE(rv_path) TYPE string,
      __get_request
        RETURNING VALUE(ro_request) TYPE REF TO if_web_http_request,
      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data,
      __execute
        IMPORTING
                  i_method           TYPE if_web_http_client=>method
                  i_expect           TYPE i DEFAULT 200
        RETURNING VALUE(ro_response) TYPE REF TO if_web_http_response
        RAISING
                  zcx_fp_tmpl_store_error.

ENDCLASS.



CLASS ZCL_FP_TMPL_STORE_CLIENT IMPLEMENTATION.


  METHOD constructor.
    mv_use_dest_srv = iv_use_destination_service.
    mv_instance_name = iv_service_instance_name.
    mv_name = iv_name.


    "TinhNN3/ 10.07.25/ Add default value for service instance name
    IF mv_instance_name IS INITIAL.
      mv_instance_name = mc_communication-service_instance_name.
    ENDIF.

*    TRY.
*        mv_use_dest_srv = iv_use_destination_service.
*        mv_instance_name = iv_service_instance_name.
*        mv_name = iv_name.
*
*        IF iv_use_destination_service = abap_true.
*          mo_http_destination = cl_http_destination_provider=>create_by_cloud_destination(
*            i_service_instance_name = CONV #( mv_instance_name )
*            i_name                  = mv_name
*            i_authn_mode            = if_a4c_cp_service=>service_specific
*          ).
*        ELSE.
*          mo_http_destination = cl_http_destination_provider=>create_by_comm_arrangement(
*            comm_scenario           = CONV #( mv_instance_name )
*          ).
*        ENDIF.
*        mv_client = cl_web_http_client_manager=>create_by_http_destination( mo_http_destination ).
*      CATCH
*        cx_web_http_client_error INTO DATA(x).
*        DATA(message) = x->get_text( ).
*      CATCH
*      cx_http_dest_provider_error INTO DATA(x2).
*        message = x2->get_text( ).
*        RAISE EXCEPTION TYPE zcx_fp_tmpl_store_error
*          EXPORTING
*            textid = zcx_fp_tmpl_store_error=>setup_not_complete.
*    ENDTRY.
  ENDMETHOD.


  METHOD delete_form.
    DATA(lo_request) = __get_request( ).
    lo_request->set_uri_path( __conv_path( |/v1/forms/{ iv_form_name }| ) ).
    DATA(lo_response) = __execute(
      i_method = if_web_http_client=>delete
      i_expect = 200
    ).
    __close_request(  ).
  ENDMETHOD.


  METHOD delete_schema_in_form.
    DATA(ls_schema) = me->get_schema_by_name(
      iv_form_name = iv_form_name
      iv_get_binary = abap_false
    ).

    DATA(lo_request) = __get_request( ).
    lo_request->set_uri_path( __conv_path( |/v1/forms/{ iv_form_name }/schema/{ ls_schema-schema_name }| ) ).
    lo_request->set_query( |allVersions=true| ).
    DATA(lo_response) = __execute(
      i_method = if_web_http_client=>delete
      i_expect = 200
    ).
    __close_request(  ).
  ENDMETHOD.


  METHOD delete_template_in_form.
    DATA(lo_request) = __get_request( ).
    lo_request->set_uri_path( __conv_path( |/v1/forms/{ iv_form_name }| ) ).
    DATA(lo_response) = __execute(
      i_method = if_web_http_client=>delete
      i_expect = 200
    ).
    __close_request(  ).
  ENDMETHOD.


  METHOD get_form_by_name.
    DATA(lo_request) = __get_request( ).
    lo_request->set_uri_path( __conv_path( |/v1/forms/{ iv_name }| ) ).
*    lo_request->set_query( |formData| ).
    DATA(lo_response) = __execute(
      i_method = if_web_http_client=>get
      i_expect = 200
    ).

    DATA lr_data TYPE REF TO data.
    lr_data = /ui2/cl_json=>generate(
      json = lo_response->get_text( )
      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
    ).

    IF lr_data IS BOUND.
      ASSIGN lr_data->* TO FIELD-SYMBOL(<data>).
      __json2abap(
        EXPORTING
          ir_input_data = <data>
        CHANGING
          cr_abap_data = rs_form
      ).

    ENDIF.
    __close_request(  ).
  ENDMETHOD.


  METHOD get_schema_by_id.
    DATA(lo_request) = __get_request( ).
    lo_request->set_uri_path( __conv_path( |/v1/forms/{ iv_form_name }/schema/{ iv_object_id }| ) ).
    lo_request->set_query( |select=xsdSchema,schemaData&isObjectId=true| ).

    DATA(lo_response) = __execute(
      i_method = if_web_http_client=>get
      i_expect = 200
    ).

    DATA(lv_json_response) = lo_response->get_text( ).
    DATA lr_data TYPE REF TO data.
    lr_data = /ui2/cl_json=>generate(
      json = lv_json_response
      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
    ).

    IF lr_data IS BOUND.
      ASSIGN lr_data->* TO FIELD-SYMBOL(<data>).
      __json2abap(
        EXPORTING
          ir_input_data = <data>
        CHANGING
          cr_abap_data = rs_schema
      ).
    ENDIF.
    __close_request(  ).
  ENDMETHOD.


  METHOD get_schema_by_name.
    DATA(lo_request) = __get_request( ).
    lo_request->set_uri_path( __conv_path( |/v1/forms/{ iv_form_name }| ) ).
    IF iv_get_binary = abap_true.
      lo_request->set_query( |select=schemaData,xsdSchema| ).
    ELSE.
      lo_request->set_query( |select=schemaData| ).
    ENDIF.

    DATA(lo_response) = __execute(
      i_method = if_web_http_client=>get
      i_expect = 200
    ).

    DATA(lv_json_response) = lo_response->get_text( ).
    DATA lr_data TYPE REF TO data.
    lr_data = /ui2/cl_json=>generate(
      json = lv_json_response
      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
    ).

    IF lr_data IS BOUND.
      ASSIGN lr_data->* TO FIELD-SYMBOL(<data>).

      ASSIGN COMPONENT 'SCHEMA' OF STRUCTURE <data> TO FIELD-SYMBOL(<schema>).

      IF <schema> IS ASSIGNED.
        __json2abap(
          EXPORTING
            ir_input_data = <schema>->*
          CHANGING
            cr_abap_data = rs_schema
        ).
      ELSE.
        RAISE EXCEPTION TYPE zcx_fp_tmpl_store_error
          EXPORTING
            mv_http_status_code = 404
            mv_http_reason      = 'No schema maintained for form'
            textid              = zcx_fp_tmpl_store_error=>data_error.
      ENDIF.

    ENDIF.
    __close_request(  ).
  ENDMETHOD.


  METHOD get_schema_history_by_name.
    DATA(ls_schema) = me->get_schema_by_name(
      iv_form_name = iv_form_name
      iv_get_binary = abap_false
    ).
    DATA(lo_request) = __get_request( ).
    lo_request->set_uri_path( __conv_path( |/v1/forms/{ iv_form_name }/schema/{ ls_schema-schema_name }| ) ).
    lo_request->set_query( |select=schemaData,schemaVersions| ).

    DATA(lo_response) = __execute(
      i_method = if_web_http_client=>get
      i_expect = 200
    ).

    DATA(lv_json_response) = lo_response->get_text( ).
    DATA lr_data TYPE REF TO data.
    lr_data = /ui2/cl_json=>generate(
      json = lv_json_response
      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
    ).

    IF lr_data IS BOUND.
      FIELD-SYMBOLS: <versions> TYPE STANDARD TABLE.

      ASSIGN lr_data->* TO FIELD-SYMBOL(<data>).
      ASSIGN COMPONENT `VERSIONS` OF STRUCTURE <data> TO <versions>.

      LOOP AT <versions> ASSIGNING FIELD-SYMBOL(<version>).
        DATA ls_version TYPE ty_version_history.

        __json2abap(
          EXPORTING
            ir_input_data = <version>->*
          CHANGING
            cr_abap_data = ls_version
        ).

        APPEND ls_version TO rt_versions.
      ENDLOOP.

    ENDIF.
    __close_request(  ).
  ENDMETHOD.


  METHOD get_template_by_id.
    DATA(lo_request) = __get_request( ).
    lo_request->set_uri_path( __conv_path( |/v1/forms/{ iv_form_name }/templates/{ iv_object_id }| ) ).
    lo_request->set_query( |select=xdpTemplate,templateData&isObjectId=true| ).

    DATA(lo_response) = __execute(
      i_method = if_web_http_client=>get
      i_expect = 200
    ).

    DATA(lv_json_response) = lo_response->get_text( ).
    DATA lr_data TYPE REF TO data.
    lr_data = /ui2/cl_json=>generate(
      json = lv_json_response
      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
    ).

    IF lr_data IS BOUND.
      ASSIGN lr_data->* TO FIELD-SYMBOL(<data>).
      __json2abap(
          EXPORTING
            ir_input_data = <data>->*
          CHANGING
            cr_abap_data = rs_template
      ).
    ENDIF.
    __close_request(  ).
  ENDMETHOD.


  METHOD get_template_by_name.

    DATA(lo_request) = __get_request( ).
    lo_request->set_uri_path( __conv_path( |/v1/forms/{ iv_form_name }/templates/{ iv_template_name }| ) ).
    IF iv_get_binary = abap_true.
      lo_request->set_query( |select=xdpTemplate,templateData| ).
    ELSE.
      lo_request->set_query( |select=templateData| ).
    ENDIF.
    DATA(lo_response) = __execute(
      i_method = if_web_http_client=>get
      i_expect = 200
    ).

    DATA(lv_json_response) = lo_response->get_text( ).
    DATA lr_data TYPE REF TO data.
    lr_data = /ui2/cl_json=>generate(
      json = lv_json_response
      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
    ).

    IF lr_data IS BOUND.
      ASSIGN lr_data->* TO FIELD-SYMBOL(<data>).
      __json2abap(
          EXPORTING
            ir_input_data = <data>
          CHANGING
            cr_abap_data = rs_template
      ).
    ENDIF.
    __close_request(  ).
  ENDMETHOD.


  METHOD get_template_history_by_name.
    DATA(lo_request) = __get_request( ).
    lo_request->set_uri_path( __conv_path( |/v1/forms/{ iv_form_name }/templates/{ iv_template_name }| ) ).
    lo_request->set_query( |select=templateData,templateVersions| ).

    DATA(lo_response) = __execute(
      i_method = if_web_http_client=>get
      i_expect = 200
    ).

    DATA(lv_json_response) = lo_response->get_text( ).
    DATA lr_data TYPE REF TO data.
    lr_data = /ui2/cl_json=>generate(
      json = lv_json_response
      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
    ).

    IF lr_data IS BOUND.
      FIELD-SYMBOLS: <versions> TYPE STANDARD TABLE.

      ASSIGN lr_data->* TO FIELD-SYMBOL(<data>).
      ASSIGN COMPONENT `VERSIONS` OF STRUCTURE <data> TO <versions>.

      LOOP AT <versions> ASSIGNING FIELD-SYMBOL(<version>).
        DATA ls_version TYPE ty_version_history.

        __json2abap(
          EXPORTING
            ir_input_data = <version>->*
          CHANGING
            cr_abap_data = ls_version
        ).

        APPEND ls_version TO rt_versions.
      ENDLOOP.

    ENDIF.
    __close_request(  ).
  ENDMETHOD.


  METHOD list_forms.
    DATA(lo_request) = __get_request( ).
    lo_request->set_uri_path( __conv_path( |/v1/forms| ) ).
    lo_request->set_query( |limit={ iv_limit }&offset={ iv_offset }&select=formData| ).

    DATA(lo_response) = __execute(
      i_method = if_web_http_client=>get
      i_expect = 200
    ).

    DATA(lv_json_response) = lo_response->get_text( ).
    DATA lr_data TYPE REF TO data.
    lr_data = /ui2/cl_json=>generate(
      json = lv_json_response
      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
    ).

    IF lr_data IS BOUND.
      FIELD-SYMBOLS:
         <data> TYPE ANY TABLE.

      ASSIGN lr_data->* TO <data>.

      LOOP AT <data> ASSIGNING FIELD-SYMBOL(<form>).
        DATA ls_form TYPE ty_form_body.

        __json2abap(
          EXPORTING
            ir_input_data = <form>->*
          CHANGING
            cr_abap_data = ls_form
        ).

        APPEND ls_form TO rt_forms.
      ENDLOOP.
    ENDIF.
    __close_request(  ).
  ENDMETHOD.


  METHOD list_templates.
    DATA(lo_request) = __get_request( ).
    DATA(lv_query) = |select=templateData&limit={ iv_limit }&offset={ iv_offset }|.
    IF iv_business_area IS NOT INITIAL.
      lv_query = lv_query && |&businessArea={ iv_business_area }|.
    ENDIF.

    IF iv_business_department IS NOT INITIAL.
      lv_query = lv_query && |&businessDepartment={ iv_business_department }|.
    ENDIF.

    IF iv_language IS NOT INITIAL.
      lv_query = lv_query && |&language={ iv_language }|.
    ENDIF.

    IF iv_locale IS NOT INITIAL.
      lv_query = lv_query && |&locale={ iv_locale }|.
    ENDIF.

    IF iv_master_language IS NOT INITIAL.
      lv_query = lv_query && |&masterLanguage={ iv_master_language }|.
    ENDIF.

    IF iv_template_name IS NOT INITIAL.
      lv_query = lv_query && |&templateName={ iv_template_name }|.
    ENDIF.

    lo_request->set_uri_path( __conv_path( |/v1/forms/{ iv_form_name }/templates| ) ).
    lo_request->set_query( |limit={ iv_limit }&offset={ iv_offset }&select=formData| ).

    DATA(lo_response) = __execute(
      i_method = if_web_http_client=>get
      i_expect = 200
    ).

    DATA(lv_json_response) = lo_response->get_text( ).
    DATA lr_data TYPE REF TO data.
    lr_data = /ui2/cl_json=>generate(
      json = lv_json_response
      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
    ).

    IF lr_data IS BOUND.
      FIELD-SYMBOLS: <data> TYPE ANY TABLE.

      ASSIGN lr_data->* TO <data>.

      LOOP AT <data> ASSIGNING FIELD-SYMBOL(<template>).
        DATA ls_template TYPE ty_template_body.

        __json2abap(
          EXPORTING
            ir_input_data = <template>->*
          CHANGING
            cr_abap_data = ls_template
        ).

        APPEND ls_template TO rt_templates.

      ENDLOOP.
    ENDIF.
    __close_request(  ).
  ENDMETHOD.


  METHOD set_form.
    DATA(lv_exists) = abap_false.

    TRY.
        me->get_form_by_name( iv_name = iv_form_name ).
        lv_exists = abap_true.
      CATCH zcx_fp_tmpl_store_error INTO DATA(lo_data_error).
        IF lo_data_error->mv_http_status_code <> 404.
          RAISE EXCEPTION lo_data_error.
        ENDIF.
    ENDTRY.

    DATA(lo_request) = __get_request( ).
    IF lv_exists = abap_true.
      lo_request->set_uri_path( __conv_path( |/v1/forms/{ iv_form_name }| ) ).
    ELSE.
      lo_request->set_uri_path( __conv_path( |/v1/forms| ) ).
    ENDIF.

    DATA(lv_json) = /ui2/cl_json=>serialize(
      data = is_form
      compress = abap_true
      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
    ).

    lo_request->append_text(
        EXPORTING
          data   = lv_json
    ).

    IF lv_exists = abap_true.
      __execute(
        i_method = if_web_http_client=>put
      ).
    ELSE.
      __execute(
        i_method = if_web_http_client=>post
      ).
    ENDIF.
    __close_request(  ).
  ENDMETHOD.


  METHOD set_schema.
    DATA(lv_exists) = abap_false.

    TRY.
        DATA(ls_schema) = me->get_schema_by_name(
          iv_form_name = iv_form_name
          iv_get_binary = abap_false
        ).
        lv_exists = abap_true.
      CATCH zcx_fp_tmpl_store_error INTO DATA(lo_data_error).
        IF lo_data_error->mv_http_status_code <> 404.
          RAISE EXCEPTION lo_data_error.
        ENDIF.
    ENDTRY.

    DATA(lo_request) = __get_request( ).
    IF lv_exists = abap_true.
      lo_request->set_uri_path( __conv_path( |/v1/forms/{ iv_form_name }/schema/{ ls_schema-schema_name }| ) ).
    ELSE.
      lo_request->set_uri_path( __conv_path( |/v1/forms/{ iv_form_name }/schema| ) ).
    ENDIF.

    DATA(ls_body) = VALUE ty_schema_body_in(
      note = is_data-note
      schema_name = is_data-schema_name
      xsd_schema = cl_web_http_utility=>encode_base64( cl_web_http_utility=>decode_utf8( is_data-xsd_schema ) )
    ).

    DATA(lv_json) = /ui2/cl_json=>serialize(
      data = ls_body
      compress = abap_true
      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
    ).

    lo_request->append_text(
        EXPORTING
          data   = lv_json
    ).

    IF lv_exists = abap_true.
      __execute(
        i_method = if_web_http_client=>put
      ).
    ELSE.
      __execute(
        i_method = if_web_http_client=>post
      ).
    ENDIF.
    __close_request(  ).
  ENDMETHOD.


  METHOD set_template.
    DATA(lv_exists) = abap_false.

    TRY.
        DATA(lv_template) = me->get_template_by_name(
          iv_form_name = iv_form_name
          iv_get_binary = abap_false
          iv_template_name = iv_template_name
        ).
        lv_exists = abap_true.
      CATCH zcx_fp_tmpl_store_error INTO DATA(lo_data_error).
        IF lo_data_error->mv_http_status_code <> 404.
          RAISE EXCEPTION lo_data_error.
        ENDIF.
    ENDTRY.

    DATA(lo_request) = __get_request( ).
    IF lv_exists = abap_true.
      lo_request->set_uri_path( __conv_path( |/v1/forms/{ iv_form_name }/templates/{ iv_template_name }| ) ).
    ELSE.
      lo_request->set_uri_path( __conv_path( |/v1/forms/{ iv_form_name }/templates| ) ).
    ENDIF.

    DATA(ls_body) = VALUE ty_template_body_in(
      note = is_template-note
      business_area = is_template-business_area
      business_department = is_template-business_department
      description = is_template-description
      language = is_template-language
      locale = is_template-locale
      master_language = is_template-master_language
      template_name = is_template-template_name
      xdp_template = cl_web_http_utility=>encode_base64( cl_web_http_utility=>decode_utf8( is_template-xdp_template ) )
    ).

    DATA(lv_json) = /ui2/cl_json=>serialize(
      data = ls_body
      compress = abap_true
      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
    ).

    lo_request->append_text(
        EXPORTING
          data   = lv_json
    ).

    IF lv_exists = abap_true.
      __execute(
        i_method = if_web_http_client=>put
      ).
    ELSE.
      __execute(
        i_method = if_web_http_client=>post
      ).
    ENDIF.
    __close_request(  ).
  ENDMETHOD.


  METHOD __close_request.

  ENDMETHOD.


  METHOD __conv_path.
    rv_path = iv_path.
    IF mv_use_dest_srv = abap_false.
      SHIFT rv_path LEFT.
    ENDIF.
  ENDMETHOD.


  METHOD __execute.
    TRY.
        ro_response = mv_client->execute( i_method = i_method ).
        IF ro_response->get_status(  )-code <> i_expect.
          RAISE EXCEPTION TYPE zcx_fp_tmpl_store_error
            EXPORTING
              textid              = zcx_fp_tmpl_store_error=>data_error
              mv_http_status_code = ro_response->get_status( )-code
              mv_http_reason      = ro_response->get_status( )-reason.
        ENDIF.
      CATCH cx_web_http_client_error INTO DATA(lo_http_error).
        RAISE EXCEPTION TYPE zcx_fp_tmpl_store_error
          EXPORTING
            textid         = zcx_fp_tmpl_store_error=>http_client_error
            mv_http_reason = lo_http_error->get_longtext( ).
    ENDTRY.
  ENDMETHOD.


  METHOD __get_request.
    TRY.
        IF mv_client IS BOUND.
          mv_client->close(  ).
        ENDIF.
        IF mv_use_dest_srv = abap_true.
          mo_http_destination = cl_http_destination_provider=>create_by_cloud_destination(
            i_service_instance_name = CONV #( mv_instance_name )
            i_name                  = mv_name
            i_authn_mode            = if_a4c_cp_service=>service_specific
          ).
        ELSE.
          mo_http_destination = cl_http_destination_provider=>create_by_comm_arrangement(
            comm_scenario           = CONV #( mv_instance_name )
          ).
        ENDIF.
        mv_client = cl_web_http_client_manager=>create_by_http_destination( mo_http_destination ).
        ##no_handler
      CATCH cx_web_http_client_error cx_http_dest_provider_error .
    ENDTRY.

    ro_request = mv_client->get_http_request( ).
    ro_request->set_header_fields( VALUE #(
      ( name = 'Accept' value = 'application/json, text/plain, */*'  )
      ( name = 'Content-Type' value = 'application/json;charset=utf-8'  )
    ) ).
  ENDMETHOD.


  METHOD __json2abap.
    DATA(lo_input_struct)   = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = ir_input_data ) ).
    DATA(lo_target_struct)  = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = cr_abap_data ) ).


    LOOP AT lo_input_struct->components ASSIGNING FIELD-SYMBOL(<ls_component>).
      IF line_exists( lo_target_struct->components[ name = <ls_component>-name ] ).
        ASSIGN COMPONENT <ls_component>-name OF STRUCTURE ir_input_data TO FIELD-SYMBOL(<field_in_data>).
        ASSIGN COMPONENT <ls_component>-name OF STRUCTURE cr_abap_data TO FIELD-SYMBOL(<field_out_data>).

*        IF lo_target_struct->components[ name = <ls_component>-name ]-type_kind = cl_abap_typedescr=>typekind_xstring.
*          <field_out_data> = cl_web_http_utility=>decode_x_base64( <field_in_data>->* ).
*        ELSE.
*          <field_out_data> = <field_in_data>->*.
*        ENDIF.

        "TinhNN3/ 09.07.25/ Bổ sung thêm 2 trường hợp đọc dữ liệu từ struc + table
        CASE lo_target_struct->components[ name = <ls_component>-name ]-type_kind.
          WHEN cl_abap_typedescr=>typekind_xstring.
            <field_out_data> = cl_web_http_utility=>decode_x_base64( <field_in_data>->* ).
          WHEN cl_abap_typedescr=>typekind_struct2.
            __json2abap( EXPORTING ir_input_data = <field_in_data>->*
                         CHANGING  cr_abap_data  = <field_out_data> ).

          WHEN cl_abap_typedescr=>typekind_table.

            DATA: lr_data_wa  TYPE REF TO data,
                  lr_data_tab TYPE REF TO data.

            " TODO: variable is assigned but never used (ABAP cleaner)
            FIELD-SYMBOLS <fs_wa>  TYPE any.
            FIELD-SYMBOLS <fs_tab> TYPE STANDARD TABLE.
            " Tạo work area có cấu trúc giống với table động

            ASSIGN COMPONENT <ls_component>-name OF STRUCTURE cr_abap_data TO FIELD-SYMBOL(<lt_out_data>).
            DATA(lo_target_table)  = CAST cl_abap_tabledescr( cl_abap_tabledescr=>describe_by_data( p_data = <lt_out_data> ) ).

            CREATE DATA lr_data_tab TYPE HANDLE lo_target_table.
            ASSIGN lr_data_tab->* TO <fs_tab>.

            CREATE DATA lr_data_wa LIKE LINE OF <fs_tab>.
            ASSIGN lr_data_wa->* TO <fs_wa>.


            LOOP AT <field_in_data>->* ASSIGNING FIELD-SYMBOL(<lfs_in_data>).

              __json2abap( EXPORTING ir_input_data = <lfs_in_data>->*
                           CHANGING  cr_abap_data  = <fs_wa> ).

              APPEND <fs_wa> TO <fs_tab>.
            ENDLOOP.

            <lt_out_data> = <fs_tab>.

          WHEN OTHERS.
            <field_out_data> = <field_in_data>->*.
        ENDCASE.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD get_template_by_tcode.
    SELECT form~form_name,
           template~template_name,
           template~version_number,
           template~language,
           template~note,
           template~is_latest_version

      FROM ztb_ads_form AS form
             LEFT JOIN
               ztb_ads_template AS template ON form~form_name = template~form_name
      WHERE form~tcode = @iv_tcode
      AND template~is_latest_version = @abap_true
    " and template~is_active = @abap_true
    OrDER BY form~tcode ,template~is_latest_version
      INTO @DATA(ls_abap_template)
      UP TO 1 ROWS.
    ENDSELECT.
    IF ls_abap_template IS INITIAL.

      RAISE EXCEPTION TYPE zcx_fp_tmpl_store_error
        EXPORTING
          textid              = zcx_fp_tmpl_store_error=>abap_error
          mv_http_status_code = 400
          mv_http_reason      = 'No template found for tcode'.
    ENDIF.

    DATA(ls_template_body) = get_template_by_name(
        iv_get_binary     = abap_true
        iv_form_name      = |{ ls_abap_template-form_name }| "<= form object in template store
        iv_template_name  = |{ ls_abap_template-template_name }| "<= template (in form object) that should be used
      ).

    rs_template = VALUE #(
      form_name         = ls_abap_template-form_name
      template_name     = ls_template_body-template_name
      language          = ls_template_body-language
      note              = ls_template_body-note
      xdp_template      = ls_template_body-xdp_template
      tcode             = iv_tcode
      version_number    = ls_abap_template-version_number
      is_latest_version = ls_abap_template-is_latest_version
    ).
  ENDMETHOD.
ENDCLASS.
