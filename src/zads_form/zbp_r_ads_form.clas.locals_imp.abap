CLASS lhc_zr_ads_form DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR form
        RESULT result,
      gettemplate FOR MODIFY
        IMPORTING keys FOR ACTION form~gettemplate,
      updateform FOR DETERMINE ON SAVE
        IMPORTING keys FOR form~updateform.
ENDCLASS.

CLASS lhc_zr_ads_form IMPLEMENTATION.
  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD gettemplate.
    DATA create_template TYPE TABLE FOR CREATE zr_ads_form\template.
    DATA ls_create_template LIKE LINE OF create_template.
    DATA: lt_target_cre_template LIKE ls_create_template-%target.
    DATA update_form TYPE TABLE FOR UPDATE zr_ads_form.

    READ ENTITIES OF zr_ads_form IN LOCAL MODE
         ENTITY form
         ALL FIELDS WITH CORRESPONDING #( keys )
         RESULT DATA(lt_forms)
         BY \template
         ALL FIELDS WITH CORRESPONDING #( keys )
         RESULT DATA(lt_templates).

    " call API
    TRY.

        DATA(lo_store) = NEW zcl_fp_tmpl_store_client( ).

        LOOP AT lt_forms INTO DATA(ls_form).
          DATA(ls_store_form) = lo_store->get_form_by_name( iv_name = |{ ls_form-formname }| ).
          IF ls_store_form IS NOT INITIAL.

            LOOP AT ls_store_form-templates INTO DATA(ls_template).
              DATA(lv_key_template) = |{ ls_template-template_name }_{ ls_template-language }|.

              lt_target_cre_template = VALUE #( FOR ls_ver IN ls_template-versions
                                                             ( %cid                 = |{ lv_key_template }_{ ls_ver-version_number }|
                                                               templatename         = ls_template-template_name
                                                               language             = ls_template-language
                                                               locale               = ls_template-locale
                                                               note                 = ls_template-note
                                                               description          = ls_template-description
                                                               formname             = ls_store_form-form_name
                                                               creationdate         = ls_template-meta_data-creation_date
                                                               managedby            = ls_template-meta_data-managed_by
                                                               versionobjectid      = ls_ver-version_object_id
                                                               versionnumber        = ls_ver-version_number
                                                               islatestversion      = ls_ver-is_latest_version
                                                               lastmodificationdate = ls_ver-last_modification_date ) ) .

              "Last version
              append  VALUE #(
                        %cid                 = |{ lv_key_template }_{ ls_template-meta_data-version_number }|
                        templatename         = ls_template-template_name
                        language             = ls_template-language
                        locale               = ls_template-locale
                        note                 = ls_template-note
                        description          = ls_template-description
                        formname             = ls_store_form-form_name
                        creationdate         = ls_template-meta_data-creation_date
                        managedby            = ls_template-meta_data-managed_by
                        versionobjectid      = ls_template-meta_data-object_id
                        versionnumber        = ls_template-meta_data-version_number
                        islatestversion      = ls_template-meta_data-is_latest_version
                        lastmodificationdate = ls_template-meta_data-last_modification_date  ) to lt_target_cre_template.

            ENDLOOP.

            create_template = VALUE #( ( %tky    = ls_form-%tky
                                         %target = lt_target_cre_template ) ).

            update_form = VALUE #( ( %tky                 = ls_form-%tky
                                     note                 = ls_store_form-note
                                     description          = ls_store_form-description
                                     creationdate         = ls_store_form-meta_data-creation_date
                                     managedby            = ls_store_form-meta_data-managed_by
                                     lastmodificationdate = ls_store_form-meta_data-last_modification_date ) ).

            "Delete all templates for the form
            MODIFY ENTITIES OF zr_ads_form IN LOCAL MODE
                   ENTITY template
                   DELETE FROM VALUE #( FOR ls_delete_template IN lt_templates
                                        ( %tky = ls_delete_template-%tky ) )
                   " TODO: variable is assigned but never used (ABAP cleaner)
                   FAILED DATA(d_templ_failed)
                   " TODO: variable is assigned but never used (ABAP cleaner)
                   REPORTED DATA(d_templ_reported).

            "Create new templates for the form
            MODIFY ENTITIES OF zr_ads_form IN LOCAL MODE
                   ENTITY form
                   UPDATE FIELDS ( note description creationdate managedby lastmodificationdate )
                   WITH update_form "VALUE #( ( %tky = ls_form-%tky ) )
                   CREATE BY \template
                   FIELDS ( templatename language locale note description formname creationdate managedby
                            islatestversion versionobjectid versionnumber lastmodificationdate )
                   WITH create_template
                   " TODO: variable is assigned but never used (ABAP cleaner)
                   MAPPED DATA(lt_mapped)
                   " TODO: variable is assigned but never used (ABAP cleaner)
                   FAILED DATA(lt_failed)
                   " TODO: variable is assigned but never used (ABAP cleaner)
                   REPORTED DATA(lt_reported).

            CLEAR: update_form, create_template, lt_target_cre_template.

          ELSE.
            " append failed

          ENDIF.

        ENDLOOP.

      CATCH zcx_fp_tmpl_store_error INTO DATA(lo_error).

        APPEND VALUE #( %msg = new_message( id       = lo_error->if_t100_message~t100key-msgid
                                            number   = lo_error->if_t100_message~t100key-msgno
                                            severity = if_abap_behv_message=>severity-error
                                            v1       = lo_error->if_t100_message~t100key-attr1
                                            v2       = lo_error->if_t100_message~t100key-attr2
                                            v3       = lo_error->if_t100_message~t100key-attr3
                                            v4       = lo_error->if_t100_message~t100key-attr4 ) )
               TO reported-form.
    ENDTRY.
  ENDMETHOD.

  METHOD updateform.
    DATA create_template TYPE TABLE FOR CREATE zr_ads_form\template.
    DATA ls_create_template LIKE LINE OF create_template.
    DATA: lt_target_cre_template LIKE ls_create_template-%target.
    DATA update_form TYPE TABLE FOR UPDATE zr_ads_form.

    READ ENTITIES OF zr_ads_form IN LOCAL MODE
         ENTITY form
         ALL FIELDS WITH CORRESPONDING #( keys )
         RESULT DATA(lt_forms)
         BY \template
         ALL FIELDS WITH CORRESPONDING #( keys )
         RESULT DATA(lt_templates).

    " call API
    TRY.

        DATA(lo_store) = NEW zcl_fp_tmpl_store_client( ).

        LOOP AT lt_forms INTO DATA(ls_form).
          DATA(ls_store_form) = lo_store->get_form_by_name( iv_name = |{ ls_form-formname }| ).
          IF ls_store_form IS NOT INITIAL.

            LOOP AT ls_store_form-templates INTO DATA(ls_template).
              DATA(lv_key_template) = |{ ls_template-template_name }_{ ls_template-language }|.

              lt_target_cre_template = VALUE #( FOR ls_ver IN ls_template-versions
                                                             ( %cid                 = |{ lv_key_template }_{ ls_ver-version_number }|
                                                               templatename         = ls_template-template_name
                                                               language             = ls_template-language
                                                               locale               = ls_template-locale
                                                               note                 = ls_template-note
                                                               description          = ls_template-description
                                                               formname             = ls_store_form-form_name
                                                               creationdate         = ls_template-meta_data-creation_date
                                                               managedby            = ls_template-meta_data-managed_by
                                                               versionobjectid      = ls_ver-version_object_id
                                                               versionnumber        = ls_ver-version_number
                                                               islatestversion      = ls_ver-is_latest_version
                                                               lastmodificationdate = ls_ver-last_modification_date ) ) .

              "Last version
              append  VALUE #(
                        %cid                 = |{ lv_key_template }_{ ls_template-meta_data-version_number }|
                        templatename         = ls_template-template_name
                        language             = ls_template-language
                        locale               = ls_template-locale
                        note                 = ls_template-note
                        description          = ls_template-description
                        formname             = ls_store_form-form_name
                        creationdate         = ls_template-meta_data-creation_date
                        managedby            = ls_template-meta_data-managed_by
                        versionobjectid      = ls_template-meta_data-object_id
                        versionnumber        = ls_template-meta_data-version_number
                        islatestversion      = ls_template-meta_data-is_latest_version
                        lastmodificationdate = ls_template-meta_data-last_modification_date  ) to lt_target_cre_template.

            ENDLOOP.

            create_template = VALUE #( ( %tky    = ls_form-%tky
                                         %target = lt_target_cre_template ) ).

            update_form = VALUE #( ( %tky                 = ls_form-%tky
                                     note                 = ls_store_form-note
                                     description          = ls_store_form-description
                                     creationdate         = ls_store_form-meta_data-creation_date
                                     managedby            = ls_store_form-meta_data-managed_by
                                     lastmodificationdate = ls_store_form-meta_data-last_modification_date ) ).

            "Delete all templates for the form
            MODIFY ENTITIES OF zr_ads_form IN LOCAL MODE
                   ENTITY template
                   DELETE FROM VALUE #( FOR ls_delete_template IN lt_templates
                                        ( %tky = ls_delete_template-%tky ) )
                   " TODO: variable is assigned but never used (ABAP cleaner)
                   FAILED DATA(d_templ_failed)
                   " TODO: variable is assigned but never used (ABAP cleaner)
                   REPORTED DATA(d_templ_reported).

            "Create new templates for the form
            MODIFY ENTITIES OF zr_ads_form IN LOCAL MODE
                   ENTITY form
                   UPDATE FIELDS ( note description creationdate managedby lastmodificationdate )
                   WITH update_form "VALUE #( ( %tky = ls_form-%tky ) )
                   CREATE BY \template
                   FIELDS ( templatename language locale note description formname creationdate managedby
                            islatestversion versionobjectid versionnumber lastmodificationdate )
                   WITH create_template
                   " TODO: variable is assigned but never used (ABAP cleaner)
                   MAPPED DATA(lt_mapped)
                   " TODO: variable is assigned but never used (ABAP cleaner)
                   FAILED DATA(lt_failed)
                   " TODO: variable is assigned but never used (ABAP cleaner)
                   REPORTED DATA(lt_reported).

            CLEAR: update_form, create_template, lt_target_cre_template.

          ELSE.
            " append failed

          ENDIF.

        ENDLOOP.

      CATCH zcx_fp_tmpl_store_error INTO DATA(lo_error).

        APPEND VALUE #( %msg = new_message( id       = lo_error->if_t100_message~t100key-msgid
                                            number   = lo_error->if_t100_message~t100key-msgno
                                            severity = if_abap_behv_message=>severity-error
                                            v1       = lo_error->if_t100_message~t100key-attr1
                                            v2       = lo_error->if_t100_message~t100key-attr2
                                            v3       = lo_error->if_t100_message~t100key-attr3
                                            v4       = lo_error->if_t100_message~t100key-attr4 ) )
               TO reported-form.
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
