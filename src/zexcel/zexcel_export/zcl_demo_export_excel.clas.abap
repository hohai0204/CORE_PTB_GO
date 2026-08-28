
CLASS zcl_demo_export_excel DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_DEMO_EXPORT_EXCEL IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    TYPES:
      BEGIN OF lty_item,
        zlevel        TYPE ZDE_char1,
        racct         TYPE string,
        racct_level   TYPE string,
        racct_parent  TYPE string,
        racct_parent3 TYPE string,
        skbez         TYPE string,
        last_dmbtr_s  TYPE string,
        last_dmbtr_h  TYPE zde_amount,
        dmbtr_s       TYPE zde_amount,
        dmbtr_h       TYPE zde_amount,
        end_dmbtr_s   TYPE zde_amount,
        end_dmbtr_h   TYPE zde_amount,
      END OF lty_item.
    TYPES: tt_item TYPE STANDARD TABLE OF lty_item WITH EMPTY KEY.
    TYPES:
      BEGIN OF lty_data,
        zlogo type zde_attachment,
        name         TYPE string,
        address      TYPE string,
        title_report TYPE string,
        parameter01  TYPE string,
        parameter02  TYPE string,
        header01     TYPE string,
        header02     TYPE string,
        header03     TYPE string,
        header04     TYPE string,

        header06     TYPE string,
        header07     TYPE string,
        header08     TYPE string,
        table1       TYPE tt_item,
        tab2         TYPE tt_item,
        sign01       TYPE string,
        sign02       TYPE string,
        sign04       TYPE string,
        sign05       TYPE string,
        sign07       TYPE string,
        sign08       TYPE string,
      END OF lty_data.
  DATA: lo_logo       TYPE REF TO zcl_get_logo_company.
 DATA: lv_logo TYPE zde_attachment,
       lv_logo_st TYPE string.
    lo_logo = NEW #( ).
    lo_logo->get_logo( EXPORTING iv_company = '1000' IMPORTING lv_logo = lv_logo_st ).
    lv_logo = lv_logo_st.
    DATA: lt_data TYPE TABLE OF lty_data.
    data: lt_item type table of lty_item.
    " Khai báo bảng tạm nếu chưa có
DATA: table1 TYPE STANDARD TABLE OF  lty_item WITH EMPTY KEY.

DATA(lv_counter) = 1.

DO 50000 TIMES.
  " Tạo đuôi số chạy từ 00001 đến 50000 để tài khoản không bị trùng lặp hoàn toàn
  DATA(lv_suffix) = |{ lv_counter WIDTH = 5 ALIGN = RIGHT PAD = '0' }|.

  table1 = VALUE #( BASE table1
    " Mẫu 1: Tài khoản mẹ Cash
    (
      zlevel        = 'B'
      racct         = |112{ lv_suffix }|
      racct_parent  = ''
      racct_parent3 = ''
      skbez         = 'Cash and cash equivalents'
      last_dmbtr_s  = ( 2100 / 13 )
      last_dmbtr_h  = ( 2100 / 13 )
      dmbtr_s       = ( 2100 / 13 )
      dmbtr_h       = -2000 / 13
      end_dmbtr_s   = ( 2100 / 13 )
      end_dmbtr_h   = ( 2100 / 13 )
    )
    " Mẫu 2: Tài khoản con Bank Deposit tương ứng
    (
      zlevel        = 'B'
      racct         = |1122{ lv_suffix }|
      racct_parent  = |112{ lv_suffix }|
      racct_parent3 = ''
      skbez         = 'Bank deposit'
      last_dmbtr_s  = ( 2100 / 13 )
      last_dmbtr_h  = ( 2100 / 13 )
      dmbtr_s       = 2100
      dmbtr_h       = -2100
      end_dmbtr_s   = 900
      end_dmbtr_h   = -900
    )
    " Mẫu 3: Tài khoản mẹ biến động số dư khác
    (
      zlevel        = 'B'
      racct         = |112{ lv_suffix }|
      racct_parent  = ''
      racct_parent3 = ''
      skbez         = 'Cash and cash equivalents'
      last_dmbtr_s  = 1200
      last_dmbtr_h  = ( 2100 / 13 )
      dmbtr_s       = ( 2100 / 13 )
      dmbtr_h       = -2100
      end_dmbtr_s   = 900
      end_dmbtr_h   = -900
    )
    " Mẫu 4: Tài khoản con biến động số dư khác
    (
      zlevel        = 'B'
      racct         = |1122{ lv_suffix }|
      racct_parent  = |112{ lv_suffix }|
      racct_parent3 = ''
      skbez         = 'Bank deposit'
      last_dmbtr_s  = 1000
      last_dmbtr_h  = -1000
      dmbtr_s       = 2000
      dmbtr_h       = -2000
      end_dmbtr_s   = 800
      end_dmbtr_h   = -800
    )
  ).

  lv_counter = lv_counter + 1.
