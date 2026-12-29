CLASS ltcl_source DEFINITION DEFERRED.
CLASS zabapdoc_cl_adoc_pdf_source DEFINITION LOCAL FRIENDS ltcl_source.

CLASS ltcl_source DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    "! a class as somebody pastes it: comments, chains, types of its own
    DATA mv_class TYPE string.

    METHODS setup.

    METHODS name_of_the_class      FOR TESTING.
    METHODS fields_of_the_class    FOR TESTING.
    METHODS fields_declared_oddly  FOR TESTING.
    METHODS text_of_a_class        FOR TESTING.
    METHODS text_of_a_method       FOR TESTING.
    METHODS text_as_it_is          FOR TESTING.
    METHODS method_of_a_text       FOR TESTING.
    METHODS method_in_statements   FOR TESTING.
    METHODS class_with_another_form FOR TESTING.
    METHODS class_without_the_method FOR TESTING.
    METHODS class_without_a_body   FOR TESTING.
    METHODS class_of_a_form        FOR TESTING.
    METHODS class_of_a_form_with_a_block FOR TESTING.
    METHODS class_of_a_form_with_types FOR TESTING.
    METHODS class_of_a_form_with_image FOR TESTING.
    METHODS class_of_an_empty_form FOR TESTING.
    METHODS definition_and_the_rest FOR TESTING.
    METHODS interface_of_a_form    FOR TESTING.
    METHODS sample_data_of_a_source FOR TESTING.
    METHODS sample_data_that_is_none FOR TESTING.
    METHODS sample_data_step_by_step FOR TESTING.
    METHODS call_of_a_class        FOR TESTING.
    METHODS call_for_702           FOR TESTING.
    METHODS numeric_text_length    FOR TESTING.
    METHODS check_a_good_class     FOR TESTING.
    METHODS check_finds_problems   FOR TESTING.
    METHODS type_of_the_dictionary FOR TESTING.
    METHODS class_of_a_form_with_areas FOR TESTING.
    METHODS class_of_a_form_with_deep_rows FOR TESTING.

ENDCLASS.

