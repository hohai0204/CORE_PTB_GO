INTERFACE zif_xml_converter
  PUBLIC .
  TYPES xml TYPE string.

  METHODS abap2xml
    IMPORTING ia_abap            TYPE any
    RETURNING VALUE(rv_xml_data) TYPE xml.

  METHODS abap2xml_xstring
    IMPORTING ia_abap            TYPE any
    RETURNING VALUE(rv_xml_data) TYPE xstring.
ENDINTERFACE.