ENDDO.

    lt_data = VALUE #(
     (
      " ===== HEADER =====
      zlogo = lv_logo
              name         = 'ABC COMPANY'
              address      = '123 Nguyen Trai, Ha Noi'
              title_report = 'GENERAL LEDGER REPORT'
              parameter01  = 'Fiscal Year: 2024'
              parameter02  = 'Period: 01–12'
              header01 = 'column 1'
              header02 = 'column 2'
              header03 = 'column 3'
              header04 = 'column 4'
              header06 = 'column 5'
              header07 = 'column 7'
              header08 = 'column 8'

      " ===== ITEM TABLE =====
     table1 = table1

        sign01 = 'Ngày tháng năm '
        sign02 = 'Approved by'
        sign08 = 'Chief Accountant'
        sign05 = 'Director'
        sign07 = 'Nguyen Van A'
        sign04 = 'Tran Van B'
    )
)
* (
*      " ===== HEADER =====
*      zlogo = lv_logo
*              name         = 'ABC COMPANY'
*              address      = '123 Nguyen Trai, Ha Noi'
*              title_report = 'GENERAL LEDGER REPORT'
*              parameter01  = 'Fiscal Year: 2024'
*              parameter02  = 'Period: 01–12'
*              header01 = 'column 1'
*              header02 = 'column 2'
*              header03 = 'column 3'
*              header04 = 'column 4'
*              header06 = 'column 5'
*              header07 = 'column 7'
*              header08 = 'column 8'
*
*      " ===== ITEM TABLE =====
*     table1 = VALUE #(
*                   (
*                        zlevel = 'A'
*                        racct_level       = '110000- level'
*
*                    )
*
*                    (
*                      zlevel = 'B'
*                      racct         = '112000'
*                      racct_parent  = ''
*                      racct_parent3 = ''
*                      skbez         = 'Cash and cash equivalents'
*                      last_dmbtr_s = ( 2100 / 13 )
*                      last_dmbtr_h = ( 2100 / 13 )
*                      dmbtr_s =  ( 2100 / 13 )
*                      dmbtr_h = -2000 / 13
*                      end_dmbtr_s =  ( 2100 / 13 )
*                      end_dmbtr_h =  ( 2100 / 13 )
*                    )
*
*                    (
*                        zlevel = 'B'
*                        racct         = '112200'
*                        racct_parent  = '112000'
*                        racct_parent3 = ''
*                        skbez         = 'Bank deposit'
*                        last_dmbtr_s = ( 2100 / 13 )
*                        last_dmbtr_h = ( 2100 / 13 )
*                        dmbtr_s = 2100
*                        dmbtr_h = -2100
*                        end_dmbtr_s = 900
*                        end_dmbtr_h = -900
*                    )
*                            (
*                      zlevel = 'B'
*                      racct         = '112000'
*                      racct_parent  = ''
*                      racct_parent3 = ''
*                      skbez         = 'Cash and cash equivalents'
*                      last_dmbtr_s = 1200
*                        last_dmbtr_h = ( 2100 / 13 )
*                        dmbtr_s = ( 2100 / 13 )
*                        dmbtr_h = -2100
*                        end_dmbtr_s = 900
*                        end_dmbtr_h = -900
*                    )
*
*                    (
*                        zlevel = 'B'
*                        racct         = '112200'
*                        racct_parent  = '112000'
*                        racct_parent3 = ''
*                        skbez         = 'Bank deposit'
*                        last_dmbtr_s = 1000
*                      last_dmbtr_h = -1000
*                      dmbtr_s = 2000
*                      dmbtr_h = -2000
*                      end_dmbtr_s = 800
*                      end_dmbtr_h = -800
*                    )
*                            (
*                      zlevel = 'B'
*                      racct         = '112000'
*                      racct_parent  = ''
*                      racct_parent3 = ''
*                      skbez         = 'Cash and cash equivalents'
*                        last_dmbtr_s = 1000
*                      last_dmbtr_h = -1000
*                      dmbtr_s = 2000
*                      dmbtr_h = -2000
*                      end_dmbtr_s = 800
*                      end_dmbtr_h = -800
*                    )
*
*                    (
*                        zlevel = 'B'
*                        racct         = '112200'
*                        racct_parent  = '112000'
*                        racct_parent3 = ''
*                        skbez         = 'Bank deposit'
*                          last_dmbtr_s = 1000
*                      last_dmbtr_h = -1000
*                      dmbtr_s = 2000
*                      dmbtr_h = -2000
*                      end_dmbtr_s = 800
*                      end_dmbtr_h = -800
*                    )
*                    (
*                        zlevel = 'C'
*                        skbez       = 'Sum Line'
*
*                    )
*      )
*
* tab2 = VALUE #(
*        (
*          racct         = '112000'
*          racct_parent  = ''
*          racct_parent3 = ''
*          skbez         = 'Cash and cash equivalents'
*          last_dmbtr_s = '1000'
*          last_dmbtr_h = '-1000'
*          dmbtr_s = '2000'
*          dmbtr_h = '-2000'
*          end_dmbtr_s = '800'
*          end_dmbtr_h = '-800'
*        )
*
*        (
*            zlevel = 'B'
*            racct         = '112200'
*            racct_parent  = '112000'
*            racct_parent3 = ''
*            skbez         = 'Bank deposit'
*            last_dmbtr_s = '1200'
*            last_dmbtr_h = '-1200'
*            dmbtr_s = '2100'
*            dmbtr_h = '-2100'
*            end_dmbtr_s = '900'
*            end_dmbtr_h = '-900'
*        )
*                (
*          zlevel = 'B'
*          racct         = '112000'
*          racct_parent  = ''
*          racct_parent3 = ''
*          skbez         = 'Cash and cash equivalents'
*          last_dmbtr_s = '1000'
*          last_dmbtr_h = '-1000'
*          dmbtr_s = '2000'
*          dmbtr_h = '-2000'
*          end_dmbtr_s = '800'
*          end_dmbtr_h = '-800'
*        )
*
*        (
*            zlevel = 'B'
*            racct         = '112200'
*            racct_parent  = '112000'
*            racct_parent3 = ''
*            skbez         = 'Bank deposit'
*            last_dmbtr_s = '1200'
*            last_dmbtr_h = '-1200'
*            dmbtr_s = '2100'
*            dmbtr_h = '-2100'
*            end_dmbtr_s = '900'
*            end_dmbtr_h = '-900'
*        )
*                (
*          zlevel = 'B'
*          racct         = '112000'
*          racct_parent  = ''
*          racct_parent3 = ''
*          skbez         = 'Cash and cash equivalents'
*          last_dmbtr_s = '1000'
*          last_dmbtr_h = '-1000'
*          dmbtr_s = '2000'
*          dmbtr_h = '-2000'
*          end_dmbtr_s = '800'
*          end_dmbtr_h = '-800'
*        )
*
*        (
*            zlevel = 'B'
*            racct         = '112200'
*            racct_parent  = '112000'
*            racct_parent3 = ''
*            skbez         = 'Bank deposit'
*            last_dmbtr_s = '1200'
*            last_dmbtr_h = '-1200'
*            dmbtr_s = '2100'
*            dmbtr_h = '-2100'
*            end_dmbtr_s = '900'
*            end_dmbtr_h = '-900'
*        )
*      )
*        sign01 = 'Ngày tháng năm '
*        sign02 = 'Approved by'
*        sign08 = 'Chief Accountant'
*        sign05 = 'Director'
*        sign07 = 'Nguyen Van A'
*        sign04 = 'Tran Van B'
*    )
*     )
*
.



    DATA: lv_attacment_exc TYPE zde_attachment,
          lv_report  TYPE char72 VALUE 'TEST1TAB',
          lv_template  TYPE char72 VALUE 'TEST1TAB'.
