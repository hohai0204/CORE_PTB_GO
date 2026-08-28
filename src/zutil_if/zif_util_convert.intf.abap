INTERFACE zif_util_convert
  PUBLIC .
  TYPES xml TYPE string .
  TYPES:
    BEGIN OF ty_name_mapping_xml_json,
      xml  TYPE xml,
      json TYPE string,
    END OF ty_name_mapping_xml_json .
  TYPES:
    name_mapping_xml_json    TYPE HASHED TABLE OF ty_name_mapping_xml_json WITH UNIQUE KEY xml .

* Convert abap2json, json2abap using class /ui2/cl_json

  METHODS clean_address
    IMPORTING i_address      TYPE string
    RETURNING VALUE(r_clean) TYPE string.

  METHODS abap2xml
    IMPORTING ia_abap            TYPE any
    RETURNING VALUE(rv_xml_data) TYPE xml.

  METHODS abap2xml_xstring
    IMPORTING ia_abap            TYPE any
    RETURNING VALUE(rv_xml_data) TYPE xstring.

  METHODS xml2abap
    IMPORTING iv_xml TYPE xml
    CHANGING  data   TYPE data.

  METHODS json2xml
    IMPORTING iv_json            TYPE /ui2/cl_json=>json
    RETURNING VALUE(rv_xml_data) TYPE xml.

  METHODS xml2json
    IMPORTING iv_xml              TYPE xml
              it_name_mappings    TYPE name_mapping_xml_json OPTIONAL
    RETURNING VALUE(rv_json_data) TYPE /ui2/cl_json=>json.

  METHODS abaptype2xml
    IMPORTING
              i_tabtype_name TYPE string                "Tên table type, ví dụ: 'ZTT_BP'
              i_rows         TYPE i      DEFAULT 0      "Số dòng giả để fill
              i_fill_dummy   TYPE abap_bool DEFAULT abap_false
    RETURNING VALUE(r_xml)   TYPE string.

ENDINTERFACE.