CLASS ltcl_source IMPLEMENTATION.

  METHOD setup.
    mv_class =
      |CLASS zcl_my_note DEFINITION PUBLIC FINAL CREATE PUBLIC.\n| &&
      |\n| &&
      |  PUBLIC SECTION.\n| &&
      |\n| &&
      |    " a delivery note. With a period, and a `backquote` in the comment.\n| &&
      |    INTERFACES zmy_if_pdf_data.\n| &&
      |\n| &&
      |    TYPES:\n| &&
      |      BEGIN OF ty_s_address,\n| &&
      |        street TYPE string,\n| &&
      |        city   TYPE string,\n| &&
      |      END OF ty_s_address.\n| &&
      |    TYPES:\n| &&
      |      BEGIN OF ty_s_item,\n| &&
      |        posnr TYPE i,\n| &&
      |        arktx TYPE string,\n| &&
      |        lfimg TYPE p LENGTH 8 DECIMALS 2,\n| &&
      |      END OF ty_s_item.\n| &&
      |    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH EMPTY KEY.\n| &&
      |\n| &&
      |    CONSTANTS c_kind TYPE string VALUE `NOTE.`.\n| &&
      |    CLASS-DATA gv_count TYPE i.\n| &&
      |* a comment line. DATA not_this TYPE i.\n| &&
      |    DATA vbeln   TYPE vbak-vbeln. " the number\n| &&
      |    DATA name    TYPE string.\n| &&
      |    DATA address TYPE ty_s_address.\n| &&
      |    DATA t_items TYPE ty_t_item.\n| &&
      |\n| &&
      |    METHODS read IMPORTING vbeln TYPE clike.\n| &&
      |\n| &&
      |  PRIVATE SECTION.\n| &&
      |    DATA secret TYPE string.\n| &&
      |\n| &&
      |ENDCLASS.\n| &&
      |\n| &&
      |CLASS zcl_my_note IMPLEMENTATION.\n| &&
      |\n| &&
      |  METHOD read.\n| &&
      |    me->vbeln = vbeln.\n| &&
      |  ENDMETHOD.\n| &&
      |\n| &&
      |  METHOD zmy_if_pdf_data~get.\n| &&
      |\n| &&
      |    " written by the editor - a `backquote` here must not count\n| &&
      |    result = `<form version="1"><FORMAT>A5</FORMAT><T_ELEMENT><item><TYPE>TEXT</TYPE>` &&\n| &&
      |             `<TEXT>a ```` b</TEXT></item></T_ELEMENT></form>`.\n| &&
      |\n| &&
      |  ENDMETHOD.\n| &&
      |\n| &&
      |ENDCLASS.\n|.
  ENDMETHOD.

  METHOD name_of_the_class.
    cl_abap_unit_assert=>assert_equals( exp = `ZCL_MY_NOTE` act = zabapdoc_cl_adoc_pdf_source=>class_name( mv_class ) ).
    " a method, a text, nothing: no class
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_source=>class_name( `  METHOD x~get. ENDMETHOD.` ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_source=>class_name( `<form></form>` ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_source=>class_name( `` ) ).
    " a comment that says DEFINITION in front of the class
    cl_abap_unit_assert=>assert_equals(
        exp = `ZCL_B`
        act = zabapdoc_cl_adoc_pdf_source=>class_name( |" the old DEFINITION was wrong\nclass zcl_b definition public.| ) ).
  ENDMETHOD.

  METHOD fields_of_the_class.
    " the public instance attributes, in the order they are declared: a
    " value, the components of a structure, a table with its columns
    DATA lt_field TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_field.
    DATA temp1 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_field.
    DATA temp2 LIKE LINE OF temp1.
    DATA lt_expected LIKE temp1.
    lt_field = zabapdoc_cl_adoc_pdf_source=>fields( mv_class ).
    CLEAR temp1.
    CLEAR temp2.
    temp2-path = `VBELN`.
    temp2-kind = `VALUE`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-path = `NAME`.
    temp2-kind = `VALUE`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-path = `ADDRESS-STREET`.
    temp2-kind = `VALUE`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-path = `ADDRESS-CITY`.
    temp2-kind = `VALUE`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-path = `T_ITEMS`.
    temp2-kind = `TABLE`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-path = `POSNR`.
    temp2-kind = `COLUMN`.
    temp2-parent = `T_ITEMS`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-path = `ARKTX`.
    temp2-kind = `COLUMN`.
    temp2-parent = `T_ITEMS`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-path = `LFIMG`.
    temp2-kind = `COLUMN`.
    temp2-parent = `T_ITEMS`.
    INSERT temp2 INTO TABLE temp1.
    lt_expected = temp1.
    cl_abap_unit_assert=>assert_equals( exp = lt_expected act = lt_field ).
    " no class, no fields
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_source=>fields( `DATA x TYPE i.` ) ).
  ENDMETHOD.

  METHOD fields_declared_oddly.
    " a chain of attributes, a structure and a table declared with the
    " attribute, a structure in a structure, a type that names another, a
    " type of the class written with the class, a length in parentheses,
    " references, a table of a type the source does not know
    DATA lv_class TYPE string.
    DATA temp3 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_field.
    DATA temp4 LIKE LINE OF temp3.
    DATA lt_expected LIKE temp3.
    lv_class =
      |class zcl_odd definition public.\n  public section.\n| &&
      |    types ty_name type string.\n| &&
      |    types: begin of ty_s_row, a type i, b type ty_name, end of ty_s_row,\n| &&
      |           ty_t_row type sorted table of ty_s_row with unique key a,\n| &&
      |           ty_t_alias type ty_t_row.\n| &&
      |    data: one type ty_name, two(10) type c,\n| &&
      |          begin of head, city type string,\n| &&
      |            begin of geo, lat type f, end of geo,\n| &&
      |          end of head.\n| &&
      |    data t_direct type standard table of zcl_odd=>ty_s_row with default key.\n| &&
      |    data t_alias type ty_t_alias.\n| &&
      |    data t_unknown type table of mara.\n| &&
      |    data t_ddic type ztt_any.\n| &&
      |    data o_ref type ref to object.\n| &&
      |    data t_refs type standard table of ref to object with empty key.\n| &&
      |endclass.\n|.
    CLEAR temp3.
    CLEAR temp4.
    temp4-path = `ONE`.
    temp4-kind = `VALUE`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `TWO`.
    temp4-kind = `VALUE`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `HEAD-CITY`.
    temp4-kind = `VALUE`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `HEAD-GEO-LAT`.
    temp4-kind = `VALUE`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `T_DIRECT`.
    temp4-kind = `TABLE`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `A`.
    temp4-kind = `COLUMN`.
    temp4-parent = `T_DIRECT`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `B`.
    temp4-kind = `COLUMN`.
    temp4-parent = `T_DIRECT`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `T_ALIAS`.
    temp4-kind = `TABLE`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `A`.
    temp4-kind = `COLUMN`.
    temp4-parent = `T_ALIAS`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `B`.
    temp4-kind = `COLUMN`.
    temp4-parent = `T_ALIAS`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `T_UNKNOWN`.
    temp4-kind = `TABLE`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `T_DDIC`.
    temp4-kind = `VALUE`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `T_REFS`.
    temp4-kind = `TABLE`.
    INSERT temp4 INTO TABLE temp3.
    lt_expected = temp3.
    cl_abap_unit_assert=>assert_equals( exp = lt_expected
                                        act = zabapdoc_cl_adoc_pdf_source=>fields( lv_class ) ).
  ENDMETHOD.

  METHOD text_of_a_class.
    DATA ls_form TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp5> LIKE LINE OF ls_form-t_element.
    DATA temp6 LIKE sy-tabix.
    " the literals of get( ) - not those of the rest of the class, not the
    " backquotes of a comment - joined, a doubled backquote one
    cl_abap_unit_assert=>assert_equals(
        exp = '<form version="1"><FORMAT>A5</FORMAT><T_ELEMENT><item><TYPE>TEXT</TYPE><TEXT>a `` b</TEXT></item></T_ELEMENT></form>'
        act = zabapdoc_cl_adoc_pdf_source=>form_text( mv_class ) ).
    " and it is a form
    ls_form = zabapdoc_cl_adoc_pdf_form=>parse( zabapdoc_cl_adoc_pdf_source=>form_text( mv_class ) ).
    cl_abap_unit_assert=>assert_equals( exp = `A5` act = ls_form-format ).
    temp6 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 'a `` b' act = <temp5>-text ).
  ENDMETHOD.

  METHOD text_of_a_method.
    DATA lv_method TYPE string.
    lv_method = |  METHOD zif_any~get.\n\n    result = `<form>` &&\n             `</form>`.\n\n  ENDMETHOD.\n|.
    cl_abap_unit_assert=>assert_equals( exp = `<form></form>`
                                        act = zabapdoc_cl_adoc_pdf_source=>form_text( lv_method ) ).
    " a method that returns nothing, a class that has no method
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_source=>form_text( |METHOD zif_any~get.\nENDMETHOD.| ) ).
    cl_abap_unit_assert=>assert_initial(
        zabapdoc_cl_adoc_pdf_source=>form_text( |CLASS zcl_a DEFINITION.\n  PUBLIC SECTION.\n    DATA a TYPE string VALUE `x`.\nENDCLASS.| ) ).
  ENDMETHOD.

  METHOD text_as_it_is.
    cl_abap_unit_assert=>assert_equals( exp = `<form><A>1</A></form>`
                                        act = zabapdoc_cl_adoc_pdf_source=>form_text( `<form><A>1</A></form>` ) ).
    " literals without a method around them
    cl_abap_unit_assert=>assert_equals( exp = `<form></form>`
                                        act = zabapdoc_cl_adoc_pdf_source=>form_text( 'result = `<form>` && `</form>`.' ) ).
  ENDMETHOD.

  METHOD method_of_a_text.
    cl_abap_unit_assert=>assert_equals(
        exp = |  METHOD zif_any~get.\n\n    result = `<form>a ``b``</form>`.\n\n  ENDMETHOD.\n|
        act = zabapdoc_cl_adoc_pdf_source=>method_get( text      = '<form>a `b`</form>'
                                                       interface = `ZIF_ANY` ) ).
    " no text: a method that returns none
    cl_abap_unit_assert=>assert_equals(
        exp = |  METHOD zif_any~get.\n\n    result = ``.\n\n  ENDMETHOD.\n|
        act = zabapdoc_cl_adoc_pdf_source=>method_get( text      = ``
                                                       interface = `zif_any` ) ).
  ENDMETHOD.

  METHOD method_in_statements.
    " 100 characters a literal, 100 literals a statement - and the text
    " comes back out of it
    DATA lv_text TYPE string.
    DATA lv_method TYPE string.
    DATA lv_line_feed TYPE string.
    TYPES temp1 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_line TYPE temp1.
    DATA lv_line LIKE LINE OF lt_line.
      DATA temp2 TYPE xsdboolean.
    lv_text = repeat( val = '0123456789`'
                            occ = 2000 ).
    lv_method = zabapdoc_cl_adoc_pdf_source=>method_get( text      = lv_text
                                                               interface = `zif_any` ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = count( val = lv_method
                                                     sub = `result = result &&` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = count( val = lv_method
                                                     sub = |`.\n| ) ).
    lv_line_feed = |\n|.
    SPLIT lv_method AT lv_line_feed INTO TABLE lt_line.
    LOOP AT lt_line INTO lv_line.
      temp2 = boolc( strlen( lv_line ) <= 220 ).
      cl_abap_unit_assert=>assert_true( temp2 ).
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( exp = lv_text
                                        act = zabapdoc_cl_adoc_pdf_source=>form_text( lv_method ) ).
  ENDMETHOD.

  METHOD class_with_another_form.
    " the method the class has returns the new text; its first line - the
    " interface as this class names it - and everything else stay
    DATA lv_class TYPE string.
    DATA temp3 TYPE xsdboolean.
    DATA temp4 TYPE xsdboolean.
    DATA temp5 TYPE xsdboolean.
    DATA lv_again TYPE string.
    lv_class = zabapdoc_cl_adoc_pdf_source=>with_form( val       = mv_class
                                                             text      = `<form><FORMAT>A3</FORMAT></form>`
                                                             interface = `zabapdoc_if_adoc_pdf_data` ).
    cl_abap_unit_assert=>assert_equals( exp = `<form><FORMAT>A3</FORMAT></form>`
                                        act = zabapdoc_cl_adoc_pdf_source=>form_text( lv_class ) ).
    temp3 = boolc( lv_class CS |  METHOD zmy_if_pdf_data~get.\n\n    result = `<form><FORMAT>A3</FORMAT></form>`.\n\n  ENDMETHOD.\n\nENDCLASS.| ).
    cl_abap_unit_assert=>assert_true(
        temp3 ).
    temp4 = boolc( lv_class CS `A5` ).
    cl_abap_unit_assert=>assert_false( temp4 ).
    temp5 = boolc( lv_class CS |  METHOD read.\n    me->vbeln = vbeln.\n  ENDMETHOD.| ).
    cl_abap_unit_assert=>assert_true( temp5 ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_source=>fields( mv_class )
                                        act = zabapdoc_cl_adoc_pdf_source=>fields( lv_class ) ).
    " and once more: what was written is read and replaced the same way
    lv_again = zabapdoc_cl_adoc_pdf_source=>with_form( val       = lv_class
                                                             text      = `<form></form>`
                                                             interface = `zabapdoc_if_adoc_pdf_data` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = lv_again sub = `~get.` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `<form></form>` act = zabapdoc_cl_adoc_pdf_source=>form_text( lv_again ) ).
  ENDMETHOD.

  METHOD class_without_the_method.
    " an implementation without get( ): the method is added, for the
    " interface the class names
    DATA lv_class TYPE string.
    DATA lv_result TYPE string.
    lv_class =
      |CLASS zcl_new DEFINITION PUBLIC.\n  PUBLIC SECTION.\n    INTERFACES zmy_if_pdf_data.\n    DATA a TYPE string.\n| &&
      |ENDCLASS.\n\nCLASS zcl_new IMPLEMENTATION.\n\nENDCLASS.\n|.
    lv_result = zabapdoc_cl_adoc_pdf_source=>with_form( val       = lv_class
                                                              text      = `<form></form>`
                                                              interface = `zabapdoc_if_adoc_pdf_data` ).
    cl_abap_unit_assert=>assert_equals(
        exp = |CLASS zcl_new DEFINITION PUBLIC.\n  PUBLIC SECTION.\n    INTERFACES zmy_if_pdf_data.\n    DATA a TYPE string.\n| &&
              |ENDCLASS.\n\nCLASS zcl_new IMPLEMENTATION.\n\n| &&
              |  METHOD zmy_if_pdf_data~get.\n\n    result = `<form></form>`.\n\n  ENDMETHOD.\n\nENDCLASS.\n|
        act = lv_result ).
  ENDMETHOD.

  METHOD class_without_a_body.
    " a definition alone: an implementation with the method, for the
    " interface of the editor when the class names none
    DATA lv_class TYPE string.
    DATA lv_result TYPE string.
    lv_class = |CLASS zcl_new DEFINITION PUBLIC.\n  PUBLIC SECTION.\n    DATA a TYPE string.\nENDCLASS.|.
    lv_result = zabapdoc_cl_adoc_pdf_source=>with_form( val       = lv_class
                                                              text      = `<form></form>`
                                                              interface = `zabapdoc_if_adoc_pdf_data` ).
    cl_abap_unit_assert=>assert_equals(
        exp = |CLASS zcl_new DEFINITION PUBLIC.\n  PUBLIC SECTION.\n    DATA a TYPE string.\nENDCLASS.\n\n| &&
              |CLASS zcl_new IMPLEMENTATION.\n\n| &&
              |  METHOD zabapdoc_if_adoc_pdf_data~get.\n\n    result = `<form></form>`.\n\n  ENDMETHOD.\n\nENDCLASS.\n|
        act = lv_result ).
  ENDMETHOD.

  METHOD class_of_a_form.
    " a form without a class: the fields it names are the attributes. A
    " field of a structure makes the structure, a table element the table,
    " an image that comes from the data its bytes; a name that is no name
    " and the numbers of the pages make nothing
    DATA ls_form TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp7 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp8 LIKE LINE OF temp7.
    DATA temp1 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp2 LIKE LINE OF temp1.
    ls_form = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    ls_form-header = `Note {VBELN}, page {page} of {pages}`.
    CLEAR temp7.
    CLEAR temp8.
    temp8-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp8-text = `{NAME} in {address-city}, {ADDRESS-GEO-LAT} {VBELN} {1BAD} {a b} {open`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp8-source = `t_items`.
    CLEAR temp1.
    temp2-name = `posnr`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `ARKTX`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = ``.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `posnr`.
    INSERT temp2 INTO TABLE temp1.
    temp8-t_column = temp1.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp8-source = `LOGO`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp8-source = `NAME`.
    INSERT temp8 INTO TABLE temp7.
    ls_form-t_element = temp7.
    cl_abap_unit_assert=>assert_equals(
        exp = |CLASS zcl_my_form DEFINITION\n  PUBLIC\n  FINAL\n  CREATE PUBLIC.\n\n| &&
              |  PUBLIC SECTION.\n\n| &&
              |    INTERFACES zabapdoc_if_adoc_pdf_data.\n\n| &&
              |    TYPES:\n      BEGIN OF ty_s_address_geo,\n        lat TYPE string,\n      END OF ty_s_address_geo.\n| &&
              |    TYPES:\n      BEGIN OF ty_s_address,\n        city TYPE string,\n        geo TYPE ty_s_address_geo,\n| &&
              |      END OF ty_s_address.\n| &&
              |    TYPES:\n      BEGIN OF ty_s_t_items,\n        posnr TYPE string,\n        arktx TYPE string,\n| &&
              |      END OF ty_s_t_items.\n| &&
              |    TYPES ty_t_t_items TYPE STANDARD TABLE OF ty_s_t_items WITH DEFAULT KEY.\n\n| &&
              |    DATA vbeln TYPE string.\n| &&
              |    DATA name TYPE string.\n| &&
              |    DATA address TYPE ty_s_address.\n| &&
              |    DATA t_items TYPE ty_t_t_items.\n| &&
              |    DATA logo TYPE xstring.\n\n| &&
              |  PROTECTED SECTION.\n  PRIVATE SECTION.\nENDCLASS.\n\n\n| &&
              |CLASS zcl_my_form IMPLEMENTATION.\n\n| &&
              |  METHOD zabapdoc_if_adoc_pdf_data~get.\n\n    result = `<form></form>`.\n\n  ENDMETHOD.\n\nENDCLASS.\n|
        act = zabapdoc_cl_adoc_pdf_source=>class_of_form( name      = `ZCL_MY_FORM`
                                                          interface = `zabapdoc_if_adoc_pdf_data`
                                                          form      = ls_form
                                                          text      = `<form></form>` ) ).
  ENDMETHOD.

  METHOD class_of_a_form_with_a_block.
    " a REPEAT element makes a table of what its block names; a
    " placeholder with a format is a date, a time, a number; a condition
    " names a field as a text does
    DATA ls_form TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp9 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp10 LIKE LINE OF temp9.
    DATA lv_class TYPE string.
    DATA lt_field TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_field.
    DATA temp6 TYPE xsdboolean.
    DATA temp1 LIKE sy-subrc.
    DATA temp7 TYPE xsdboolean.
    DATA temp2 LIKE sy-subrc.
    ls_form = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp9.
    CLEAR temp10.
    temp10-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp10-text = `{BUDAT:date} {UZEIT:time} {HEAD-NETWR:amount:EUR}`.
    temp10-condition = `!HEAD-KUNNR`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp10-name = `ITEM`.
    temp10-source = `it_items`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp10-block = `ITEM`.
    temp10-text = `{POSNR} {MENGE:number:3} {HEAD-NAME}`.
    temp10-condition = `ARKTX`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp10-block = `LOST`.
    temp10-text = `{FOUND}`.
    INSERT temp10 INTO TABLE temp9.
    ls_form-t_element = temp9.
    lv_class = zabapdoc_cl_adoc_pdf_source=>class_of_form( name      = `ZCL_MY_FORM`
                                                                 interface = `zif_any`
                                                                 form      = ls_form
                                                                 text      = `<form></form>` ).
    cl_abap_unit_assert=>assert_equals(
        exp = |    TYPES:\n      BEGIN OF ty_s_head,\n        netwr TYPE p LENGTH 16 DECIMALS 2,\n| &&
              |        kunnr TYPE string,\n        name TYPE string,\n      END OF ty_s_head.\n| &&
              |    TYPES:\n      BEGIN OF ty_s_it_items,\n        posnr TYPE string,\n| &&
              |        menge TYPE p LENGTH 16 DECIMALS 2,\n        arktx TYPE string,\n      END OF ty_s_it_items.\n| &&
              |    TYPES ty_t_it_items TYPE STANDARD TABLE OF ty_s_it_items WITH DEFAULT KEY.\n\n| &&
              |    DATA budat TYPE d.\n| &&
              |    DATA uzeit TYPE t.\n| &&
              |    DATA head TYPE ty_s_head.\n| &&
              |    DATA found TYPE string.\n| &&
              |    DATA it_items TYPE ty_t_it_items.\n\n|
        act = substring_before( val = substring_after( val = lv_class
                                                       sub = |INTERFACES zif_any.\n\n| )
                                sub = `  PROTECTED SECTION.` ) ).
    " what the class declares is what the form names
    lt_field = zabapdoc_cl_adoc_pdf_source=>fields( lv_class ).
    READ TABLE lt_field WITH KEY path = `POSNR` parent = `IT_ITEMS` TRANSPORTING NO FIELDS.
    temp1 = sy-subrc.
    temp6 = boolc( temp1 = 0 ).
    cl_abap_unit_assert=>assert_true( temp6 ).
    READ TABLE lt_field WITH KEY path = `HEAD-NETWR` TRANSPORTING NO FIELDS.
    temp2 = sy-subrc.
    temp7 = boolc( temp2 = 0 ).
    cl_abap_unit_assert=>assert_true( temp7 ).
  ENDMETHOD.

  METHOD class_of_a_form_with_types.
    " an attribute with a type of its own is declared with it, and what
    " the form names of it makes no structure
    DATA ls_form TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp11 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp12 LIKE LINE OF temp11.
    DATA temp3 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp13 TYPE zabapdoc_cl_adoc_pdf_source=>ty_t_typed.
    DATA temp14 LIKE LINE OF temp13.
    DATA lv_class TYPE string.
    ls_form = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp11.
    CLEAR temp12.
    temp12-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp12-text = `{IS_T100-SPRSL} {IS_T100-TEXT} {NAME} {GV_TEST}`.
    INSERT temp12 INTO TABLE temp11.
    CLEAR temp12.
    temp12-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp12-source = `IT_ITEMS`.
    CLEAR temp3.
    temp4-name = `POSNR`.
    INSERT temp4 INTO TABLE temp3.
    temp12-t_column = temp3.
    INSERT temp12 INTO TABLE temp11.
    ls_form-t_element = temp11.
    CLEAR temp13.
    temp14-name = `is_t100`.
    temp14-type = `T100`.
    INSERT temp14 INTO TABLE temp13.
    temp14-name = `IT_ITEMS`.
    temp14-type = `ztt_items`.
    INSERT temp14 INTO TABLE temp13.
    temp14-name = `GV_TEST`.
    temp14-type = `xfeld`.
    INSERT temp14 INTO TABLE temp13.
    temp14-name = `1BAD`.
    temp14-type = `c`.
    INSERT temp14 INTO TABLE temp13.
    temp14-name = `EMPTY`.
    temp14-type = ``.
    INSERT temp14 INTO TABLE temp13.
    lv_class = zabapdoc_cl_adoc_pdf_source=>class_of_form(
        name      = `ZCL_MY_FORM`
        interface = `zif_any`
        form      = ls_form
        text      = `<form></form>`
        types     = temp13 ).
    cl_abap_unit_assert=>assert_equals(
        exp = |    DATA is_t100 TYPE t100.\n| &&
              |    DATA it_items TYPE ztt_items.\n| &&
              |    DATA gv_test TYPE xfeld.\n| &&
              |    DATA name TYPE string.\n\n|
        act = substring_before( val = substring_after( val = lv_class
                                                       sub = |INTERFACES zif_any.\n\n| )
                                sub = `  PROTECTED SECTION.` ) ).
  ENDMETHOD.

  METHOD class_of_a_form_with_image.
    " an image of the data is bytes: an attribute, or the last name of a
    " path into a structure - also one a text names fields of
    DATA ls_form TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp15 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp16 LIKE LINE OF temp15.
    DATA temp17 TYPE zabapdoc_cl_adoc_pdf_source=>ty_t_typed.
    DATA temp18 LIKE LINE OF temp17.
    DATA lv_class TYPE string.
    ls_form = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp15.
    CLEAR temp16.
    temp16-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp16-text = `{HEAD-NAME}`.
    INSERT temp16 INTO TABLE temp15.
    CLEAR temp16.
    temp16-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp16-source = `head-logo`.
    INSERT temp16 INTO TABLE temp15.
    CLEAR temp16.
    temp16-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp16-source = `STAMP`.
    INSERT temp16 INTO TABLE temp15.
    CLEAR temp16.
    temp16-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp16-source = `IS_T100-PICTURE`.
    INSERT temp16 INTO TABLE temp15.
    ls_form-t_element = temp15.
    CLEAR temp17.
    temp18-name = `IS_T100`.
    temp18-type = `t100`.
    INSERT temp18 INTO TABLE temp17.
    lv_class = zabapdoc_cl_adoc_pdf_source=>class_of_form( name      = `ZCL_MY_FORM`
                                                                 interface = `zif_any`
                                                                 form      = ls_form
                                                                 text      = `<form></form>`
                                                                 types     = temp17 ).
    cl_abap_unit_assert=>assert_equals(
        exp = |    TYPES:\n      BEGIN OF ty_s_head,\n        name TYPE string,\n        logo TYPE xstring,\n      END OF ty_s_head.\n\n| &&
              |    DATA is_t100 TYPE t100.\n| &&
              |    DATA head TYPE ty_s_head.\n| &&
              |    DATA stamp TYPE xstring.\n\n|
        act = substring_before( val = substring_after( val = lv_class
                                                       sub = |INTERFACES zif_any.\n\n| )
                                sub = `  PROTECTED SECTION.` ) ).
  ENDMETHOD.

  METHOD class_of_an_empty_form.
    " nothing named: a class without attributes, still a form
    DATA lv_class TYPE string.
    lv_class = zabapdoc_cl_adoc_pdf_source=>class_of_form( name      = `zcl_empty`
                                                                 interface = `zif_any`
                                                                 form      = zabapdoc_cl_adoc_pdf_form=>new_form( )
                                                                 text      = `<form></form>` ).
    cl_abap_unit_assert=>assert_equals(
        exp = |CLASS zcl_empty DEFINITION\n  PUBLIC\n  FINAL\n  CREATE PUBLIC.\n\n  PUBLIC SECTION.\n\n| &&
              |    INTERFACES zif_any.\n\n  PROTECTED SECTION.\n  PRIVATE SECTION.\nENDCLASS.\n\n\n| &&
              |CLASS zcl_empty IMPLEMENTATION.\n\n  METHOD zif_any~get.\n\n    result = `<form></form>`.\n\n  ENDMETHOD.\n\nENDCLASS.\n|
        act = lv_class ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_source=>fields( lv_class ) ).
  ENDMETHOD.

  METHOD definition_and_the_rest.
    " the definition part - what is maintained as the model - and what
    " follows it; together they are the class again
    DATA lv_definition TYPE string.
    DATA lv_implementation TYPE string.
    DATA temp8 TYPE xsdboolean.
    DATA temp9 TYPE xsdboolean.
    lv_definition = zabapdoc_cl_adoc_pdf_source=>definition( mv_class ).
    lv_implementation = zabapdoc_cl_adoc_pdf_source=>implementation( mv_class ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = find( val = lv_definition
                                                    sub = `CLASS zcl_my_note DEFINITION PUBLIC FINAL CREATE PUBLIC.` ) ).
    temp8 = boolc( lv_definition CS |    DATA secret TYPE string.\n\nENDCLASS.| ).
    cl_abap_unit_assert=>assert_true( temp8 ).
    cl_abap_unit_assert=>assert_equals( exp = `ENDCLASS.`
                                        act = substring( val = lv_definition
                                                         off = strlen( lv_definition ) - 9 ) ).
    temp9 = boolc( lv_definition CS `IMPLEMENTATION` ).
    cl_abap_unit_assert=>assert_false( temp9 ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = find( val = lv_implementation
                                                    sub = `CLASS zcl_my_note IMPLEMENTATION.` ) ).
    cl_abap_unit_assert=>assert_equals( exp = mv_class
                                        act = |{ lv_definition }\n\n{ lv_implementation }| ).
    " the fields and the form are where they belong
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_source=>fields( mv_class )
                                        act = zabapdoc_cl_adoc_pdf_source=>fields( lv_definition ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_source=>form_text( mv_class )
                                        act = zabapdoc_cl_adoc_pdf_source=>form_text( lv_implementation ) ).

    " a definition alone, one that is not finished, a text that is none
    cl_abap_unit_assert=>assert_equals( exp = lv_definition
                                        act = zabapdoc_cl_adoc_pdf_source=>definition( lv_definition ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_source=>implementation( lv_definition ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = |class zcl_a definition.\n  public section.\n    data a type |
        act = zabapdoc_cl_adoc_pdf_source=>definition( |" first\nclass zcl_a definition.\n  public section.\n    data a type | ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_source=>definition( `<form></form>` ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_source=>implementation( `<form></form>` ) ).
  ENDMETHOD.

  METHOD interface_of_a_form.
    cl_abap_unit_assert=>assert_true( zabapdoc_cl_adoc_pdf_source=>has_interface( mv_class ) ).
    " under every name a copy gives it: the catalog's, a consumer's (z2ui5_if_utk_pdf_data)
    cl_abap_unit_assert=>assert_true(
        zabapdoc_cl_adoc_pdf_source=>has_interface( |CLASS zcl_a DEFINITION.\n  PUBLIC SECTION.\n    INTERFACES zabapdoc_if_adoc_pdf_data.\nENDCLASS.| ) ).
    cl_abap_unit_assert=>assert_true(
        zabapdoc_cl_adoc_pdf_source=>has_interface( |CLASS zcl_a DEFINITION.\n  PUBLIC SECTION.\n    INTERFACES z2ui5_if_utk_pdf_data.\nENDCLASS.| ) ).
    cl_abap_unit_assert=>assert_false(
        zabapdoc_cl_adoc_pdf_source=>has_interface( |CLASS zcl_a DEFINITION.\n  PUBLIC SECTION.\n    INTERFACES zif_other.\nENDCLASS.| ) ).
    " in a comment it is not named
    cl_abap_unit_assert=>assert_false(
        zabapdoc_cl_adoc_pdf_source=>has_interface( |CLASS zcl_a DEFINITION.\n  PUBLIC SECTION.\n    " INTERFACES zabapdoc_if_adoc_pdf_data.\nENDCLASS.| ) ).
  ENDMETHOD.

  METHOD sample_data_of_a_source.
    " a class nobody can create still prints with values: a structure of
    " its public attributes, filled like an instance would be
    DATA lr_data TYPE REF TO data.
    FIELD-SYMBOLS <data> TYPE data.
    DATA lt_data TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_field.
    DATA lt_source TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_field.
    DATA ls_form TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp19 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp20 LIKE LINE OF temp19.
    DATA temp5 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp6 LIKE LINE OF temp5.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA temp10 TYPE xsdboolean.
    lr_data = zabapdoc_cl_adoc_pdf_source=>sample_data( mv_class ).
    cl_abap_unit_assert=>assert_bound( lr_data ).
    ASSIGN lr_data->* TO <data>.
    cl_abap_unit_assert=>assert_equals(
        exp = `VBELN / NAME / CITY / {SECRET}`
        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{VBELN} / {NAME} / {ADDRESS-CITY} / {SECRET}`
                                                  data = <data> ) ).
    " the same fields the source lists
    lt_data = zabapdoc_cl_adoc_pdf_form=>fields( <data> ).
    lt_source = zabapdoc_cl_adoc_pdf_source=>fields( mv_class ).
    SORT lt_data BY parent path.
    SORT lt_source BY parent path.
    cl_abap_unit_assert=>assert_equals( exp = lt_source act = lt_data ).

    " and a form prints its table with three rows of it
    ls_form = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp19.
    temp20-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp20-source = `T_ITEMS`.
    CLEAR temp5.
    temp6-name = `POSNR`.
    temp6-title = `Item`.
    INSERT temp6 INTO TABLE temp5.
    temp6-name = `LFIMG`.
    temp6-title = `Quantity`.
    INSERT temp6 INTO TABLE temp5.
    temp20-t_column = temp5.
    INSERT temp20 INTO TABLE temp19.
    ls_form-t_element = temp19.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ls_form
                                                     data = <data> ).
    lv_content = lo_pdf->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 8
                                        act = count( val = lv_content
                                                     sub = ` Tj` ) ).
    temp10 = boolc( lv_content CS |{ lo_pdf->font( `Helvetica` )->encode( `37.50` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp10 ).
  ENDMETHOD.

  METHOD sample_data_step_by_step.
    " sample_data( ) leaves a preview without data when one of its steps
    " fails, and says nothing about it. Here the steps run one by one and an
    " attribute at a time, so a system that refuses one names the step, the
    " attribute and what it said
    DATA lt_node TYPE zabapdoc_cl_adoc_pdf_context=>ty_t_type_node.
    DATA lr_data TYPE REF TO data.
    DATA lv_what TYPE string.
    DATA lx_step TYPE REF TO cx_root.

    FIELD-SYMBOLS <data> TYPE any.

    DATA ls_declared TYPE zabapdoc_cl_adoc_pdf_source=>ty_s_declared.
    DATA ls_attribute LIKE LINE OF ls_declared-t_attribute.
      DATA temp21 TYPE zabapdoc_cl_adoc_pdf_context=>ty_s_type_node.
      DATA temp11 TYPE xsdboolean.
    ls_declared = zabapdoc_cl_adoc_pdf_source=>declared( mv_class ).
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = lines( ls_declared-t_attribute )
                                        msg = `the public attributes of the source` ).

    LOOP AT ls_declared-t_attribute INTO ls_attribute.
      lv_what = |{ ls_attribute-name } TYPE { ls_attribute-type }|.
      cl_abap_unit_assert=>assert_true( act = zabapdoc_cl_adoc_pdf_source=>is_name( ls_attribute-name )
                                        msg = |no name of a component: { lv_what }| ).

      " the declaration as nodes
      CLEAR lt_node.
      CLEAR temp21.
      temp21-id = 1.
      temp21-kind = `S`.
      INSERT temp21 INTO TABLE lt_node.
      TRY.
          zabapdoc_cl_adoc_pdf_source=>nodes_of( EXPORTING declared = ls_declared
                                                           type     = ls_attribute-type
                                                           depth    = 0
                                                           parent   = 1
                                                           name     = ls_attribute-name
                                                 CHANGING  nodes    = lt_node ).
        CATCH cx_root INTO lx_step.
          cl_abap_unit_assert=>fail( |nodes of { lv_what }: { lx_step->get_text( ) }| ).
      ENDTRY.
      temp11 = boolc( lines( lt_node ) > 1 ).
      cl_abap_unit_assert=>assert_true( act = temp11
                                        msg = |no node of { lv_what }| ).

      " the nodes as a type, and data of it
      CLEAR lr_data.
      TRY.
          lr_data = zabapdoc_cl_adoc_pdf_context=>rtti_create_data_by_nodes( lt_node ).
        CATCH cx_root INTO lx_step.
          cl_abap_unit_assert=>fail( |type of { lv_what }: { lx_step->get_text( ) }| ).
      ENDTRY.
      cl_abap_unit_assert=>assert_bound( act = lr_data
                                         msg = |no data of { lv_what }| ).

      " the data with its sample values
      ASSIGN lr_data->* TO <data>.
      TRY.
          zabapdoc_cl_adoc_pdf_form=>sample( CHANGING data = <data> ).
        CATCH cx_root INTO lx_step.
          cl_abap_unit_assert=>fail( |values of { lv_what }: { lx_step->get_text( ) }| ).
      ENDTRY.
      cl_abap_unit_assert=>assert_not_initial( act = <data>
                                               msg = |no value of { lv_what }| ).
      cl_abap_unit_assert=>assert_not_initial( act = zabapdoc_cl_adoc_pdf_form=>fields( <data> )
                                               msg = |no field of { lv_what }| ).
    ENDLOOP.
  ENDMETHOD.

  METHOD sample_data_that_is_none.
    DATA lr_data TYPE REF TO data.
    FIELD-SYMBOLS <data> TYPE data.
    " nothing declared, no class, a source somebody is in the middle of
    cl_abap_unit_assert=>assert_not_bound(
        zabapdoc_cl_adoc_pdf_source=>sample_data( |CLASS zcl_a DEFINITION.\n  PUBLIC SECTION.\nENDCLASS.| ) ).
    cl_abap_unit_assert=>assert_not_bound( zabapdoc_cl_adoc_pdf_source=>sample_data( `` ) ).
    lr_data = zabapdoc_cl_adoc_pdf_source=>sample_data(
        |CLASS zcl_a DEFINITION.\n  PUBLIC SECTION.\n    DATA ok TYPE string.\n    DATA ok TYPE i.\n    DATA 1bad TYPE i.\n| &&
        |    DATA o_ref TYPE REF TO object.\n    TYPES: BEGIN OF ty_s_empty, END OF ty_s_empty.\n| &&
        |    DATA empty TYPE ty_s_empty.\n    DATA t_of TYPE STANDARD TABLE OF ty_s_empty.\n    DATA half TYPE | ).
    cl_abap_unit_assert=>assert_bound( lr_data ).
    ASSIGN lr_data->* TO <data>.
    cl_abap_unit_assert=>assert_equals( exp = `OK`
                                        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{OK}`
                                                                                  data = <data> ) ).
  ENDMETHOD.

  METHOD call_of_a_class.
    " how a program prints the form: a value per attribute, by its type
    cl_abap_unit_assert=>assert_equals(
        exp = |" Print the form zcl_my_note: an instance, its attributes, one call.\n| &&
              |DATA(lo_form) = NEW zcl_my_note( ).\n\n| &&
              |" the data of this print\n| &&
              |lo_form->vbeln = `...`.\n| &&
              |lo_form->name = `...`.\n| &&
              |lo_form->address-street = `...`.\n| &&
              |lo_form->address-city = `...`.\n| &&
              |INSERT VALUE #( posnr = 1\n                arktx = `...`\n                lfimg = 1 ) INTO TABLE lo_form->t_items.\n\n| &&
              |" the file, as an xstring - to download, to mail, to store\n| &&
              |DATA(lv_pdf) = zabapdoc_cl_adoc_pdf_form=>print( lo_form ).\n|
        act = zabapdoc_cl_adoc_pdf_source=>call_example( val        = mv_class
                                                         form_class = `ZABAPDOC_CL_ADOC_PDF_FORM` ) ).
    " no attributes: nothing to fill; no class: no call
    cl_abap_unit_assert=>assert_equals(
        exp = |" Print the form zcl_a: an instance, its attributes, one call.\nDATA(lo_form) = NEW zcl_a( ).\n\n| &&
              |" the file, as an xstring - to download, to mail, to store\nDATA(lv_pdf) = zcl_print=>print( lo_form ).\n|
        act = zabapdoc_cl_adoc_pdf_source=>call_example( val        = |CLASS zcl_a DEFINITION.\n  PUBLIC SECTION.\nENDCLASS.|
                                                         form_class = `zcl_print` ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_source=>call_example( val        = `<form></form>`
                                                                                    form_class = `zcl_print` ) ).
  ENDMETHOD.

  METHOD numeric_text_length.
    " TYPE n LENGTH 18 is 18 digits in the preview: an SSCC a scanner reads
    DATA lr_data TYPE REF TO data.
    FIELD-SYMBOLS <data> TYPE data.
    FIELD-SYMBOLS <sscc> TYPE any.
    FIELD-SYMBOLS <plain> TYPE any.
    DATA temp12 TYPE xsdboolean.
    lr_data = zabapdoc_cl_adoc_pdf_source=>sample_data(
        |CLASS zcl_label DEFINITION PUBLIC.\n  PUBLIC SECTION.\n| &&
        |    DATA sscc TYPE n LENGTH 18.\n    DATA plain TYPE n.\nENDCLASS.\n| ).
    cl_abap_unit_assert=>assert_bound( act = lr_data
                                       msg = `no sample data of the label` ).
    ASSIGN lr_data->* TO <data>.
    ASSIGN COMPONENT `SSCC` OF STRUCTURE <data> TO <sscc>.
    cl_abap_unit_assert=>assert_equals( exp = `000000000000000001` act = |{ <sscc> }| ).
    ASSIGN COMPONENT `PLAIN` OF STRUCTURE <data> TO <plain>.
    cl_abap_unit_assert=>assert_equals( exp = 10 act = strlen( |{ <plain> }| ) ).
    " and the call of the class gives it a number
    temp12 = boolc( zabapdoc_cl_adoc_pdf_source=>call_example(
val = |CLASS zcl_label DEFINITION PUBLIC.\n  PUBLIC SECTION.\n    DATA sscc TYPE n LENGTH 18.\nENDCLASS.\n|
form_class = `zcl_form` ) CS |lo_form->sscc = 1.\n| ).
    cl_abap_unit_assert=>assert_true( temp12 ).
  ENDMETHOD.

  METHOD call_for_702.
    " CREATE OBJECT, declarations up front, a work area per table
    DATA lv_call TYPE string.
    DATA temp13 TYPE xsdboolean.
    DATA temp14 TYPE xsdboolean.
    DATA temp15 TYPE xsdboolean.
    DATA temp16 TYPE xsdboolean.
    DATA temp17 TYPE xsdboolean.
    DATA temp18 TYPE xsdboolean.
    DATA temp19 TYPE xsdboolean.
    DATA temp20 TYPE xsdboolean.
    lv_call = zabapdoc_cl_adoc_pdf_source=>call_example( val        = mv_class
                                                               form_class = `zcl_pdf_form`
                                                               classic    = abap_true ).
    temp13 = boolc( lv_call CS |DATA lo_form TYPE REF TO zcl_my_note.\n| ).
    cl_abap_unit_assert=>assert_true( temp13 ).
    temp14 = boolc( lv_call CS |DATA ls_t_items LIKE LINE OF lo_form->t_items.\n| ).
    cl_abap_unit_assert=>assert_true( temp14 ).
    temp15 = boolc( lv_call CS |CREATE OBJECT lo_form.\n| ).
    cl_abap_unit_assert=>assert_true( temp15 ).
    temp16 = boolc( lv_call CS |CLEAR ls_t_items.\nls_t_items-posnr = 1.\nls_t_items-arktx = `...`.\n| ).
    cl_abap_unit_assert=>assert_true( temp16 ).
    temp17 = boolc( lv_call CS |APPEND ls_t_items TO lo_form->t_items.\n| ).
    cl_abap_unit_assert=>assert_true( temp17 ).
    temp18 = boolc( lv_call CS |lv_pdf = zcl_pdf_form=>print( lo_form ).\n| ).
    cl_abap_unit_assert=>assert_true( temp18 ).
    " the declarations come before the first statement
    temp19 = boolc( find( val = lv_call sub = `DATA ls_t_items` )
< find( val = lv_call sub = `CREATE OBJECT` ) ).
    cl_abap_unit_assert=>assert_true( temp19 ).
    temp20 = boolc( lv_call CS `VALUE #` OR lv_call CS `NEW ` OR lv_call CS `DATA(` ).
    cl_abap_unit_assert=>assert_false( temp20 ).
  ENDMETHOD.

  METHOD check_a_good_class.
    " a class with the interface of a form: only what the reader does not
    " know - vbak-vbeln is no type it could look up
    DATA temp22 TYPE zabapdoc_cl_adoc_pdf_source=>ty_t_message.
    DATA ls_message LIKE LINE OF temp22.
    temp22 = zabapdoc_cl_adoc_pdf_source=>check( mv_class ).
    LOOP AT temp22 INTO ls_message.
      cl_abap_unit_assert=>assert_equals( exp = `Information`
                                          act = ls_message-type
                                          msg = ls_message-text ).
    ENDLOOP.
  ENDMETHOD.

  METHOD type_of_the_dictionary.
    FIELD-SYMBOLS <data> TYPE any.
    FIELD-SYMBOLS <id>   TYPE any.

    " a structure of the dictionary - the table of the messages - has its
    " fields there
    DATA lv_class TYPE string.
    DATA lt_field TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_field.
    DATA temp21 TYPE xsdboolean.
    DATA temp3 LIKE sy-subrc.
    DATA temp22 TYPE xsdboolean.
    DATA temp4 LIKE sy-subrc.
    DATA lr_data TYPE REF TO data.
    DATA temp24 TYPE xsdboolean.
    DATA temp23 TYPE zabapdoc_cl_adoc_pdf_source=>ty_t_message.
    DATA ls_message LIKE LINE OF temp23.
    lv_class = |CLASS zcl_x DEFINITION PUBLIC.\n  PUBLIC SECTION.\n| &&
                     |    INTERFACES zif_pdf_data.\n    DATA row TYPE t100.\nENDCLASS.\n|.
    lt_field = zabapdoc_cl_adoc_pdf_source=>fields( lv_class ).
    READ TABLE lt_field WITH KEY path = `ROW-ARBGB` kind = `VALUE` TRANSPORTING NO FIELDS.
    temp3 = sy-subrc.
    temp21 = boolc( temp3 = 0 ).
    cl_abap_unit_assert=>assert_true( temp21 ).
    READ TABLE lt_field WITH KEY path = `ROW` TRANSPORTING NO FIELDS.
    temp4 = sy-subrc.
    temp22 = boolc( temp4 = 0 ).
    cl_abap_unit_assert=>assert_false( temp22 ).

    " the data of the preview has its type
    lr_data = zabapdoc_cl_adoc_pdf_source=>sample_data( lv_class ).
    cl_abap_unit_assert=>assert_bound( lr_data ).
    ASSIGN lr_data->* TO <data>.
    ASSIGN COMPONENT `ROW-ARBGB` OF STRUCTURE <data> TO <id>.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_not_initial( <id> ).

    " a value for every field, and nothing to report
    temp24 = boolc( zabapdoc_cl_adoc_pdf_source=>call_example(
val = lv_class
form_class = `zcl_form` ) CS |lo_form->row-arbgb = `...`.\n| ).
    cl_abap_unit_assert=>assert_true( temp24 ).
    temp23 = zabapdoc_cl_adoc_pdf_source=>check( lv_class ).
    LOOP AT temp23 INTO ls_message.
      cl_abap_unit_assert=>assert_char_np( act = ls_message-text
                                           exp = `*T100*` ).
    ENDLOOP.
  ENDMETHOD.

  METHOD check_finds_problems.
    DATA lt_none TYPE zabapdoc_cl_adoc_pdf_source=>ty_t_message.
    FIELD-SYMBOLS <temp24> LIKE LINE OF lt_none.
    DATA temp25 LIKE sy-tabix.
    DATA lt_message TYPE zabapdoc_cl_adoc_pdf_source=>ty_t_message.
    DATA lv_all TYPE string.
    DATA ls_message LIKE LINE OF lt_message.
    DATA temp26 TYPE xsdboolean.
    DATA temp28 TYPE xsdboolean.
    DATA temp29 TYPE xsdboolean.
    DATA temp30 TYPE xsdboolean.
    FIELD-SYMBOLS <temp26> LIKE LINE OF lt_message.
    DATA temp27 LIKE sy-tabix.
    lt_none = zabapdoc_cl_adoc_pdf_source=>check( `DATA x TYPE i.` ).
    temp25 = sy-tabix.
    READ TABLE lt_none INDEX 1 ASSIGNING <temp24>.
    sy-tabix = temp25.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Error` act = <temp24>-type ).

    lt_message = zabapdoc_cl_adoc_pdf_source=>check(
        |CLASS zcl_x DEFINITION PUBLIC.\n  PUBLIC SECTION.\n| &&
        |    TYPES: BEGIN OF ty_s, a TYPE i.\n| &&
        |    DATA a TYPE ty_s.\n    DATA a TYPE string.\n    DATA b TYPE zno_such_type.\n| ).
    lv_all = ``.
    LOOP AT lt_message INTO ls_message.
      lv_all = |{ lv_all }{ ls_message-type }: { ls_message-text }\n|.
    ENDLOOP.
    temp26 = boolc( lv_all CS `Error: ENDCLASS. is missing` ).
    cl_abap_unit_assert=>assert_true( act = temp26
                                      msg = lv_all ).
    temp28 = boolc( lv_all CS `Warning: The public section names no interface` ).
    cl_abap_unit_assert=>assert_true( act = temp28
                                      msg = lv_all ).
    temp29 = boolc( lv_all CS `Error: A BEGIN OF has no END OF` ).
    cl_abap_unit_assert=>assert_true( act = temp29
                                      msg = lv_all ).
    temp30 = boolc( lv_all CS `Information: ZNO_SUCH_TYPE is no type of the class` ).
    cl_abap_unit_assert=>assert_true( act = temp30
                                      msg = lv_all ).

    " a structure that is closed: what is declared twice is found
    lt_message = zabapdoc_cl_adoc_pdf_source=>check(
        |CLASS zcl_x DEFINITION PUBLIC.\n  PUBLIC SECTION.\n    INTERFACES zif_pdf_data.\n| &&
        |    DATA a TYPE i.\n    DATA a TYPE string.\nENDCLASS.\n| ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_message ) ).
    temp27 = sy-tabix.
    READ TABLE lt_message INDEX 1 ASSIGNING <temp26>.
    sy-tabix = temp27.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `A is declared twice.` act = <temp26>-text ).
  ENDMETHOD.

  METHOD class_of_a_form_with_areas.
    " what stands in the parts of a header or a footer, and what a
    " condition compares: the name in front of the =
    DATA ls_form TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp28 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp29 LIKE LINE OF temp28.
    DATA lv_class TYPE string.
    ls_form = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    ls_form-header_area-left = `{COMPANY}`.
    ls_form-footer_area-center = `{page} {PHONE}`.
    ls_form-header_first-right = `{BUDAT:date}`.
    ls_form-footer_first-left = `{BANK}`.
    CLEAR temp28.
    temp29-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp29-text = `{STATUS:choice:A=Open;B=Closed}`.
    temp29-condition = `! kind = 1`.
    INSERT temp29 INTO TABLE temp28.
    ls_form-t_element = temp28.
    lv_class = zabapdoc_cl_adoc_pdf_source=>class_of_form( name      = `ZCL_MY_FORM`
                                                                 interface = `zif_any`
                                                                 form      = ls_form
                                                                 text      = `<form></form>` ).
    cl_abap_unit_assert=>assert_equals(
        exp = |    DATA company TYPE string.\n| &&
              |    DATA phone TYPE string.\n| &&
              |    DATA budat TYPE d.\n| &&
              |    DATA bank TYPE string.\n| &&
              |    DATA status TYPE string.\n| &&
              |    DATA kind TYPE string.\n\n|
        act = substring_before( val = substring_after( val = lv_class
                                                       sub = |INTERFACES zif_any.\n\n| )
                                sub = `  PROTECTED SECTION.` ) ).
  ENDMETHOD.

  METHOD class_of_a_form_with_deep_rows.
    " a table in a structure: named by its path, for a table element and
    " for a block - whose name is written in any case
    DATA ls_form TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp30 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp31 LIKE LINE OF temp30.
    DATA temp7 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp8 LIKE LINE OF temp7.
    DATA lv_class TYPE string.
    DATA lt_field TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_field.
    DATA temp32 TYPE xsdboolean.
    DATA temp5 LIKE sy-subrc.
    ls_form = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp30.
    CLEAR temp31.
    temp31-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp31-source = `HEAD-T_TAX`.
    CLEAR temp7.
    temp8-name = `RATE`.
    INSERT temp8 INTO TABLE temp7.
    temp31-t_column = temp7.
    INSERT temp31 INTO TABLE temp30.
    CLEAR temp31.
    temp31-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp31-name = `Item`.
    temp31-source = `head-t_items`.
    INSERT temp31 INTO TABLE temp30.
    CLEAR temp31.
    temp31-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp31-block = `ITEM`.
    temp31-text = `{POSNR} {HEAD-NAME}`.
    INSERT temp31 INTO TABLE temp30.
    ls_form-t_element = temp30.
    lv_class = zabapdoc_cl_adoc_pdf_source=>class_of_form( name      = `ZCL_MY_FORM`
                                                                 interface = `zif_any`
                                                                 form      = ls_form
                                                                 text      = `<form></form>` ).
    cl_abap_unit_assert=>assert_equals(
        exp = |    TYPES:\n      BEGIN OF ty_s_head_t_tax,\n        rate TYPE string,\n      END OF ty_s_head_t_tax.\n| &&
              |    TYPES ty_t_head_t_tax TYPE STANDARD TABLE OF ty_s_head_t_tax WITH DEFAULT KEY.\n| &&
              |    TYPES:\n      BEGIN OF ty_s_head_t_items,\n        posnr TYPE string,\n      END OF ty_s_head_t_items.\n| &&
              |    TYPES ty_t_head_t_items TYPE STANDARD TABLE OF ty_s_head_t_items WITH DEFAULT KEY.\n| &&
              |    TYPES:\n      BEGIN OF ty_s_head,\n        name TYPE string,\n        t_tax TYPE ty_t_head_t_tax,\n| &&
              |        t_items TYPE ty_t_head_t_items,\n      END OF ty_s_head.\n\n| &&
              |    DATA head TYPE ty_s_head.\n\n|
        act = substring_before( val = substring_after( val = lv_class
                                                       sub = |INTERFACES zif_any.\n\n| )
                                sub = `  PROTECTED SECTION.` ) ).
    " what the class declares is what the form names
    lt_field = zabapdoc_cl_adoc_pdf_source=>fields( lv_class ).
    READ TABLE lt_field WITH KEY path = `POSNR` parent = `HEAD-T_ITEMS` TRANSPORTING NO FIELDS.
    temp5 = sy-subrc.
    temp32 = boolc( temp5 = 0 ).
    cl_abap_unit_assert=>assert_true( temp32 ).
  ENDMETHOD.

ENDCLASS.
