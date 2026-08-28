CLASS zcl_unicode_util DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    " Normalize Vietnamese text: convert combining characters → precomposed
    CLASS-METHODS normalize_vietnamese
      IMPORTING
        iv_text TYPE string
      RETURNING
        VALUE(rv_text) TYPE string.
ENDCLASS.



CLASS ZCL_UNICODE_UTIL IMPLEMENTATION.


  METHOD normalize_vietnamese.

    rv_text = iv_text.

    " ----- Dấu sắc / huyền / hỏi / ngã / nặng -----
    " Replace combining characters with precomposed characters
    REPLACE ALL OCCURRENCES OF 'á' IN rv_text WITH 'á'.
    REPLACE ALL OCCURRENCES OF 'à' IN rv_text WITH 'à'.
    REPLACE ALL OCCURRENCES OF 'ả' IN rv_text WITH 'ả'.
    REPLACE ALL OCCURRENCES OF 'ã' IN rv_text WITH 'ã'.
    REPLACE ALL OCCURRENCES OF 'ạ' IN rv_text WITH 'ạ'.

    REPLACE ALL OCCURRENCES OF 'ắ' IN rv_text WITH 'ắ'.
    REPLACE ALL OCCURRENCES OF 'ằ' IN rv_text WITH 'ằ'.
    REPLACE ALL OCCURRENCES OF 'ẳ' IN rv_text WITH 'ẳ'.
    REPLACE ALL OCCURRENCES OF 'ẵ' IN rv_text WITH 'ẵ'.
    REPLACE ALL OCCURRENCES OF 'ặ' IN rv_text WITH 'ặ'.

    REPLACE ALL OCCURRENCES OF 'ấ' IN rv_text WITH 'ấ'.
    REPLACE ALL OCCURRENCES OF 'ầ' IN rv_text WITH 'ầ'.
    REPLACE ALL OCCURRENCES OF 'ẩ' IN rv_text WITH 'ẩ'.
    REPLACE ALL OCCURRENCES OF 'ẫ' IN rv_text WITH 'ẫ'.
    REPLACE ALL OCCURRENCES OF 'ậ' IN rv_text WITH 'ậ'.

    " ----- Dấu chữ e -----
    REPLACE ALL OCCURRENCES OF 'é' IN rv_text WITH 'é'.
    REPLACE ALL OCCURRENCES OF 'è' IN rv_text WITH 'è'.
    REPLACE ALL OCCURRENCES OF 'ẻ' IN rv_text WITH 'ẻ'.
    REPLACE ALL OCCURRENCES OF 'ẽ' IN rv_text WITH 'ẽ'.
    REPLACE ALL OCCURRENCES OF 'ẹ' IN rv_text WITH 'ẹ'.

    REPLACE ALL OCCURRENCES OF 'ế' IN rv_text WITH 'ế'.
    REPLACE ALL OCCURRENCES OF 'ề' IN rv_text WITH 'ề'.
    REPLACE ALL OCCURRENCES OF 'ể' IN rv_text WITH 'ể'.
    REPLACE ALL OCCURRENCES OF 'ễ' IN rv_text WITH 'ễ'.
    REPLACE ALL OCCURRENCES OF 'ệ' IN rv_text WITH 'ệ'.

    " ----- Dấu chữ i -----
    REPLACE ALL OCCURRENCES OF 'í' IN rv_text WITH 'í'.
    REPLACE ALL OCCURRENCES OF 'ì' IN rv_text WITH 'ì'.
    REPLACE ALL OCCURRENCES OF 'ỉ' IN rv_text WITH 'ỉ'.
    REPLACE ALL OCCURRENCES OF 'ĩ' IN rv_text WITH 'ĩ'.
    REPLACE ALL OCCURRENCES OF 'ị' IN rv_text WITH 'ị'.

    " ----- Dấu chữ o -----
    REPLACE ALL OCCURRENCES OF 'ó' IN rv_text WITH 'ó'.
    REPLACE ALL OCCURRENCES OF 'ò' IN rv_text WITH 'ò'.
    REPLACE ALL OCCURRENCES OF 'ỏ' IN rv_text WITH 'ỏ'.
    REPLACE ALL OCCURRENCES OF 'õ' IN rv_text WITH 'õ'.
    REPLACE ALL OCCURRENCES OF 'ọ' IN rv_text WITH 'ọ'.

    REPLACE ALL OCCURRENCES OF 'ố' IN rv_text WITH 'ố'.
    REPLACE ALL OCCURRENCES OF 'ồ' IN rv_text WITH 'ồ'.
    REPLACE ALL OCCURRENCES OF 'ổ' IN rv_text WITH 'ổ'.
    REPLACE ALL OCCURRENCES OF 'ỗ' IN rv_text WITH 'ỗ'.
    REPLACE ALL OCCURRENCES OF 'ộ' IN rv_text WITH 'ộ'.

    REPLACE ALL OCCURRENCES OF 'ớ' IN rv_text WITH 'ớ'.
    REPLACE ALL OCCURRENCES OF 'ờ' IN rv_text WITH 'ờ'.
    REPLACE ALL OCCURRENCES OF 'ở' IN rv_text WITH 'ở'.
    REPLACE ALL OCCURRENCES OF 'ỡ' IN rv_text WITH 'ỡ'.
    REPLACE ALL OCCURRENCES OF 'ợ' IN rv_text WITH 'ợ'.

    " ----- Dấu chữ u -----
    REPLACE ALL OCCURRENCES OF 'ú' IN rv_text WITH 'ú'.
    REPLACE ALL OCCURRENCES OF 'ù' IN rv_text WITH 'ù'.
    REPLACE ALL OCCURRENCES OF 'ủ' IN rv_text WITH 'ủ'.
    REPLACE ALL OCCURRENCES OF 'ũ' IN rv_text WITH 'ũ'.
    REPLACE ALL OCCURRENCES OF 'ụ' IN rv_text WITH 'ụ'.

    REPLACE ALL OCCURRENCES OF 'ứ' IN rv_text WITH 'ứ'.
    REPLACE ALL OCCURRENCES OF 'ừ' IN rv_text WITH 'ừ'.
    REPLACE ALL OCCURRENCES OF 'ử' IN rv_text WITH 'ử'.
    REPLACE ALL OCCURRENCES OF 'ữ' IN rv_text WITH 'ữ'.
    REPLACE ALL OCCURRENCES OF 'ự' IN rv_text WITH 'ự'.

    " ----- Dấu chữ y -----
    REPLACE ALL OCCURRENCES OF 'ý' IN rv_text WITH 'ý'.
    REPLACE ALL OCCURRENCES OF 'ỳ' IN rv_text WITH 'ỳ'.
    REPLACE ALL OCCURRENCES OF 'ỷ' IN rv_text WITH 'ỷ'.
    REPLACE ALL OCCURRENCES OF 'ỹ' IN rv_text WITH 'ỹ'.
    REPLACE ALL OCCURRENCES OF 'ỵ' IN rv_text WITH 'ỵ'.

    " ----- Dấu chữ d -----
    REPLACE ALL OCCURRENCES OF 'đ' IN rv_text WITH 'đ'.

    " Chú ý: bạn có thể mở rộng thêm nếu có các ký tự hiếm khác

  ENDMETHOD.
ENDCLASS.
