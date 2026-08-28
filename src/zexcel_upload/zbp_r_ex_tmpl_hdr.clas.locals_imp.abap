CLASS lhc_templateitems DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR templateitems RESULT result.

ENDCLASS.

CLASS lhc_templateitems IMPLEMENTATION.

  METHOD get_instance_features.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zr_ex_tmpl_hdr DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR templateheader
        RESULT result,
      get_instance_authorizations FOR INSTANCE AUTHORIZATION
        IMPORTING keys REQUEST requested_authorizations FOR templateheader RESULT result,
      get_instance_features FOR INSTANCE FEATURES
        IMPORTING keys REQUEST requested_features FOR templateheader RESULT result,
      createtemplateitems FOR DETERMINE ON SAVE
        IMPORTING keys FOR templateheader~createtemplateitems,
      earlynumbering_create FOR NUMBERING
        IMPORTING entities FOR CREATE templateheader.

    METHODS earlynumbering_cba_templateite FOR NUMBERING
      IMPORTING entities FOR CREATE templateheader\_templateitems.
ENDCLASS.

CLASS lhc_zr_ex_tmpl_hdr IMPLEMENTATION.
  METHOD get_global_authorizations.
  ENDMETHOD.
  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_instance_features.
  ENDMETHOD.

  METHOD createtemplateitems.

    DATA: lt_cba_items TYPE TABLE FOR CREATE zr_ex_tmpl_hdr\\templateheader\_templateitems,
          ls_cba_items LIKE LINE OF lt_cba_items,
          lt_items     LIKE ls_cba_items-%target.

    READ ENTITIES OF zr_ex_tmpl_hdr IN LOCAL MODE
         ENTITY templateheader
         ALL FIELDS WITH CORRESPONDING #( keys )
         RESULT DATA(lt_header)
         FAILED DATA(lt_failed).

    LOOP AT lt_header INTO DATA(ls_header).
      lt_items = VALUE #( ( %cid          = '1'
                            %is_draft     = ls_header-%is_draft
                            templateid    = ls_header-templateid
                            fieldposition = '1'
                            fieldname     = 'field name'
                            %control      = VALUE #( templateid    = 01
                                                     fieldposition = 01
                                                     fieldname     = 01 ) )
                           ( %cid          = '2'
                            %is_draft     = ls_header-%is_draft
                            templateid    = ls_header-templateid
                            fieldposition = '2'
                            fieldname     = 'field name'
                            %control      = VALUE #( templateid    = 01
                                                     fieldposition = 01
                                                     fieldname     = 01 )
                                                     ) ).
      ls_cba_items = VALUE #( %tky    = ls_header-%tky
                              %target = lt_items ).

      APPEND ls_cba_items TO lt_cba_items.

    ENDLOOP.

    MODIFY ENTITIES OF zr_ex_tmpl_hdr IN LOCAL MODE
           ENTITY templateheader
           CREATE BY \_templateitems
           SET FIELDS WITH lt_cba_items
           " TODO: variable is assigned but never used (ABAP cleaner)
           MAPPED DATA(lt_mapped)
           " TODO: variable is assigned but never used (ABAP cleaner)
           FAILED DATA(lt_cre_failed)
           " TODO: variable is assigned but never used (ABAP cleaner)
           REPORTED DATA(lt_reported).



  ENDMETHOD.

  METHOD earlynumbering_create.
    mapped-templateheader = CORRESPONDING #( entities ).
  ENDMETHOD.

  METHOD earlynumbering_cba_templateite.
    DATA:
        max_position TYPE zfield_position.
    DATA(lt_entities) = entities.

    READ ENTITIES OF zr_ex_tmpl_hdr IN LOCAL MODE
         ENTITY templateheader
         BY \_templateitems
         ALL FIELDS WITH VALUE #( FOR ls_entity IN entities ( %tky = ls_entity-%tky ) )
         RESULT DATA(lt_items)
         FAILED failed.
    CHECK lt_entities IS NOT INITIAL.

    CHECK lt_entities[ 1 ]-%target IS NOT INITIAL.
    lt_items = CORRESPONDING #( lt_entities[ 1 ]-%target ).

    IF lt_items IS NOT INITIAL.
      SORT lt_items BY fieldposition DESCENDING.
      max_position = lt_items[ 1 ]-fieldposition.
    ENDIF.

    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_entity>).
      LOOP AT <ls_entity>-%target ASSIGNING FIELD-SYMBOL(<ls_item_create>).
        APPEND VALUE #( %cid        = <ls_item_create>-%cid
                        %is_draft   = <ls_item_create>-%is_draft
                        templateid = <ls_entity>-templateid
                        fieldposition        = COND #( WHEN <ls_item_create>-%is_draft = '01'
                                              THEN max_position + 1
                                              ELSE <ls_item_create>-fieldposition ) )
               TO mapped-templateitems.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
