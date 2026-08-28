CLASS zcl_virtual_company_n DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_sadl_exit .
    INTERFACES if_sadl_exit_calc_element_read .

    DATA:
        mv_cds_view TYPE string.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_VIRTUAL_COMPANY_N IMPLEMENTATION.


  METHOD if_sadl_exit_calc_element_read~calculate.

*    DATA: lt_data TYPE STANDARD TABLE OF ZC_FI_ZGL01 WITH DEFAULT KEY.
*    lt_data = CORRESPONDING #( it_original_data ).
    data: lt_element  type if_sadl_exit_calc_element_read=>tt_elements.
    lt_element = it_requested_calc_elements.



    SELECT addressid,
    internationalphonenumber
    FROM i_addressphonenumber_2 AS adr2
    ORDER BY addressid
    INTO TABLE @DATA(lt_adr2)
    .
*    LOOP AT lt_data ASSIGNING FIELD-SYMBOL(<ls_data>).
**    <ls_data>-EmailAddress = '0987'.
**      CONCATENATE <ls_data>-EmailAddress '0987' INTO <ls_data>-EmailAddress SEPARATED BY ','.
**      READ TABLE lt_adr2 INTO DATA(ls_adr2) WITH KEY addressid = <ls_data>-addressid BINARY SEARCH.
**      IF sy-subrc = 0.
**        LOOP AT lt_adr2 INTO DATA(ls_adr2_inner) WHERE addressid = <ls_data>-addressid.
**          CONCATENATE <ls_data>-phone ',' ls_adr2_inner-internationalphonenumber INTO <ls_data>-phone SEPARATED BY ','.
**        ENDLOOP.
**      ENDIF.
*    ENDLOOP.
    ct_calculated_data = CORRESPONDING #(  it_original_data ).
  ENDMETHOD.


  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    mv_cds_view = iv_entity.
*    et_requested_orig_elements = it_requested_calc_elements.
  ENDMETHOD.
ENDCLASS.
