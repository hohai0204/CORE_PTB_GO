CLASS lcl_epoch DEFINITION .

  PUBLIC SECTION.

    CLASS-METHODS get_time
      IMPORTING i_milisecond TYPE abap_bool
      RETURNING
                VALUE(r_time) TYPE char13.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.

CLASS lcl_epoch IMPLEMENTATION.

* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Static Public Method ZCL_EPOCH=>GET_TIME
* +-------------------------------------------------------------------------------------------------+
* | [<-()] VALUE                          TYPE        NUMC13
* +--------------------------------------------------------------------------------------</SIGNATURE>
  METHOD get_time.

    DATA time TYPE tzntstmpl.
    DATA str1 TYPE string.
    DATA str2 TYPE string.
    DATA tstmp1 TYPE p.
    DATA tstmp2 TYPE p.
    DATA secs TYPE tzntstmpl.

    GET TIME STAMP FIELD time.

    tstmp1 = floor( time ).
    tstmp2 = '19700101000000'.

    TRY.
        secs = cl_abap_tstmp=>subtract(
          tstmp1 = tstmp1
          tstmp2 = tstmp2
        ).
        ##NO_HANDLER
      CATCH cx_parameter_invalid_range .
        ##NO_HANDLER
      CATCH cx_parameter_invalid_type .
    ENDTRY.

    str1 = secs.
    str2 = time.

    CONDENSE: str1, str2.

    r_time = str1(10). "Second
    IF i_milisecond = abap_true.
      r_time = str1(10) && str2+15(3). "Milisecond
    ENDIF.


  ENDMETHOD.
ENDCLASS.