data: lv_time_in type timestampl,
      lv_time_out type timestampl.
    DATA: lo_excel       TYPE REF TO zcl_export_excel_xlsx.
    lo_excel = NEW #( ).
    lv_time_in = cl_abap_tstmp=>get_system_timezone(  ).
    lo_excel->export_excel( EXPORTING
                            iv_template = lv_template
                            iv_report = lv_report
                            it_data = lt_data
                            iv_generate = abap_false
                            IMPORTING lv_context = lv_attacment_exc ).

*    SELECT SINGLE
*    report_id
*    FROM ztb_file_export WHERE report_id = @lv_template
*    INTO @DATA(lv_exist).
*    " Return file content
*
*    IF lv_exist IS INITIAL.
*      MODIFY ENTITIES OF zr_tbfile_export
*         ENTITY zrtbfileexport
*        CREATE AUTO FILL CID FIELDS ( reportid template  attachment filename mimetype ) WITH VALUE #(
*            (
*           reportid      = lv_template
*           template = lv_template
*            filename   = 'template_ex.xlsx'
*            mimetype   = 'application/vnd.ms-excel'
*            attachment = lv_attacment_exc
*            ) )
*         MAPPED DATA(ls_mapped_cr)
*         REPORTED DATA(ls_reported_cr)
*         FAILED DATA(ls_failed_cr).
*    ELSE.
*      MODIFY ENTITIES OF zr_tbfile_export
*     ENTITY zrtbfileexport
*    UPDATE  FIELDS (    attachment filename mimetype ) WITH VALUE #(
*        (
*       reportid      = lv_template
*       template = lv_template
*        filename   = 'template_ex12.xlsx'
*        mimetype   = 'application/vnd.ms-excel'
*        attachment = lv_attacment_exc
*        ) )
*     MAPPED DATA(ls_mapped_update)
*     REPORTED DATA(ls_reported_update)
*     FAILED DATA(ls_failed_update).
*    ENDIF.
*    COMMIT ENTITIES.
  ENDMETHOD.
ENDCLASS.
