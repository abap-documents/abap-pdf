"! An object as the data of a form: what is public is printed, the rest is not
CLASS lcl_data DEFINITION FINAL.

  PUBLIC SECTION.

    TYPES:
      BEGIN OF ty_s_head,
        city TYPE string,
      END OF ty_s_head.

    CONSTANTS c_fixed TYPE string VALUE `constant`.
    CLASS-DATA gv_static TYPE string.
    DATA shown  TYPE string.
    DATA head   TYPE ty_s_head.
    DATA t_rows TYPE string_table.
    DATA other  TYPE REF TO lcl_data.

    METHODS constructor.

  PRIVATE SECTION.

    DATA hidden TYPE string.

ENDCLASS.

CLASS lcl_data IMPLEMENTATION.

  METHOD constructor.
    shown = `visible`.
    hidden = `secret`.
    head-city = `Bonn`.
    gv_static = `static`.
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_form DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_item,
        pos  TYPE i,
        text TYPE string,
      END OF ty_s_item.
    TYPES:
      BEGIN OF ty_s_head,
        city TYPE string,
      END OF ty_s_head.
    TYPES:
      BEGIN OF ty_s_data,
        name    TYPE string,
        number  TYPE i,
        head    TYPE ty_s_head,
        t_items TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY,
        logo    TYPE xstring,
      END OF ty_s_data.

    DATA ms_form TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA ms_data TYPE ty_s_data.

    METHODS setup.

    METHODS new_form_defaults       FOR TESTING.
    METHODS resolve_components      FOR TESTING.
    METHODS resolve_unknown_stays   FOR TESTING.
    METHODS resolve_without_data    FOR TESTING.
    METHODS resolve_formats         FOR TESTING.
    METHODS resolve_format_unknown  FOR TESTING.
    METHODS check_consistent_form   FOR TESTING.
    METHODS check_reports_unknown   FOR TESTING.
    METHODS empty_form_one_page     FOR TESTING.
    METHODS page_format             FOR TESTING.
    METHODS flow_text               FOR TESTING.
    METHODS flow_text_placeholders  FOR TESTING.
    METHODS flow_space_and_break    FOR TESTING.
    METHODS flow_rule               FOR TESTING.
    METHODS flow_table_rows         FOR TESTING.
    METHODS flow_table_sample_rows  FOR TESTING.
    METHODS flow_table_no_columns   FOR TESTING.
    METHODS fixed_text_position     FOR TESTING.
    METHODS fixed_text_wraps        FOR TESTING.
    METHODS fixed_first_or_every    FOR TESTING.
    METHODS fixed_line_and_rect     FOR TESTING.
    METHODS image_of_the_form       FOR TESTING.
    METHODS image_from_data         FOR TESTING.
    METHODS image_as_svg            FOR TESTING.
    METHODS header_and_footer       FOR TESTING.
    METHODS title_of_the_document   FOR TESTING.
    METHODS render_file             FOR TESTING.
    METHODS unknown_type_is_skipped FOR TESTING.
    METHODS object_public_attributes FOR TESTING.
    METHODS object_through_reference FOR TESTING.
    METHODS object_table_rows       FOR TESTING.
    METHODS fields_of_a_structure   FOR TESTING.
    METHODS fields_of_an_object     FOR TESTING.
    METHODS fields_stop_at_a_cycle  FOR TESTING.
    METHODS data_sample_of_a_class  FOR TESTING.
    METHODS data_sample_refused     FOR TESTING.
    METHODS form_with_its_data_class FOR TESTING.
    METHODS sample_by_type          FOR TESTING.
    METHODS sample_keeps_what_is_set FOR TESTING.
    METHODS text_of_a_form          FOR TESTING.
    METHODS text_without_initial    FOR TESTING.
    METHODS text_read_tolerantly    FOR TESTING.
    METHODS text_that_is_none       FOR TESTING.
    METHODS form_of_a_data_class    FOR TESTING.
    METHODS print_a_data_class      FOR TESTING.
    METHODS absolute_text_position  FOR TESTING.
    METHODS absolute_has_no_flow    FOR TESTING.
    METHODS absolute_table_position FOR TESTING.
    METHODS absolute_below_a_table  FOR TESTING.
    METHODS absolute_table_pages    FOR TESTING.
    METHODS absolute_pushed_over    FOR TESTING.
    METHODS absolute_every_page     FOR TESTING.
    METHODS absolute_text_grows     FOR TESTING.
    METHODS absolute_text_next_page FOR TESTING.
    METHODS absolute_page_break     FOR TESTING.
    METHODS every_page_numbers      FOR TESTING.
    METHODS every_page_some_pages   FOR TESTING.
    METHODS dashed_line             FOR TESTING.
    METHODS leading_of_a_text       FOR TESTING.
    METHODS condition_flow          FOR TESTING.
    METHODS condition_absolute      FOR TESTING.
    METHODS hidden_is_not_printed   FOR TESTING.
    METHODS repeat_flow             FOR TESTING.
    METHODS repeat_flow_without_data FOR TESTING.
    METHODS repeat_absolute         FOR TESTING.
    METHODS repeat_absolute_pages   FOR TESTING.
    METHODS check_block_and_condition FOR TESTING.
    METHODS table_options           FOR TESTING.
    METHODS header_footer_areas     FOR TESTING.
    METHODS markup_text             FOR TESTING.
    METHODS justified_fixed_text    FOR TESTING.
    METHODS paragraph_options       FOR TESTING.
    METHODS watermark_and_corners   FOR TESTING.
    METHODS barcode_elements        FOR TESTING.
    METHODS bookmark_headings       FOR TESTING.
    METHODS text_of_new_fields      FOR TESTING.
    METHODS text_keeps_blanks       FOR TESTING.
    METHODS to_absolute_places      FOR TESTING.
    METHODS to_absolute_with_data   FOR TESTING.
    METHODS to_absolute_unchanged   FOR TESTING.
    METHODS barcode_fixed           FOR TESTING.
    METHODS barcode_in_the_flow     FOR TESTING.
    METHODS barcode_absolute        FOR TESTING.
    METHODS barcode_column          FOR TESTING.
    METHODS barcode_readable_gs1    FOR TESTING.
    METHODS barcode_ean13_readable  FOR TESTING.
    METHODS placeholders_of_a_text  FOR TESTING.
    METHODS translate_texts         FOR TESTING.
    METHODS translate_language      FOR TESTING.
    METHODS translate_sums          FOR TESTING.
    METHODS translate_lists_texts   FOR TESTING.
    METHODS translate_printed       FOR TESTING.
    METHODS translate_as_text       FOR TESTING.
    METHODS html_element            FOR TESTING.
    METHODS html_values_are_text    FOR TESTING.
    METHODS html_in_an_absolute_form FOR TESTING.
    METHODS right_to_left_form      FOR TESTING.
    METHODS pdfua_needs             FOR TESTING.
    METHODS pdfua_structure         FOR TESTING.
    METHODS pdfua_absolute          FOR TESTING.
    METHODS pdfua_figures           FOR TESTING.
    METHODS pdfua_as_text           FOR TESTING.

    "! A font with the glyphs of A and B, made for the tests of its class
    METHODS font_format_4
      RETURNING
        VALUE(result) TYPE xstring.

    "! the table of the test data with as many rows as asked for
    METHODS items
      IMPORTING
        val TYPE i.

    " a PNG file of 2 x 2 pixels
    METHODS image_rgb
      RETURNING
        VALUE(result) TYPE xstring.

    "! How often a text is shown on a page, in Helvetica
    METHODS shown
      IMPORTING
        pdf           TYPE REF TO zabapdoc_cl_adoc_pdf
        page          TYPE i
        text          TYPE string
      RETURNING
        VALUE(result) TYPE i.

ENDCLASS.

CLASS ltcl_form IMPLEMENTATION.

  METHOD image_rgb.

    DATA lv_hex TYPE string.

    lv_hex = `89504E470D0A1A0A0000000D4948445200000002000000020802000000FDD49A73000000054944415478DA63F8CF51E86AD7` &&
             `0000000D49444154C0C000C20CFF8100001FEE05FB61FE8DCC0000000049454E44AE426082`.
    result = lv_hex.

  ENDMETHOD.

  METHOD setup.
    DATA temp1 TYPE ltcl_form=>ty_s_data-t_items.
    DATA temp2 LIKE LINE OF temp1.
    " A4 with 20 mm margins: the flow starts 20 mm from the top and from
    " the left, in Helvetica at 10 points
    ms_form = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    ms_data-name = `Ada`.
    ms_data-number = 4711.
    ms_data-head-city = `Bonn`.
    CLEAR temp1.
    temp2-pos = 10.
    temp2-text = `Nut`.
    INSERT temp2 INTO TABLE temp1.
    temp2-pos = 20.
    temp2-text = `Bolt`.
    INSERT temp2 INTO TABLE temp1.
    ms_data-t_items = temp1.
  ENDMETHOD.

  METHOD shown.
    result = count( val = pdf->page( page )->content( )
                    sub = |{ pdf->font( `Helvetica` )->encode( text ) } Tj| ).
  ENDMETHOD.

  METHOD new_form_defaults.
    cl_abap_unit_assert=>assert_equals( exp = `A4` act = ms_form-format ).
    cl_abap_unit_assert=>assert_equals( exp = `P` act = ms_form-orientation ).
    cl_abap_unit_assert=>assert_equals( exp = 20 act = ms_form-margin_left ).
    cl_abap_unit_assert=>assert_equals( exp = 20 act = ms_form-margin_bottom ).
    cl_abap_unit_assert=>assert_initial( ms_form-t_element ).
  ENDMETHOD.

  METHOD resolve_components.
    cl_abap_unit_assert=>assert_equals(
        exp = `Dear Ada, order 4711 to Bonn.`
        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `Dear {NAME}, order {number} to {HEAD-CITY}.`
                                              data = ms_data ) ).
    " a dot separates like a hyphen, blanks around the name do not count
    cl_abap_unit_assert=>assert_equals(
        exp = `Bonn/Ada`
        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{head.city}/{ name }`
                                              data = ms_data ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `no placeholder`
        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `no placeholder`
                                              data = ms_data ) ).
  ENDMETHOD.

  METHOD resolve_unknown_stays.
    " a name the data does not have, a table, a structure, a path through
    " a value, an open brace: all stay as they are written
    cl_abap_unit_assert=>assert_equals(
        exp = `{NONE} {T_ITEMS} {HEAD} {NAME-X} {} {NAME`
        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{NONE} {T_ITEMS} {HEAD} {NAME-X} {} {NAME`
                                              data = ms_data ) ).
    " the data is no structure at all
    cl_abap_unit_assert=>assert_equals(
        exp = `{NAME}`
        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{NAME}`
                                              data = `text` ) ).
  ENDMETHOD.

  METHOD resolve_formats.

    TYPES ty_p1 TYPE p LENGTH 16 DECIMALS 1.
    TYPES ty_p2 TYPE p LENGTH 16 DECIMALS 2.
    TYPES:
      BEGIN OF ty_s_order,
        bstdk TYPE d,
        uzeit TYPE t,
        netwr TYPE p LENGTH 8 DECIMALS 2,
        waers TYPE c LENGTH 5,
        menge TYPE p LENGTH 8 DECIMALS 3,
        meins TYPE c LENGTH 3,
        rate  TYPE p LENGTH 8 DECIMALS 3,
        datum TYPE string,
      END OF ty_s_order.
    DATA ls_order TYPE ty_s_order.
    DATA temp3 TYPE d.
    DATA temp4 TYPE ty_p2.
    DATA temp5 TYPE ty_p2.
    DATA temp6 TYPE ty_p1.
    DATA temp7 TYPE ty_p1.

    ls_order-bstdk = '20261128'.
    ls_order-uzeit = '134501'.
    ls_order-netwr = '1234.50'.
    ls_order-waers = `EUR`.
    ls_order-menge = '12.500'.
    ls_order-meins = `Q#9`.
    ls_order-rate = '0.125'.
    ls_order-datum = `20261231`.

    cl_abap_unit_assert=>assert_equals(
        exp = |{ ls_order-bstdk DATE = USER } { ls_order-uzeit TIME = USER }|
        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{BSTDK:date} {uzeit:TIME}`
                                              data = ls_order ) ).
    " a date in a text field is a date all the same
    temp3 = '20261231'.
    cl_abap_unit_assert=>assert_equals(
        exp = |{ temp3 DATE = USER }|
        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{DATUM:date}`
                                              data = ls_order ) ).
    " the currency from a component or as it is written
    temp4 = '1234.50'.
    cl_abap_unit_assert=>assert_equals(
        exp = |{ temp4 NUMBER = USER } EUR|
        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{NETWR:amount:WAERS}`
                                              data = ls_order ) ).
    temp5 = '1234.50'.
    cl_abap_unit_assert=>assert_equals(
        exp = |{ temp5 NUMBER = USER } EUR|
        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{NETWR:amount:EUR}`
                                              data = ls_order ) ).
    temp6 = '12.5'.
    cl_abap_unit_assert=>assert_equals(
        exp = |{ temp6 NUMBER = USER } Q#9|
        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{MENGE:quantity:MEINS}`
                                              data = ls_order ) ).
    temp7 = '0.1'.
    cl_abap_unit_assert=>assert_equals(
        exp = |{ temp7 NUMBER = USER }|
        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{RATE:number:1}`
                                              data = ls_order ) ).

  ENDMETHOD.

  METHOD resolve_format_unknown.
    " a format this class does not know, decimals that are no number, a
    " date that is none: the placeholder stays as it is written
    cl_abap_unit_assert=>assert_equals(
        exp = `{NAME:upper} {NUMBER:number:x} {NAME:date} {NONE:date}`
        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{NAME:upper} {NUMBER:number:x} {NAME:date} {NONE:date}`
                                              data = ms_data ) ).
  ENDMETHOD.

  METHOD check_consistent_form.
    DATA temp8 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp9 LIKE LINE OF temp8.
    DATA temp1 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp2 LIKE LINE OF temp1.
    ms_form-header = `{NAME} {page} of {PAGES}`.
    ms_form-footer = `{HEAD-CITY}`.
    CLEAR temp8.
    CLEAR temp9.
    temp9-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp9-text = `{NAME} {number:number:0} {HEAD.CITY}`.
    INSERT temp9 INTO TABLE temp8.
    CLEAR temp9.
    temp9-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp9-source = `t_items`.
    CLEAR temp1.
    temp2-name = `POS`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `text`.
    INSERT temp2 INTO TABLE temp1.
    temp9-t_column = temp1.
    INSERT temp9 INTO TABLE temp8.
    CLEAR temp9.
    temp9-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp9-source = `LOGO`.
    INSERT temp9 INTO TABLE temp8.
    CLEAR temp9.
    temp9-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp9-image = image_rgb( ).
    INSERT temp9 INTO TABLE temp8.
    ms_form-t_element = temp8.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                                       data = ms_data ) ).
    " a table without rows has its columns all the same
    CLEAR ms_data-t_items.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                                       data = ms_data ) ).
  ENDMETHOD.

  METHOD check_reports_unknown.

    DATA lt_exp TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    DATA temp10 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp11 LIKE LINE OF temp10.
    DATA temp3 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp12 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    DATA temp13 LIKE LINE OF temp12.
    DATA temp14 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp15 LIKE LINE OF temp14.
    DATA temp16 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    DATA temp17 LIKE LINE OF temp16.
    DATA temp18 TYPE REF TO lcl_data.

    ms_form-header = `{NONE} {page}`.
    ms_form-footer = `{page}`.
    CLEAR temp10.
    CLEAR temp11.
    temp11-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp11-name = `greeting`.
    temp11-text = `{NAME} {NAMEX} {NAME:upper}`.
    INSERT temp11 INTO TABLE temp10.
    CLEAR temp11.
    temp11-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp11-name = `items`.
    temp11-source = `T_ITEMS`.
    CLEAR temp3.
    temp4-name = `POS`.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `PRICE`.
    INSERT temp4 INTO TABLE temp3.
    temp11-t_column = temp3.
    INSERT temp11 INTO TABLE temp10.
    CLEAR temp11.
    temp11-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp11-name = `no rows`.
    temp11-source = `NAME`.
    INSERT temp11 INTO TABLE temp10.
    CLEAR temp11.
    temp11-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp11-name = `logo`.
    temp11-source = `PICTURE`.
    INSERT temp11 INTO TABLE temp10.
    CLEAR temp11.
    temp11-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp11-text = `{page}`.
    INSERT temp11 INTO TABLE temp10.
    ms_form-t_element = temp10.

    CLEAR temp12.
    CLEAR temp13.
    temp13-name = `NONE`.
    temp13-part = zabapdoc_cl_adoc_pdf_form=>cs_part-header.
    temp13-element = 0.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-name = `NAMEX`.
    temp13-part = zabapdoc_cl_adoc_pdf_form=>cs_part-text.
    temp13-element = 1.
    temp13-label = `greeting`.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-name = `NAME:upper`.
    temp13-part = zabapdoc_cl_adoc_pdf_form=>cs_part-text.
    temp13-element = 1.
    temp13-label = `greeting`.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-name = `PRICE`.
    temp13-part = zabapdoc_cl_adoc_pdf_form=>cs_part-column.
    temp13-element = 2.
    temp13-label = `items`.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-name = `NAME`.
    temp13-part = zabapdoc_cl_adoc_pdf_form=>cs_part-source.
    temp13-element = 3.
    temp13-label = `no rows`.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-name = `PICTURE`.
    temp13-part = zabapdoc_cl_adoc_pdf_form=>cs_part-source.
    temp13-element = 4.
    temp13-label = `logo`.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-name = `page`.
    temp13-part = zabapdoc_cl_adoc_pdf_form=>cs_part-text.
    temp13-element = 5.
    INSERT temp13 INTO TABLE temp12.
    lt_exp = temp12.
    cl_abap_unit_assert=>assert_equals( exp = lt_exp
                                        act = zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                                            data = ms_data ) ).

    " an object as the data: what it keeps to itself is unknown to a form
    ms_form-header = ``.
    ms_form-footer = ``.
    CLEAR temp14.
    temp15-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp15-text = `{SHOWN} {HIDDEN}`.
    INSERT temp15 INTO TABLE temp14.
    ms_form-t_element = temp14.
    CLEAR temp16.
    temp17-name = `HIDDEN`.
    temp17-part = zabapdoc_cl_adoc_pdf_form=>cs_part-text.
    temp17-element = 1.
    INSERT temp17 INTO TABLE temp16.
    lt_exp = temp16.
    CREATE OBJECT temp18 TYPE lcl_data.
    cl_abap_unit_assert=>assert_equals( exp = lt_exp
                                        act = zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                                            data = temp18 ) ).

  ENDMETHOD.

  METHOD resolve_without_data.
    cl_abap_unit_assert=>assert_equals( exp = `Dear {NAME}`
                                        act = zabapdoc_cl_adoc_pdf_form=>resolve( `Dear {NAME}` ) ).
  ENDMETHOD.

  METHOD empty_form_one_page.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_initial( lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD page_format.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    ms_form-format = `A5`.
    ms_form-orientation = `L`.
    lo_page = zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 ).
    cl_abap_unit_assert=>assert_equals( exp = `595.28` act = zabapdoc_cl_adoc_pdf_writer=>num( lo_page->width_pt( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `419.53` act = zabapdoc_cl_adoc_pdf_writer=>num( lo_page->height_pt( ) ) ).

    " a form that names no format is A4 portrait
    CLEAR ms_form-format.
    CLEAR ms_form-orientation.
    lo_page = zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 ).
    cl_abap_unit_assert=>assert_equals( exp = `595.28` act = zabapdoc_cl_adoc_pdf_writer=>num( lo_page->width_pt( ) ) ).
  ENDMETHOD.

  METHOD flow_text.
    DATA temp19 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp20 LIKE LINE OF temp19.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    CLEAR temp19.
    temp20-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp20-text = `Hi`.
    temp20-font = `Courier`.
    temp20-size = 12.
    temp20-color = `FF0000`.
    INSERT temp20 INTO TABLE temp19.
    ms_form-t_element = temp19.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    " 20 mm are 56.693 points; the line is 15 high, the baseline of
    " Courier at 12 points 10.332 below its top
    cl_abap_unit_assert=>assert_equals( exp = `q 1 0 0 rg BT /F2 12 Tf 56.693 774.865 Td <4869> Tj ET Q`
                                        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD flow_text_placeholders.
    DATA temp21 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp22 LIKE LINE OF temp21.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    CLEAR temp21.
    temp22-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp22-text = `Dear {NAME}`.
    INSERT temp22 INTO TABLE temp21.
    ms_form-t_element = temp21.
    " with data the component is printed, without it the placeholder
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `Dear Ada` ) ).
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `Dear {NAME}` ) ).
  ENDMETHOD.

  METHOD flow_space_and_break.
    DATA temp23 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp24 LIKE LINE OF temp23.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA temp1 TYPE xsdboolean.
    DATA temp2 TYPE xsdboolean.
    CLEAR temp23.
    temp24-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp24-text = `a`.
    temp24-h = 0.
    INSERT temp24 INTO TABLE temp23.
    temp24-type = zabapdoc_cl_adoc_pdf_form=>cs_type-spacer.
    temp24-text = ``.
    temp24-h = 30.
    INSERT temp24 INTO TABLE temp23.
    temp24-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp24-text = `b`.
    temp24-h = 0.
    INSERT temp24 INTO TABLE temp23.
    temp24-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    temp24-text = ``.
    temp24-h = 0.
    INSERT temp24 INTO TABLE temp23.
    temp24-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp24-text = `c`.
    temp24-h = 0.
    INSERT temp24 INTO TABLE temp23.
    ms_form-t_element = temp23.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_pdf->page_count( ) ).
    " a starts at 20 mm, its baseline 8.805 points below the top of its
    " line; b one line (12.5 points) and 30 mm (85.039) further down
    lv_content = lo_pdf->page( 1 )->content( ).
    temp1 = boolc( lv_content CS `BT /F1 10 Tf 56.693 776.392 Td <61> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp1 ).
    temp2 = boolc( lv_content CS `BT /F1 10 Tf 56.693 678.853 Td <62> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp2 ).
    cl_abap_unit_assert=>assert_equals( exp = `BT /F1 10 Tf 56.693 776.392 Td <63> Tj ET`
                                        act = lo_pdf->page( 2 )->content( ) ).
  ENDMETHOD.

  METHOD flow_rule.
    DATA temp25 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp26 LIKE LINE OF temp25.
    DATA lv_content TYPE string.
    DATA temp3 TYPE xsdboolean.
    CLEAR temp25.
    temp26-type = zabapdoc_cl_adoc_pdf_form=>cs_type-line.
    INSERT temp26 INTO TABLE temp25.
    ms_form-t_element = temp25.
    lv_content = zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 )->content( ).
    " from margin to margin
    temp3 = boolc( lv_content CS `56.693 778.947 m 538.587 778.947 l S` ).
    cl_abap_unit_assert=>assert_true( temp3 ).
  ENDMETHOD.

  METHOD flow_table_rows.
    DATA temp27 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp28 LIKE LINE OF temp27.
    DATA temp5 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp6 LIKE LINE OF temp5.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA temp4 TYPE xsdboolean.
    CLEAR temp27.
    temp28-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp28-source = `t_items`.
    CLEAR temp5.
    temp6-name = `pos`.
    temp6-title = `Pos`.
    temp6-width = 20.
    temp6-align = `R`.
    INSERT temp6 INTO TABLE temp5.
    temp6-name = `text`.
    temp6-title = `Item`.
    temp6-width = 0.
    temp6-align = `L`.
    INSERT temp6 INTO TABLE temp5.
    temp28-t_column = temp5.
    INSERT temp28 INTO TABLE temp27.
    ms_form-t_element = temp27.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `Nut` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `20` ) ).
    " the header row is in the bold cut of the font
    lv_content = lo_pdf->page( 1 )->content( ).
    temp4 = boolc( lv_content CS |{ lo_pdf->font( `Helvetica-Bold` )->encode( `Item` ) } Tj| ).
    cl_abap_unit_assert=>assert_true(
        temp4 ).
    " header, two rows, two columns
    cl_abap_unit_assert=>assert_equals( exp = 6
                                        act = count( val = lv_content
                                                     sub = ` Tj` ) ).
  ENDMETHOD.

  METHOD flow_table_sample_rows.
    DATA temp29 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp30 LIKE LINE OF temp29.
    DATA temp7 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp8 LIKE LINE OF temp7.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    FIELD-SYMBOLS <temp31> LIKE LINE OF ms_form-t_element.
    DATA temp32 LIKE sy-tabix.
    FIELD-SYMBOLS <temp33> LIKE LINE OF ms_form-t_element.
    DATA temp34 LIKE sy-tabix.
    CLEAR temp29.
    temp30-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp30-source = `t_items`.
    CLEAR temp7.
    temp8-name = `pos`.
    temp8-title = `Pos`.
    temp8-width = 20.
    temp8-align = `R`.
    INSERT temp8 INTO TABLE temp7.
    temp8-name = `text`.
    temp8-title = `Item`.
    temp8-width = 0.
    temp8-align = `L`.
    INSERT temp8 INTO TABLE temp7.
    temp30-t_column = temp7.
    INSERT temp30 INTO TABLE temp29.
    ms_form-t_element = temp29.
    " printed without data: three rows that name the components
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `{TEXT}` ) ).
    " and with data that has no such table
    temp32 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp31>.
    sy-tabix = temp32.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp31>-source = `none`.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                           data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `{POS}` ) ).
    " a component that is no table
    temp34 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp33>.
    sy-tabix = temp34.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp33>-source = `name`.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                           data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `{POS}` ) ).
  ENDMETHOD.

  METHOD flow_table_no_columns.
    DATA temp35 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp36 LIKE LINE OF temp35.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    CLEAR temp35.
    temp36-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp36-source = `t_items`.
    INSERT temp36 INTO TABLE temp35.
    ms_form-t_element = temp35.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_initial( lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD fixed_text_position.
    " y is the top of the line: the baseline of Helvetica at 10 points is
    " 7.18 points below it. 10 mm from the left, 30 mm from the top
    DATA temp37 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp38 LIKE LINE OF temp37.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    CLEAR temp37.
    temp38-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp38-fixed = abap_true.
    temp38-x = 10.
    temp38-y = 30.
    temp38-text = `No. {NUMBER}`.
    INSERT temp38 INTO TABLE temp37.
    ms_form-t_element = temp37.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals(
        exp = |BT /F1 10 Tf 28.346 749.671 Td { lo_pdf->font( `Helvetica` )->encode( `No. 4711` ) } Tj ET|
        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD fixed_text_wraps.
    " 20 mm are 56.693 points: `aaaa bbbb` in Courier at 10 points is 54
    " wide and fits, the third word does not. Right aligned in the box
    DATA temp39 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp40 LIKE LINE OF temp39.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA temp5 TYPE xsdboolean.
    DATA temp6 TYPE xsdboolean.
    DATA temp7 TYPE xsdboolean.
    CLEAR temp39.
    temp40-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp40-fixed = abap_true.
    temp40-x = 10.
    temp40-y = 30.
    temp40-w = 20.
    temp40-font = `Courier`.
    temp40-align = `R`.
    temp40-text = |aaaa bbbb cccc\nd|.
    INSERT temp40 INTO TABLE temp39.
    ms_form-t_element = temp39.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    lv_content = lo_pdf->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = count( val = lv_content
                                                     sub = ` Tj` ) ).
    " the box ends at 30 mm = 85.039 points; the lines are 12.5 points apart
    temp5 = boolc( lv_content CS `BT /F2 10 Tf 31.039 750.561 Td <616161612062626262> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp5 ).
    temp6 = boolc( lv_content CS `BT /F2 10 Tf 61.039 738.061 Td <63636363> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp6 ).
    temp7 = boolc( lv_content CS `BT /F2 10 Tf 79.039 725.561 Td <64> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp7 ).
  ENDMETHOD.

  METHOD fixed_first_or_every.
    DATA temp41 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp42 LIKE LINE OF temp41.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    CLEAR temp41.
    temp42-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    temp42-fixed = abap_false.
    temp42-every_page = abap_false.
    temp42-text = ``.
    INSERT temp42 INTO TABLE temp41.
    temp42-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp42-fixed = abap_true.
    temp42-every_page = abap_false.
    temp42-text = `first`.
    INSERT temp42 INTO TABLE temp41.
    temp42-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp42-fixed = abap_true.
    temp42-every_page = abap_true.
    temp42-text = `every`.
    INSERT temp42 INTO TABLE temp41.
    ms_form-t_element = temp41.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `first` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = shown( pdf  = lo_pdf
                                                     page = 2
                                                     text = `first` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `every` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 2
                                                     text = `every` ) ).
  ENDMETHOD.

  METHOD fixed_line_and_rect.
    " in points: 10 mm = 28.346, 20 mm = 56.693, 100 mm = 283.465
    DATA temp43 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp44 LIKE LINE OF temp43.
    DATA lv_content TYPE string.
    CLEAR temp43.
    temp44-type = zabapdoc_cl_adoc_pdf_form=>cs_type-line.
    temp44-fixed = abap_true.
    temp44-x = 10.
    temp44-y = 10.
    temp44-w = 100.
    temp44-h = 0.
    temp44-size = 2.
    temp44-color = `FF0000`.
    temp44-fill = ``.
    INSERT temp44 INTO TABLE temp43.
    temp44-type = zabapdoc_cl_adoc_pdf_form=>cs_type-rect.
    temp44-fixed = abap_false.
    temp44-x = 10.
    temp44-y = 10.
    temp44-w = 100.
    temp44-h = 20.
    temp44-size = 0.
    temp44-color = ``.
    temp44-fill = ``.
    INSERT temp44 INTO TABLE temp43.
    temp44-type = zabapdoc_cl_adoc_pdf_form=>cs_type-rect.
    temp44-fixed = abap_true.
    temp44-x = 10.
    temp44-y = 10.
    temp44-w = 100.
    temp44-h = 20.
    temp44-size = 0.
    temp44-color = ``.
    temp44-fill = `0000FF`.
    INSERT temp44 INTO TABLE temp43.
    ms_form-t_element = temp43.
    lv_content = zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals(
        exp = |1 0 0 RG\n2 w\n28.346 813.544 m 311.811 813.544 l S\n| &&
              |0 0 0 RG\n0.5 w\n28.346 756.851 283.465 56.693 re S\n| &&
              |0 0 0 RG\n0.5 w\n0 0 1 rg\n28.346 756.851 283.465 56.693 re B|
        act = lv_content ).
  ENDMETHOD.

  METHOD image_of_the_form.
    " fixed: 40 mm wide, the height follows from 2 x 2 pixels. In the
    " flow: at the left margin, and the text after it starts below it
    DATA temp45 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp46 LIKE LINE OF temp45.
    DATA lv_content TYPE string.
    DATA temp8 TYPE xsdboolean.
    DATA temp9 TYPE xsdboolean.
    DATA temp10 TYPE xsdboolean.
    DATA temp47 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp48 LIKE LINE OF temp47.
    CLEAR temp45.
    temp46-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp46-fixed = abap_true.
    temp46-x = 10.
    temp46-y = 10.
    temp46-w = 40.
    temp46-text = ``.
    temp46-image = image_rgb( ).
    INSERT temp46 INTO TABLE temp45.
    temp46-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp46-fixed = abap_false.
    temp46-x = 0.
    temp46-y = 0.
    temp46-w = 10.
    temp46-text = ``.
    temp46-image = image_rgb( ).
    INSERT temp46 INTO TABLE temp45.
    temp46-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp46-fixed = abap_false.
    temp46-x = 0.
    temp46-y = 0.
    temp46-w = 0.
    temp46-text = `a`.
    temp46-image = ``.
    INSERT temp46 INTO TABLE temp45.
    ms_form-t_element = temp45.
    lv_content = zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 )->content( ).
    " the flow is written first, so its image is the first one of the file;
    " 10 mm of image move the text below it down by 28.346 points
    temp8 = boolc( lv_content CS `q 28.346 0 0 28.346 56.693 756.851 cm /I1 Do Q` ).
    cl_abap_unit_assert=>assert_true( temp8 ).
    temp9 = boolc( lv_content CS `BT /F1 10 Tf 56.693 748.046 Td <61> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp9 ).
    temp10 = boolc( lv_content CS `q 113.386 0 0 113.386 28.346 700.158 cm /I2 Do Q` ).
    cl_abap_unit_assert=>assert_true( temp10 ).

    " an element without an image prints nothing
    CLEAR temp47.
    temp48-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp48-fixed = abap_true.
    INSERT temp48 INTO TABLE temp47.
    ms_form-t_element = temp47.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD image_as_svg.
    " an SVG picture is drawn as what it is, and no image of the file.
    " Fixed: 40 mm wide, 20 mm high as the picture is 2 by 1. In the
    " flow: 10 mm wide at the left margin, and the text starts below it
    DATA lv_svg TYPE xstring.
    DATA temp49 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp50 LIKE LINE OF temp49.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA temp11 TYPE xsdboolean.
    DATA temp12 TYPE xsdboolean.
    DATA temp13 TYPE xsdboolean.
    DATA temp14 TYPE xsdboolean.
    DATA temp51 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp52 LIKE LINE OF temp51.
    DATA temp15 TYPE xsdboolean.
    lv_svg = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string(
                       `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 2 1"><rect width="2" height="1" fill="#f00"/></svg>` ).
    CLEAR temp49.
    temp50-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp50-fixed = abap_true.
    temp50-x = 10.
    temp50-y = 10.
    temp50-w = 40.
    temp50-text = ``.
    temp50-image = lv_svg.
    INSERT temp50 INTO TABLE temp49.
    temp50-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp50-fixed = abap_false.
    temp50-x = 0.
    temp50-y = 0.
    temp50-w = 10.
    temp50-text = ``.
    temp50-image = lv_svg.
    INSERT temp50 INTO TABLE temp49.
    temp50-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp50-fixed = abap_false.
    temp50-x = 0.
    temp50-y = 0.
    temp50-w = 0.
    temp50-text = `a`.
    temp50-image = ``.
    INSERT temp50 INTO TABLE temp49.
    ms_form-t_element = temp49.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    lv_content = lo_pdf->page( 1 )->content( ).
    temp11 = boolc( lv_content CS ` Do` ).
    cl_abap_unit_assert=>assert_false( temp11 ).
    temp12 = boolc( lv_content CS |1 0 0 rg\n56.693 785.197 m\n85.039 785.197 l\n85.039 771.024 l\n56.693 771.024 l\nh\nf| ).
    cl_abap_unit_assert=>assert_true( temp12 ).
    temp13 = boolc( lv_content CS `BT /F1 10 Tf 56.693 762.219 Td <61> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp13 ).
    temp14 = boolc( lv_content CS |141.732 756.851 l\n28.346 756.851 l\nh\nf| ).
    cl_abap_unit_assert=>assert_true( temp14 ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                                            data = ms_data ) ).

    " a picture of the data
    ms_data-logo = lv_svg.
    CLEAR temp51.
    temp52-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp52-source = `LOGO`.
    temp52-w = 10.
    INSERT temp52 INTO TABLE temp51.
    ms_form-t_element = temp51.
    lv_content = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                    data = ms_data )->page( 1 )->content( ).
    temp15 = boolc( lv_content CS |1 0 0 rg\n56.693 785.197 m| ).
    cl_abap_unit_assert=>assert_true( temp15 ).
  ENDMETHOD.

  METHOD image_from_data.
    DATA temp53 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp54 LIKE LINE OF temp53.
    DATA lv_content TYPE string.
    ms_data-logo = image_rgb( ).
    CLEAR temp53.
    temp54-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp54-fixed = abap_true.
    temp54-x = 10.
    temp54-y = 10.
    temp54-w = 40.
    temp54-source = `logo`.
    INSERT temp54 INTO TABLE temp53.
    ms_form-t_element = temp53.
    lv_content = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                     data = ms_data )->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = `q 113.386 0 0 113.386 28.346 700.158 cm /I1 Do Q`
                                        act = lv_content ).
    " without data there is nothing to show
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD header_and_footer.
    DATA temp55 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp56 LIKE LINE OF temp55.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    ms_form-header = `Order {NUMBER}`.
    ms_form-footer = `{page}/{pages}`.
    CLEAR temp55.
    temp56-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    INSERT temp56 INTO TABLE temp55.
    ms_form-t_element = temp55.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 2
                                                     text = `Order 4711` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `1/2` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 2
                                                     text = `2/2` ) ).
  ENDMETHOD.

  METHOD title_of_the_document.
    DATA lv_hex TYPE string.
    DATA temp16 TYPE xsdboolean.
    ms_form-title = `Ti`.
    lv_hex = zabapdoc_cl_adoc_pdf_form=>render( ms_form ).
    temp16 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/Title <FEFF00540069>` ) ).
    cl_abap_unit_assert=>assert_true( temp16 ).
  ENDMETHOD.

  METHOD render_file.
    DATA temp57 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp58 LIKE LINE OF temp57.
    DATA lv_hex TYPE string.
    DATA temp17 TYPE xsdboolean.
    CLEAR temp57.
    temp58-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp58-text = `Dear {NAME}`.
    INSERT temp58 INTO TABLE temp57.
    ms_form-t_element = temp57.
    lv_hex = zabapdoc_cl_adoc_pdf_form=>render( val  = ms_form
                                            data = ms_data ).
    " %PDF-1.4 at the start, %%EOF and a line feed at the end
    cl_abap_unit_assert=>assert_equals( exp = `255044462D312E34`
                                        act = substring( val = lv_hex
                                                         len = 16 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `2525454F460A`
                                        act = substring( val = lv_hex
                                                         off = strlen( lv_hex ) - 12 ) ).
    temp17 = boolc( xstrlen( zabapdoc_cl_adoc_pdf_form=>render( ms_form ) ) > 300 ).
    cl_abap_unit_assert=>assert_true( temp17 ).
  ENDMETHOD.

  METHOD unknown_type_is_skipped.
    DATA temp59 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp60 LIKE LINE OF temp59.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    CLEAR temp59.
    temp60-type = `CHART`.
    temp60-fixed = abap_false.
    temp60-text = `x`.
    INSERT temp60 INTO TABLE temp59.
    temp60-type = `CHART`.
    temp60-fixed = abap_true.
    temp60-text = `x`.
    INSERT temp60 INTO TABLE temp59.
    temp60-type = ``.
    temp60-fixed = abap_false.
    temp60-text = `x`.
    INSERT temp60 INTO TABLE temp59.
    ms_form-t_element = temp59.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_initial( lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD object_public_attributes.
    DATA lo_data TYPE REF TO lcl_data.
    CREATE OBJECT lo_data TYPE lcl_data.
    cl_abap_unit_assert=>assert_equals(
        exp = `visible in Bonn`
        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{SHOWN} in {head-city}`
                                              data = lo_data ) ).
    " private, static, a constant, a method name, nothing at all: no part
    " of what the object hands to a form
    cl_abap_unit_assert=>assert_equals(
        exp = `{HIDDEN} {GV_STATIC} {C_FIXED} {CONSTRUCTOR} {NONE}`
        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{HIDDEN} {GV_STATIC} {C_FIXED} {CONSTRUCTOR} {NONE}`
                                              data = lo_data ) ).
    " a table and an object are no text
    cl_abap_unit_assert=>assert_equals(
        exp = `{T_ROWS} {OTHER}`
        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{T_ROWS} {OTHER}`
                                              data = lo_data ) ).
  ENDMETHOD.

  METHOD object_through_reference.
    " an attribute that is an object is a level of the path like a structure
    DATA lo_data TYPE REF TO lcl_data.
    CREATE OBJECT lo_data TYPE lcl_data.
    CREATE OBJECT lo_data->other TYPE lcl_data.
    lo_data->other->shown = `inner`.
    cl_abap_unit_assert=>assert_equals(
        exp = `inner Bonn`
        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{OTHER-SHOWN} {OTHER-HEAD-CITY}`
                                              data = lo_data ) ).
    " an initial reference leads nowhere
    CLEAR lo_data->other.
    cl_abap_unit_assert=>assert_equals(
        exp = `{OTHER-SHOWN}`
        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{OTHER-SHOWN}`
                                              data = lo_data ) ).
  ENDMETHOD.

  METHOD object_table_rows.
    DATA lo_demo TYPE REF TO zabapdoc_cl_adoc_pdf_demo.
    DATA temp61 TYPE zabapdoc_cl_adoc_pdf_demo=>ty_t_item.
    DATA temp62 LIKE LINE OF temp61.
    DATA temp63 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp64 LIKE LINE OF temp63.
    DATA temp9 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp10 LIKE LINE OF temp9.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    CREATE OBJECT lo_demo TYPE zabapdoc_cl_adoc_pdf_demo.
    lo_demo->vbeln = `80004711`.
    lo_demo->address-city = `Bonn`.
    CLEAR temp61.
    temp62-posnr = 10.
    temp62-arktx = `Hex nut M8`.
    INSERT temp62 INTO TABLE temp61.
    temp62-posnr = 20.
    temp62-arktx = `Hex bolt M8 x 40`.
    INSERT temp62 INTO TABLE temp61.
    temp62-posnr = 30.
    temp62-arktx = `Washer 8.4 mm`.
    INSERT temp62 INTO TABLE temp61.
    temp62-posnr = 40.
    temp62-arktx = `Thread locking fluid`.
    INSERT temp62 INTO TABLE temp61.
    lo_demo->t_items = temp61.
    CLEAR temp63.
    CLEAR temp64.
    temp64-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp64-text = `Delivery {VBELN} to {ADDRESS-CITY}`.
    INSERT temp64 INTO TABLE temp63.
    CLEAR temp64.
    temp64-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp64-source = `t_items`.
    CLEAR temp9.
    temp10-name = `posnr`.
    temp10-title = `Item`.
    temp10-width = 20.
    temp10-align = `R`.
    INSERT temp10 INTO TABLE temp9.
    temp10-name = `arktx`.
    temp10-title = `Material`.
    temp10-width = 0.
    temp10-align = `L`.
    INSERT temp10 INTO TABLE temp9.
    temp64-t_column = temp9.
    INSERT temp64 INTO TABLE temp63.
    ms_form-t_element = temp63.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = lo_demo ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `Delivery 80004711 to Bonn` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `Washer 8.4 mm` ) ).
    " the text, a header row and four rows of two cells
    cl_abap_unit_assert=>assert_equals( exp = 11
                                        act = count( val = lo_pdf->page( 1 )->content( )
                                                     sub = ` Tj` ) ).
  ENDMETHOD.

  METHOD fields_of_a_structure.
    DATA lt_field TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_field.
    DATA temp65 TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_field.
    FIELD-SYMBOLS <temp11> LIKE LINE OF lt_field.
    DATA temp12 LIKE sy-tabix.
    DATA temp66 TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_field.
    FIELD-SYMBOLS <temp13> LIKE LINE OF lt_field.
    DATA temp14 LIKE sy-tabix.
    DATA temp67 TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_field.
    FIELD-SYMBOLS <temp15> LIKE LINE OF lt_field.
    DATA temp16 LIKE sy-tabix.
    DATA temp68 TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_field.
    FIELD-SYMBOLS <temp17> LIKE LINE OF lt_field.
    DATA temp18 LIKE sy-tabix.
    lt_field = zabapdoc_cl_adoc_pdf_form=>fields( ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 7 act = lines( lt_field ) ).
    CLEAR temp65.
    temp65-path = `NAME`.
    temp65-kind = `VALUE`.
    temp12 = sy-tabix.
    READ TABLE lt_field INDEX 1 ASSIGNING <temp11>.
    sy-tabix = temp12.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
        exp = temp65
        act = <temp11> ).
    " a structure is a level of the path, not a field of its own
    CLEAR temp66.
    temp66-path = `HEAD-CITY`.
    temp66-kind = `VALUE`.
    temp14 = sy-tabix.
    READ TABLE lt_field INDEX 3 ASSIGNING <temp13>.
    sy-tabix = temp14.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
        exp = temp66
        act = <temp13> ).
    " a table, then one row per component of its rows
    CLEAR temp67.
    temp67-path = `T_ITEMS`.
    temp67-kind = `TABLE`.
    temp16 = sy-tabix.
    READ TABLE lt_field INDEX 4 ASSIGNING <temp15>.
    sy-tabix = temp16.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
        exp = temp67
        act = <temp15> ).
    CLEAR temp68.
    temp68-path = `TEXT`.
    temp68-kind = `COLUMN`.
    temp68-parent = `T_ITEMS`.
    temp18 = sy-tabix.
    READ TABLE lt_field INDEX 6 ASSIGNING <temp17>.
    sy-tabix = temp18.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
        exp = temp68
        act = <temp17> ).
    " a text has no fields
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_form=>fields( `text` ) ).
  ENDMETHOD.

  METHOD fields_of_an_object.
    DATA lo_demo TYPE REF TO zabapdoc_cl_adoc_pdf_demo.
    DATA lt_field TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_field.
    DATA temp18 TYPE xsdboolean.
    DATA temp1 LIKE sy-subrc.
    DATA temp20 TYPE xsdboolean.
    DATA temp2 LIKE sy-subrc.
    DATA temp21 TYPE xsdboolean.
    DATA temp3 LIKE sy-subrc.
    DATA temp22 TYPE xsdboolean.
    DATA temp4 LIKE sy-subrc.
    DATA lt_local TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_field.
    DATA temp19 TYPE REF TO lcl_data.
    DATA temp23 TYPE xsdboolean.
    DATA temp5 LIKE sy-subrc.
    DATA temp24 TYPE xsdboolean.
    DATA temp6 LIKE sy-subrc.
    DATA temp25 TYPE xsdboolean.
    DATA temp7 LIKE sy-subrc.
    DATA temp26 TYPE xsdboolean.
    DATA temp8 LIKE sy-subrc.
    DATA temp27 TYPE xsdboolean.
    DATA temp9 LIKE sy-subrc.
    DATA temp28 TYPE xsdboolean.
    DATA temp10 LIKE sy-subrc.
    CREATE OBJECT lo_demo TYPE zabapdoc_cl_adoc_pdf_demo.
    lt_field = zabapdoc_cl_adoc_pdf_form=>fields( lo_demo ).
    READ TABLE lt_field WITH KEY path = `VBELN` kind = `VALUE` TRANSPORTING NO FIELDS.
    temp1 = sy-subrc.
    temp18 = boolc( temp1 = 0 ).
    cl_abap_unit_assert=>assert_true( temp18 ).
    READ TABLE lt_field WITH KEY path = `ADDRESS-CITY` kind = `VALUE` TRANSPORTING NO FIELDS.
    temp2 = sy-subrc.
    temp20 = boolc( temp2 = 0 ).
    cl_abap_unit_assert=>assert_true( temp20 ).
    READ TABLE lt_field WITH KEY path = `T_ITEMS` kind = `TABLE` TRANSPORTING NO FIELDS.
    temp3 = sy-subrc.
    temp21 = boolc( temp3 = 0 ).
    cl_abap_unit_assert=>assert_true( temp21 ).
    READ TABLE lt_field WITH KEY path = `MATNR` kind = `COLUMN` parent = `T_ITEMS` TRANSPORTING NO FIELDS.
    temp4 = sy-subrc.
    temp22 = boolc( temp4 = 0 ).
    cl_abap_unit_assert=>assert_true(
        temp22 ).
    " four values, three of the address, the table and its five columns
    cl_abap_unit_assert=>assert_equals( exp = 13 act = lines( lt_field ) ).

    " only what is public: no private attribute, no constant, no static
    CREATE OBJECT temp19 TYPE lcl_data.
    lt_local = zabapdoc_cl_adoc_pdf_form=>fields( temp19 ).
    READ TABLE lt_local WITH KEY path = `SHOWN` TRANSPORTING NO FIELDS.
    temp5 = sy-subrc.
    temp23 = boolc( temp5 = 0 ).
    cl_abap_unit_assert=>assert_true( temp23 ).
    READ TABLE lt_local WITH KEY path = `HIDDEN` TRANSPORTING NO FIELDS.
    temp6 = sy-subrc.
    temp24 = boolc( temp6 = 0 ).
    cl_abap_unit_assert=>assert_false( temp24 ).
    READ TABLE lt_local WITH KEY path = `C_FIXED` TRANSPORTING NO FIELDS.
    temp7 = sy-subrc.
    temp25 = boolc( temp7 = 0 ).
    cl_abap_unit_assert=>assert_false( temp25 ).
    READ TABLE lt_local WITH KEY path = `GV_STATIC` TRANSPORTING NO FIELDS.
    temp8 = sy-subrc.
    temp26 = boolc( temp8 = 0 ).
    cl_abap_unit_assert=>assert_false( temp26 ).
    " rows that are no structure: a table without columns
    READ TABLE lt_local WITH KEY path = `T_ROWS` kind = `TABLE` TRANSPORTING NO FIELDS.
    temp9 = sy-subrc.
    temp27 = boolc( temp9 = 0 ).
    cl_abap_unit_assert=>assert_true( temp27 ).
    READ TABLE lt_local WITH KEY parent = `T_ROWS` TRANSPORTING NO FIELDS.
    temp10 = sy-subrc.
    temp28 = boolc( temp10 = 0 ).
    cl_abap_unit_assert=>assert_false( temp28 ).
  ENDMETHOD.

  METHOD fields_stop_at_a_cycle.
    " an object that points at itself is followed three levels deep
    DATA lo_data TYPE REF TO lcl_data.
    DATA lt_field TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_field.
    DATA temp29 TYPE xsdboolean.
    DATA temp11 LIKE sy-subrc.
    DATA temp30 TYPE xsdboolean.
    DATA temp12 LIKE sy-subrc.
    CREATE OBJECT lo_data TYPE lcl_data.
    lo_data->other = lo_data.
    lt_field = zabapdoc_cl_adoc_pdf_form=>fields( lo_data ).
    READ TABLE lt_field WITH KEY path = `OTHER-OTHER-SHOWN` TRANSPORTING NO FIELDS.
    temp11 = sy-subrc.
    temp29 = boolc( temp11 = 0 ).
    cl_abap_unit_assert=>assert_true( temp29 ).
    READ TABLE lt_field WITH KEY path = `OTHER-OTHER-OTHER-SHOWN` TRANSPORTING NO FIELDS.
    temp12 = sy-subrc.
    temp30 = boolc( temp12 = 0 ).
    cl_abap_unit_assert=>assert_false( temp30 ).
  ENDMETHOD.

  METHOD data_sample_of_a_class.
    " the name from a reference typed with the class: in a renamed copy of
    " this repository it is the renamed class
    DATA lo_demo TYPE REF TO zabapdoc_cl_adoc_pdf_demo.
    DATA li_data TYPE REF TO zabapdoc_if_adoc_pdf_data.
    FIELD-SYMBOLS <temp69> LIKE LINE OF lo_demo->t_items.
    DATA temp70 LIKE sy-tabix.
    FIELD-SYMBOLS <temp71> LIKE LINE OF lo_demo->t_items.
    DATA temp72 LIKE sy-tabix.
    FIELD-SYMBOLS <temp73> LIKE LINE OF lo_demo->t_items.
    DATA temp74 LIKE sy-tabix.
    li_data = zabapdoc_cl_adoc_pdf_form=>data_sample( zabapdoc_cl_adoc_pdf_context=>rtti_get_ref_type_name( lo_demo ) ).
    cl_abap_unit_assert=>assert_bound( li_data ).
    " the class sets nothing: a text shows its name, a table has three rows
    cl_abap_unit_assert=>assert_equals( exp = `NAME in CITY`
                                        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{NAME} in {ADDRESS-CITY}`
                                                                              data = li_data ) ).
    lo_demo ?= li_data.
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( lo_demo->t_items ) ).
    temp70 = sy-tabix.
    READ TABLE lo_demo->t_items INDEX 2 ASSIGNING <temp69>.
    sy-tabix = temp70.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 20 act = <temp69>-posnr ).
    temp72 = sy-tabix.
    READ TABLE lo_demo->t_items INDEX 2 ASSIGNING <temp71>.
    sy-tabix = temp72.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `MATNR 2` act = <temp71>-matnr ).
    temp74 = sy-tabix.
    READ TABLE lo_demo->t_items INDEX 3 ASSIGNING <temp73>.
    sy-tabix = temp74.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `37.50` act = |{ <temp73>-lfimg }| ).
  ENDMETHOD.

  METHOD data_sample_refused.
    " a class that is no data class, a name that is no class, no name
    DATA lt_name TYPE string_table.
    DATA lo_writer TYPE REF TO zabapdoc_cl_adoc_pdf_writer.
    DATA li_data   TYPE REF TO zabapdoc_if_adoc_pdf_data.
    DATA temp75 TYPE string_table.
    DATA lv_name LIKE LINE OF lt_name.
    CLEAR temp75.
    INSERT zabapdoc_cl_adoc_pdf_context=>rtti_get_ref_type_name( lo_writer ) INTO TABLE temp75.
    INSERT zabapdoc_cl_adoc_pdf_context=>rtti_get_ref_type_name( li_data ) INTO TABLE temp75.
    INSERT `ZABAPDOC_NO_SUCH_CLASS` INTO TABLE temp75.
    INSERT `` INTO TABLE temp75.
    lt_name = temp75.
    LOOP AT lt_name INTO lv_name.
      TRY.
          zabapdoc_cl_adoc_pdf_form=>data_sample( lv_name ).
          cl_abap_unit_assert=>fail( lv_name ).
        CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.

  METHOD form_with_its_data_class.
    " what an editor does for its preview: the form names its class
    DATA lo_demo TYPE REF TO zabapdoc_cl_adoc_pdf_demo.
    DATA temp77 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp78 LIKE LINE OF temp77.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    ms_form-data_class = zabapdoc_cl_adoc_pdf_context=>rtti_get_ref_type_name( lo_demo ).
    CLEAR temp77.
    temp78-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp78-text = `Order {BSTNK}`.
    INSERT temp78 INTO TABLE temp77.
    ms_form-t_element = temp77.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = zabapdoc_cl_adoc_pdf_form=>data_sample( ms_form-data_class ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `Order BSTNK` ) ).
  ENDMETHOD.

  METHOD items.
      DATA temp79 TYPE ltcl_form=>ty_s_item.
    CLEAR ms_data-t_items.
    DO val TIMES.
      CLEAR temp79.
      temp79-pos = sy-index.
      temp79-text = `Nut`.
      INSERT temp79 INTO TABLE ms_data-t_items.
    ENDDO.
  ENDMETHOD.

  METHOD absolute_text_position.
    DATA temp80 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp81 LIKE LINE OF temp80.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    " an element of an absolute form stands at its position without being
    " marked as fixed - the same line fixed_text_position expects
    ms_form-absolute = abap_true.
    CLEAR temp80.
    temp81-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp81-x = 10.
    temp81-y = 30.
    temp81-text = `No. {NUMBER}`.
    INSERT temp81 INTO TABLE temp80.
    ms_form-t_element = temp80.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals(
        exp = |BT /F1 10 Tf 28.346 749.671 Td { lo_pdf->font( `Helvetica` )->encode( `No. 4711` ) } Tj ET|
        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD absolute_has_no_flow.
    DATA temp82 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp83 LIKE LINE OF temp82.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    " a space and a page break mean nothing on a canvas
    ms_form-absolute = abap_true.
    CLEAR temp82.
    CLEAR temp83.
    temp83-type = zabapdoc_cl_adoc_pdf_form=>cs_type-spacer.
    temp83-h = 50.
    INSERT temp83 INTO TABLE temp82.
    CLEAR temp83.
    temp83-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    INSERT temp83 INTO TABLE temp82.
    CLEAR temp83.
    temp83-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp83-x = 10.
    temp83-y = 30.
    temp83-text = `Here`.
    INSERT temp83 INTO TABLE temp82.
    ms_form-t_element = temp82.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = |BT /F1 10 Tf 28.346 749.671 Td { lo_pdf->font( `Helvetica` )->encode( `Here` ) } Tj ET|
        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD absolute_table_position.
    " a table 30 mm from the left and 100 mm from the top is the table of
    " a flow that has this left margin and 80 mm of space above it
    DATA temp84 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp85 LIKE LINE OF temp84.
    DATA lt_column LIKE temp84.
    DATA ls_flow LIKE ms_form.
    DATA temp86 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp87 LIKE LINE OF temp86.
    DATA lo_flow TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp88 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp89 LIKE LINE OF temp88.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    FIELD-SYMBOLS <temp90> LIKE LINE OF ms_form-t_element.
    DATA temp91 LIKE sy-tabix.
    DATA lv_content TYPE string.
    DATA temp31 TYPE xsdboolean.
    DATA temp32 TYPE xsdboolean.
    CLEAR temp84.
    temp85-name = `pos`.
    temp85-title = `Pos`.
    temp85-width = 20.
    temp85-align = `R`.
    INSERT temp85 INTO TABLE temp84.
    temp85-name = `text`.
    temp85-title = `Item`.
    temp85-width = 0.
    temp85-align = `L`.
    INSERT temp85 INTO TABLE temp84.
    lt_column = temp84.

    ls_flow = ms_form.
    ls_flow-margin_left = 30.
    CLEAR temp86.
    CLEAR temp87.
    temp87-type = zabapdoc_cl_adoc_pdf_form=>cs_type-spacer.
    temp87-h = 80.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp87-source = `t_items`.
    temp87-t_column = lt_column.
    INSERT temp87 INTO TABLE temp86.
    ls_flow-t_element = temp86.
    lo_flow = zabapdoc_cl_adoc_pdf_form=>build( val  = ls_flow
                                                  data = ms_data ).

    " without a width it ends at the right margin of the form
    ms_form-absolute = abap_true.
    CLEAR temp88.
    temp89-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp89-x = 30.
    temp89-y = 100.
    temp89-h = 20.
    temp89-source = `t_items`.
    temp89-t_column = lt_column.
    INSERT temp89 INTO TABLE temp88.
    ms_form-t_element = temp88.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = lo_flow->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).

    " 100 mm wide: 20 mm for the first column, 80 mm (226.772 points) for
    " the second, which starts 50 mm (141.732 points) from the left. The
    " header row is 18.5 points high, its top edge 100 mm from the top
    temp91 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp90>.
    sy-tabix = temp91.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp90>-w = 100.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                           data = ms_data ).
    lv_content = lo_pdf->page( 1 )->content( ).
    temp31 = boolc( lv_content CS `85.039 539.925 56.693 18.5 re B` ).
    cl_abap_unit_assert=>assert_true( temp31 ).
    temp32 = boolc( lv_content CS `141.732 539.925 226.772 18.5 re B` ).
    cl_abap_unit_assert=>assert_true( temp32 ).
  ENDMETHOD.

  METHOD absolute_below_a_table.
    " what stands below a table keeps its distance to the end of the
    " table, however high the table was drawn on the canvas; what stands
    " beside it stays where it is
    DATA temp92 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp93 LIKE LINE OF temp92.
    DATA lt_column LIKE temp92.
    DATA temp94 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp95 LIKE LINE OF temp94.
    DATA lo_low TYPE REF TO zabapdoc_cl_adoc_pdf.
    FIELD-SYMBOLS <temp96> LIKE LINE OF ms_form-t_element.
    DATA temp97 LIKE sy-tabix.
    FIELD-SYMBOLS <temp98> LIKE LINE OF ms_form-t_element.
    DATA temp99 LIKE sy-tabix.
    DATA lo_high TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp33 TYPE xsdboolean.
    DATA lo_empty TYPE REF TO zabapdoc_cl_adoc_pdf.
    CLEAR temp92.
    temp93-name = `pos`.
    temp93-title = `Pos`.
    temp93-width = 20.
    temp93-align = `R`.
    INSERT temp93 INTO TABLE temp92.
    temp93-name = `text`.
    temp93-title = `Item`.
    temp93-width = 0.
    temp93-align = `L`.
    INSERT temp93 INTO TABLE temp92.
    lt_column = temp92.

    ms_form-absolute = abap_true.
    CLEAR temp94.
    CLEAR temp95.
    temp95-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp95-x = 20.
    temp95-y = 115.
    temp95-text = `Below`.
    INSERT temp95 INTO TABLE temp94.
    CLEAR temp95.
    temp95-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp95-x = 150.
    temp95-y = 102.
    temp95-text = `Beside`.
    INSERT temp95 INTO TABLE temp94.
    CLEAR temp95.
    temp95-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp95-x = 20.
    temp95-y = 100.
    temp95-w = 100.
    temp95-h = 10.
    temp95-source = `t_items`.
    temp95-t_column = lt_column.
    INSERT temp95 INTO TABLE temp94.
    ms_form-t_element = temp94.
    lo_low = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).

    temp97 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp96>.
    sy-tabix = temp97.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp96>-y = 135.
    temp99 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 3 ASSIGNING <temp98>.
    sy-tabix = temp99.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp98>-h = 30.
    lo_high = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                  data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = lo_low->page( 1 )->content( )
                                        act = lo_high->page( 1 )->content( ) ).

    " Beside: 150 mm from the left, the top of the line 102 mm from the top
    temp33 = boolc( lo_low->page( 1 )->content( ) CS
|425.197 545.576 Td { lo_low->font( `Helvetica` )->encode( `Beside` ) } Tj| ).
    cl_abap_unit_assert=>assert_true(
        temp33 ).

    " without rows the table is its header row, and Below moves up with it
    CLEAR ms_data-t_items.
    lo_empty = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                   data = ms_data ).
    cl_abap_unit_assert=>assert_differs( exp = lo_high->page( 1 )->content( )
                                         act = lo_empty->page( 1 )->content( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_empty
                                                     page = 1
                                                     text = `Below` ) ).
  ENDMETHOD.

  METHOD absolute_table_pages.
    DATA temp100 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp101 LIKE LINE OF temp100.
    DATA temp20 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp21 LIKE LINE OF temp20.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_last TYPE i.
    DATA temp34 TYPE xsdboolean.
    " a table that goes on on the next page takes what is below it along
    items( 80 ).
    ms_form-absolute = abap_true.
    CLEAR temp100.
    CLEAR temp101.
    temp101-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp101-x = 20.
    temp101-y = 30.
    temp101-text = `Above`.
    INSERT temp101 INTO TABLE temp100.
    CLEAR temp101.
    temp101-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp101-x = 20.
    temp101-y = 115.
    temp101-text = `Below`.
    INSERT temp101 INTO TABLE temp100.
    CLEAR temp101.
    temp101-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp101-x = 20.
    temp101-y = 100.
    temp101-w = 100.
    temp101-h = 10.
    temp101-source = `t_items`.
    CLEAR temp20.
    temp21-name = `pos`.
    temp21-title = `Pos`.
    temp21-width = 20.
    temp21-align = `R`.
    INSERT temp21 INTO TABLE temp20.
    temp101-t_column = temp20.
    INSERT temp101 INTO TABLE temp100.
    ms_form-t_element = temp100.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    lv_last = lo_pdf->page_count( ).
    temp34 = boolc( lv_last > 1 ).
    cl_abap_unit_assert=>assert_true( temp34 ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf = lo_pdf page = 1 text = `Above` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = shown( pdf = lo_pdf page = 1 text = `Below` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf = lo_pdf page = lv_last text = `Below` ) ).
  ENDMETHOD.

  METHOD absolute_text_grows.
    DATA temp102 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp103 LIKE LINE OF temp102.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA ls_fixed TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp104 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp105 LIKE LINE OF temp104.
    DATA lo_fixed TYPE REF TO zabapdoc_cl_adoc_pdf.
    FIELD-SYMBOLS <temp106> LIKE LINE OF ms_form-t_element.
    DATA temp107 LIKE sy-tabix.
    FIELD-SYMBOLS <temp108> LIKE LINE OF ms_form-t_element.
    DATA temp109 LIKE sy-tabix.
    FIELD-SYMBOLS <temp110> LIKE LINE OF ls_fixed-t_element.
    DATA temp111 LIKE sy-tabix.
    " 14.4 points: a line is 6.35 mm high, four lines 25.4 mm. The text is
    " drawn 5 mm high: what stands below it keeps its distance to where
    " its lines end, what stands beside it stays where it is
    ms_form-absolute = abap_true.
    CLEAR temp102.
    CLEAR temp103.
    temp103-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp103-x = 20.
    temp103-y = 60.
    temp103-text = `Below`.
    INSERT temp103 INTO TABLE temp102.
    CLEAR temp103.
    temp103-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp103-x = 150.
    temp103-y = 52.
    temp103-text = `Beside`.
    INSERT temp103 INTO TABLE temp102.
    CLEAR temp103.
    temp103-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp103-x = 20.
    temp103-y = 50.
    temp103-h = 5.
    temp103-size = `14.4`.
    temp103-text = |A\nB\nC\nD|.
    INSERT temp103 INTO TABLE temp102.
    ms_form-t_element = temp102.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).

    ls_fixed = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp104.
    CLEAR temp105.
    temp105-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp105-fixed = abap_true.
    temp105-x = 20.
    temp105-y = 50.
    temp105-size = `14.4`.
    temp105-text = |A\nB\nC\nD|.
    INSERT temp105 INTO TABLE temp104.
    CLEAR temp105.
    temp105-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp105-fixed = abap_true.
    temp105-x = 150.
    temp105-y = 52.
    temp105-text = `Beside`.
    INSERT temp105 INTO TABLE temp104.
    CLEAR temp105.
    temp105-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp105-fixed = abap_true.
    temp105-x = 20.
    temp105-y = `80.4`.
    temp105-text = `Below`.
    INSERT temp105 INTO TABLE temp104.
    ls_fixed-t_element = temp104.
    lo_fixed = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed ).
    cl_abap_unit_assert=>assert_equals( exp = lo_fixed->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).

    " drawn high enough, nothing moves
    temp107 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 3 ASSIGNING <temp106>.
    sy-tabix = temp107.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp106>-h = 30.
    temp109 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp108>.
    sy-tabix = temp109.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp108>-y = 85.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    temp111 = sy-tabix.
    READ TABLE ls_fixed-t_element INDEX 3 ASSIGNING <temp110>.
    sy-tabix = temp111.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp110>-y = 85.
    lo_fixed = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed ).
    cl_abap_unit_assert=>assert_equals( exp = lo_fixed->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD absolute_text_next_page.
    DATA temp112 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp113 LIKE LINE OF temp112.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA ls_fixed TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp114 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp115 LIKE LINE OF temp114.
    DATA lo_fixed TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp116 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp117 LIKE LINE OF temp116.
    " from 250 mm on, four lines of 6.35 mm fit above the bottom margin at
    " 277 mm; the other four go on at the top margin of the next page, and
    " what stood 5 mm below the text follows them at that distance
    ms_form-absolute = abap_true.
    CLEAR temp112.
    CLEAR temp113.
    temp113-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp113-x = 20.
    temp113-y = 250.
    temp113-h = 5.
    temp113-size = `14.4`.
    temp113-text = |A\nB\nC\nD\nE\nF\nG\nH|.
    INSERT temp113 INTO TABLE temp112.
    CLEAR temp113.
    temp113-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp113-x = 20.
    temp113-y = 260.
    temp113-text = `Below`.
    INSERT temp113 INTO TABLE temp112.
    ms_form-t_element = temp112.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lo_pdf->page_count( ) ).

    ls_fixed = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp114.
    temp115-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp115-fixed = abap_true.
    temp115-x = 20.
    temp115-y = 250.
    temp115-size = `14.4`.
    temp115-text = |A\nB\nC\nD|.
    INSERT temp115 INTO TABLE temp114.
    ls_fixed-t_element = temp114.
    lo_fixed = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed ).
    cl_abap_unit_assert=>assert_equals( exp = lo_fixed->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).

    CLEAR temp116.
    CLEAR temp117.
    temp117-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp117-fixed = abap_true.
    temp117-x = 20.
    temp117-y = 20.
    temp117-size = `14.4`.
    temp117-text = |E\nF\nG\nH|.
    INSERT temp117 INTO TABLE temp116.
    CLEAR temp117.
    temp117-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp117-fixed = abap_true.
    temp117-x = 20.
    temp117-y = `50.4`.
    temp117-text = `Below`.
    INSERT temp117 INTO TABLE temp116.
    ls_fixed-t_element = temp116.
    lo_fixed = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed ).
    cl_abap_unit_assert=>assert_equals( exp = lo_fixed->page( 1 )->content( )
                                        act = lo_pdf->page( 2 )->content( ) ).
  ENDMETHOD.

  METHOD absolute_page_break.
    DATA temp118 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp119 LIKE LINE OF temp118.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA ls_fixed TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp120 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp121 LIKE LINE OF temp120.
    DATA temp122 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp123 LIKE LINE OF temp122.
    DATA temp124 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp125 LIKE LINE OF temp124.
    " what stands at the y of a page break and below it is on the next
    " page, from the top margin on - at the distance it has to the break
    ms_form-absolute = abap_true.
    CLEAR temp118.
    CLEAR temp119.
    temp119-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp119-x = 20.
    temp119-y = 30.
    temp119-text = `Above`.
    INSERT temp119 INTO TABLE temp118.
    CLEAR temp119.
    temp119-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    temp119-y = 100.
    INSERT temp119 INTO TABLE temp118.
    CLEAR temp119.
    temp119-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp119-x = 20.
    temp119-y = 100.
    temp119-text = `Top`.
    INSERT temp119 INTO TABLE temp118.
    CLEAR temp119.
    temp119-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp119-x = 20.
    temp119-y = 130.
    temp119-text = `Below`.
    INSERT temp119 INTO TABLE temp118.
    CLEAR temp119.
    temp119-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    temp119-y = 200.
    INSERT temp119 INTO TABLE temp118.
    CLEAR temp119.
    temp119-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp119-x = 20.
    temp119-y = 210.
    temp119-text = `Third`.
    INSERT temp119 INTO TABLE temp118.
    ms_form-t_element = temp118.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lo_pdf->page_count( ) ).

    ls_fixed = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp120.
    temp121-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp121-fixed = abap_true.
    temp121-x = 20.
    temp121-y = 30.
    temp121-text = `Above`.
    INSERT temp121 INTO TABLE temp120.
    ls_fixed-t_element = temp120.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed )->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).
    CLEAR temp122.
    temp123-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp123-fixed = abap_true.
    temp123-x = 20.
    temp123-y = 20.
    temp123-text = `Top`.
    INSERT temp123 INTO TABLE temp122.
    temp123-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp123-fixed = abap_true.
    temp123-x = 20.
    temp123-y = 50.
    temp123-text = `Below`.
    INSERT temp123 INTO TABLE temp122.
    ls_fixed-t_element = temp122.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed )->page( 1 )->content( )
                                        act = lo_pdf->page( 2 )->content( ) ).
    CLEAR temp124.
    temp125-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp125-fixed = abap_true.
    temp125-x = 20.
    temp125-y = 30.
    temp125-text = `Third`.
    INSERT temp125 INTO TABLE temp124.
    ls_fixed-t_element = temp124.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed )->page( 1 )->content( )
                                        act = lo_pdf->page( 3 )->content( ) ).
  ENDMETHOD.

  METHOD every_page_numbers.
    DATA temp126 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp127 LIKE LINE OF temp126.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lt_unknown TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    FIELD-SYMBOLS <temp128> LIKE LINE OF lt_unknown.
    DATA temp129 LIKE sy-tabix.
    " a text on every page knows the numbers of the pages, as a header
    " does - with data and without, and the check does not miss them
    ms_form-absolute = abap_true.
    CLEAR temp126.
    CLEAR temp127.
    temp127-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp127-every_page = abap_true.
    temp127-x = 150.
    temp127-y = 10.
    temp127-text = `{NAME} {page}/{pages}`.
    INSERT temp127 INTO TABLE temp126.
    CLEAR temp127.
    temp127-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp127-x = 20.
    temp127-y = 30.
    temp127-text = `{page}`.
    INSERT temp127 INTO TABLE temp126.
    CLEAR temp127.
    temp127-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    temp127-y = 100.
    INSERT temp127 INTO TABLE temp126.
    ms_form-t_element = temp126.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Ada 1/2` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 2 text = `Ada 2/2` ) ).
    " a text that is on one page has no number: the placeholder stays
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `{page}` ) ).
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 2 text = `{NAME} 2/2` ) ).

    lt_unknown = zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                     data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_unknown ) ).
    temp129 = sy-tabix.
    READ TABLE lt_unknown INDEX 1 ASSIGNING <temp128>.
    sy-tabix = temp129.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = <temp128>-element ).
  ENDMETHOD.

  METHOD every_page_some_pages.
    DATA temp130 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp131 LIKE LINE OF temp130.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_shown TYPE string.
    " of the elements of every page: one for the first page, one for the
    " others, one for the last, one for all
    ms_form-absolute = abap_true.
    CLEAR temp130.
    CLEAR temp131.
    temp131-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp131-every_page = abap_true.
    temp131-pages = `FIRST`.
    temp131-x = 20.
    temp131-y = 10.
    temp131-text = `Letter`.
    INSERT temp131 INTO TABLE temp130.
    CLEAR temp131.
    temp131-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp131-every_page = abap_true.
    temp131-pages = `following`.
    temp131-x = 20.
    temp131-y = 10.
    temp131-text = `Page`.
    INSERT temp131 INTO TABLE temp130.
    CLEAR temp131.
    temp131-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp131-every_page = abap_true.
    temp131-pages = `LAST`.
    temp131-x = 20.
    temp131-y = 280.
    temp131-text = `End`.
    INSERT temp131 INTO TABLE temp130.
    CLEAR temp131.
    temp131-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp131-every_page = abap_true.
    temp131-x = 100.
    temp131-y = 10.
    temp131-text = `All`.
    INSERT temp131 INTO TABLE temp130.
    CLEAR temp131.
    temp131-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    temp131-y = 100.
    INSERT temp131 INTO TABLE temp130.
    CLEAR temp131.
    temp131-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    temp131-y = 200.
    INSERT temp131 INTO TABLE temp130.
    ms_form-t_element = temp130.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lo_pdf->page_count( ) ).
    lv_shown = ``.
    DO 3 TIMES.
      lv_shown = |{ lv_shown }{ shown( pdf = lo_pdf page = sy-index text = `Letter` )
                 }{ shown( pdf = lo_pdf page = sy-index text = `Page` )
                 }{ shown( pdf = lo_pdf page = sy-index text = `End` )
                 }{ shown( pdf = lo_pdf page = sy-index text = `All` ) } |.
    ENDDO.
    cl_abap_unit_assert=>assert_equals( exp = `1001 0101 0111 `
                                        act = lv_shown ).
  ENDMETHOD.

  METHOD dashed_line.
    DATA temp132 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp133 LIKE LINE OF temp132.
    DATA lv_content TYPE string.
    " dashes of 2 mm, 5.669 points, and a solid line after them
    ms_form-absolute = abap_true.
    CLEAR temp132.
    CLEAR temp133.
    temp133-type = zabapdoc_cl_adoc_pdf_form=>cs_type-line.
    temp133-x = 20.
    temp133-y = 30.
    temp133-w = 100.
    temp133-dash = 2.
    INSERT temp133 INTO TABLE temp132.
    CLEAR temp133.
    temp133-type = zabapdoc_cl_adoc_pdf_form=>cs_type-rect.
    temp133-x = 20.
    temp133-y = 40.
    temp133-w = 100.
    temp133-h = 10.
    temp133-dash = 1.
    INSERT temp133 INTO TABLE temp132.
    CLEAR temp133.
    temp133-type = zabapdoc_cl_adoc_pdf_form=>cs_type-line.
    temp133-x = 20.
    temp133-y = 60.
    temp133-w = 100.
    INSERT temp133 INTO TABLE temp132.
    ms_form-t_element = temp132.
    lv_content = zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = lv_content sub = `[5.669 5.669] 0 d` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = lv_content sub = `[2.835 2.835] 0 d` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = count( val = lv_content sub = `[] 0 d` ) ).
  ENDMETHOD.

  METHOD leading_of_a_text.
    DATA temp134 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp135 LIKE LINE OF temp134.
    DATA lv_content TYPE string.
    DATA temp136 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp137 LIKE LINE OF temp136.
    " two lines of 14.4 points, 36 points apart instead of 18: 12.7 mm
    ms_form-absolute = abap_true.
    CLEAR temp134.
    temp135-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp135-x = 20.
    temp135-y = 30.
    temp135-size = `14.4`.
    temp135-leading = `2.5`.
    temp135-text = |A\nB|.
    INSERT temp135 INTO TABLE temp134.
    ms_form-t_element = temp134.
    lv_content = zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 )->content( ).
    CLEAR temp136.
    temp137-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp137-x = 20.
    temp137-y = 30.
    temp137-size = `14.4`.
    temp137-text = `A`.
    INSERT temp137 INTO TABLE temp136.
    temp137-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp137-x = 20.
    temp137-y = `42.7`.
    temp137-size = `14.4`.
    temp137-text = `B`.
    INSERT temp137 INTO TABLE temp136.
    ms_form-t_element = temp136.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 )->content( )
                                        act = lv_content ).
  ENDMETHOD.

  METHOD condition_flow.
    DATA temp138 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp139 LIKE LINE OF temp138.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_without TYPE REF TO zabapdoc_cl_adoc_pdf.
    CLEAR temp138.
    temp139-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp139-text = `Name`.
    temp139-condition = `NAME`.
    INSERT temp139 INTO TABLE temp138.
    temp139-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp139-text = `City`.
    temp139-condition = `head.city`.
    INSERT temp139 INTO TABLE temp138.
    temp139-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp139-text = `Items`.
    temp139-condition = `T_ITEMS`.
    INSERT temp139 INTO TABLE temp138.
    temp139-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp139-text = `No items`.
    temp139-condition = `!T_ITEMS`.
    INSERT temp139 INTO TABLE temp138.
    temp139-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp139-text = `Unknown`.
    temp139-condition = `NONE`.
    INSERT temp139 INTO TABLE temp138.
    temp139-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp139-text = `Not unknown`.
    temp139-condition = `! NONE`.
    INSERT temp139 INTO TABLE temp138.
    ms_form-t_element = temp138.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Name` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `City` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Items` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_pdf page = 1 text = `No items` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_pdf page = 1 text = `Unknown` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Not unknown` ) ).

    " what is shown moves up: Items is where Name was without Name
    CLEAR ms_data-name.
    lo_without = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                     data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_without page = 1 text = `Name` ) ).

    " without data a form shows all it has
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `No items` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Unknown` ) ).
  ENDMETHOD.

  METHOD condition_absolute.
    DATA temp140 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp141 LIKE LINE OF temp140.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA ls_fixed TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp142 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp143 LIKE LINE OF temp142.
    ms_form-absolute = abap_true.
    CLEAR temp140.
    CLEAR temp141.
    temp141-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp141-x = 20.
    temp141-y = 30.
    temp141-text = `Name`.
    temp141-condition = `NAME`.
    INSERT temp141 INTO TABLE temp140.
    CLEAR temp141.
    temp141-type = zabapdoc_cl_adoc_pdf_form=>cs_type-rect.
    temp141-x = 20.
    temp141-y = 40.
    temp141-w = 10.
    temp141-h = 10.
    temp141-condition = `!NAME`.
    INSERT temp141 INTO TABLE temp140.
    CLEAR temp141.
    temp141-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp141-x = 20.
    temp141-y = 50.
    temp141-text = `Every`.
    temp141-every_page = abap_true.
    temp141-condition = `NONE`.
    INSERT temp141 INTO TABLE temp140.
    ms_form-t_element = temp140.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    ls_fixed = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp142.
    temp143-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp143-fixed = abap_true.
    temp143-x = 20.
    temp143-y = 30.
    temp143-text = `Name`.
    INSERT temp143 INTO TABLE temp142.
    ls_fixed-t_element = temp142.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed )->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD hidden_is_not_printed.
    DATA temp144 TYPE ltcl_form=>ty_s_item.
    DATA temp145 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp146 LIKE LINE OF temp145.
    DATA ls_without LIKE ms_form.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_text TYPE string.
    DATA temp35 TYPE xsdboolean.
    DATA temp36 TYPE xsdboolean.
    DATA ls_drawn TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp147> LIKE LINE OF ls_drawn-t_element.
    DATA temp148 LIKE sy-tabix.
    DATA ls_shown LIKE ls_drawn.
    CLEAR temp144.
    temp144-pos = 30.
    INSERT temp144 INTO TABLE ms_data-t_items.
    CLEAR temp145.
    CLEAR temp146.
    temp146-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp146-text = `Before`.
    INSERT temp146 INTO TABLE temp145.
    CLEAR temp146.
    temp146-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp146-text = `Hidden`.
    temp146-hidden = abap_true.
    INSERT temp146 INTO TABLE temp145.
    CLEAR temp146.
    temp146-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp146-text = `With a condition`.
    temp146-hidden = abap_true.
    temp146-condition = `NAME`.
    INSERT temp146 INTO TABLE temp145.
    CLEAR temp146.
    temp146-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp146-fixed = abap_true.
    temp146-x = 20.
    temp146-y = 200.
    temp146-text = `Fixed`.
    temp146-hidden = abap_true.
    INSERT temp146 INTO TABLE temp145.
    CLEAR temp146.
    temp146-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp146-name = `item`.
    temp146-source = `t_items`.
    INSERT temp146 INTO TABLE temp145.
    CLEAR temp146.
    temp146-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp146-block = `item`.
    temp146-text = `Item {POS}`.
    INSERT temp146 INTO TABLE temp145.
    CLEAR temp146.
    temp146-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp146-block = `item`.
    temp146-text = `Of the block`.
    temp146-hidden = abap_true.
    INSERT temp146 INTO TABLE temp145.
    CLEAR temp146.
    temp146-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp146-text = `After`.
    INSERT temp146 INTO TABLE temp145.
    ms_form-t_element = temp145.

    " in the flow what follows moves up: the form prints as the one without
    " the hidden elements - with data and without
    ls_without = ms_form.
    DELETE ls_without-t_element WHERE hidden = abap_true.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_pdf page = 1 text = `Hidden` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_pdf page = 1 text = `Of the block` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Item 10` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = zabapdoc_cl_adoc_pdf_form=>build( val  = ls_without
                                            data = ms_data )->page( 1 )->content( )
        act = lo_pdf->page( 1 )->content( ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>build( ls_without )->page( 1 )->content( )
                                        act = zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 )->content( ) ).

    " the form still has them: its text says so, and reads back the same
    lv_text = zabapdoc_cl_adoc_pdf_form=>stringify( ms_form ).
    temp35 = boolc( lv_text CS `<HIDDEN>` ).
    cl_abap_unit_assert=>assert_true( temp35 ).
    cl_abap_unit_assert=>assert_equals( exp = ms_form act = zabapdoc_cl_adoc_pdf_form=>parse( lv_text ) ).
    temp36 = boolc( zabapdoc_cl_adoc_pdf_form=>stringify( ls_without ) CS `<HIDDEN>` ).
    cl_abap_unit_assert=>assert_false( temp36 ).

    " on a canvas its space stays empty, and the switch to the canvas keeps it
    ls_drawn = zabapdoc_cl_adoc_pdf_form=>to_absolute( val  = ms_form
                                                         data = ms_data ).
    temp148 = sy-tabix.
    READ TABLE ls_drawn-t_element INDEX 2 ASSIGNING <temp147>.
    sy-tabix = temp148.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_true( <temp147>-hidden ).
    ls_shown = ls_drawn.
    DELETE ls_shown-t_element WHERE hidden = abap_true.
    cl_abap_unit_assert=>assert_equals(
        exp = zabapdoc_cl_adoc_pdf_form=>build( val  = ls_shown
                                            data = ms_data )->page( 1 )->content( )
        act = zabapdoc_cl_adoc_pdf_form=>build( val  = ls_drawn
                                            data = ms_data )->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD repeat_flow.
    DATA temp149 TYPE ltcl_form=>ty_s_item.
    DATA temp150 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp151 LIKE LINE OF temp150.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA ls_flow TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp152 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp153 LIKE LINE OF temp152.
    CLEAR temp149.
    temp149-pos = 30.
    INSERT temp149 INTO TABLE ms_data-t_items.
    CLEAR temp150.
    CLEAR temp151.
    temp151-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp151-text = `Before`.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp151-name = `item`.
    temp151-source = `t_items`.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp151-text = `After`.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp151-block = `ITEM`.
    temp151-text = `Item {POS}: {TEXT} for {NAME}`.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp151-block = `item`.
    temp151-text = `({TEXT})`.
    temp151-condition = `TEXT`.
    INSERT temp151 INTO TABLE temp150.
    ms_form-t_element = temp150.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Item 10: Nut for Ada` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Item 20: Bolt for Ada` ) ).
    " the wrapping of the flow joins the words with one blank
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Item 30: for Ada` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `(Nut)` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `(Bolt)` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_pdf page = 1 text = `()` ) ).

    " in the flow, in the order of the rows, between Before and After
    ls_flow = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp152.
    temp153-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp153-text = `Before`.
    INSERT temp153 INTO TABLE temp152.
    temp153-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp153-text = `Item 10: Nut for Ada`.
    INSERT temp153 INTO TABLE temp152.
    temp153-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp153-text = `(Nut)`.
    INSERT temp153 INTO TABLE temp152.
    temp153-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp153-text = `Item 20: Bolt for Ada`.
    INSERT temp153 INTO TABLE temp152.
    temp153-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp153-text = `(Bolt)`.
    INSERT temp153 INTO TABLE temp152.
    temp153-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp153-text = `Item 30:  for Ada`.
    INSERT temp153 INTO TABLE temp152.
    temp153-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp153-text = `After`.
    INSERT temp153 INTO TABLE temp152.
    ls_flow-t_element = temp152.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>build( ls_flow )->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD repeat_flow_without_data.
    DATA temp154 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp155 LIKE LINE OF temp154.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    CLEAR temp154.
    CLEAR temp155.
    temp155-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp155-name = `item`.
    temp155-source = `T_ITEMS`.
    INSERT temp155 INTO TABLE temp154.
    CLEAR temp155.
    temp155-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp155-block = `item`.
    temp155-text = `Item {POS}`.
    INSERT temp155 INTO TABLE temp154.
    ms_form-t_element = temp154.
    " without data the block once, with its placeholders
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Item {POS}` ) ).
    " a table without rows: no block
    CLEAR ms_data-t_items.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                           data = ms_data ).
    cl_abap_unit_assert=>assert_initial( lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD repeat_absolute.
    DATA temp156 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp157 LIKE LINE OF temp156.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA ls_fixed TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp158 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp159 LIKE LINE OF temp158.
    " a block of 10 mm per row from 100 mm on; its elements are placed
    " from the top of the block. What stood 5 mm below the first block
    " follows the last one at that distance
    items( 3 ).
    ms_form-absolute = abap_true.
    CLEAR temp156.
    CLEAR temp157.
    temp157-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp157-x = 20.
    temp157-y = 115.
    temp157-text = `Below`.
    INSERT temp157 INTO TABLE temp156.
    CLEAR temp157.
    temp157-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp157-name = `rows`.
    temp157-x = 20.
    temp157-y = 100.
    temp157-h = 10.
    temp157-source = `T_ITEMS`.
    INSERT temp157 INTO TABLE temp156.
    CLEAR temp157.
    temp157-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp157-block = `rows`.
    temp157-x = 30.
    temp157-y = 2.
    temp157-text = `Item {POS}`.
    INSERT temp157 INTO TABLE temp156.
    ms_form-t_element = temp156.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).

    ls_fixed = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp158.
    temp159-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp159-fixed = abap_true.
    temp159-x = 30.
    temp159-y = 102.
    temp159-text = `Item 1`.
    INSERT temp159 INTO TABLE temp158.
    temp159-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp159-fixed = abap_true.
    temp159-x = 30.
    temp159-y = 112.
    temp159-text = `Item 2`.
    INSERT temp159 INTO TABLE temp158.
    temp159-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp159-fixed = abap_true.
    temp159-x = 30.
    temp159-y = 122.
    temp159-text = `Item 3`.
    INSERT temp159 INTO TABLE temp158.
    temp159-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp159-fixed = abap_true.
    temp159-x = 20.
    temp159-y = 135.
    temp159-text = `Below`.
    INSERT temp159 INTO TABLE temp158.
    ls_fixed-t_element = temp158.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed )->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD repeat_absolute_pages.
    DATA temp160 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp161 LIKE LINE OF temp160.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA ls_fixed TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp162 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp163 LIKE LINE OF temp162.
    DATA lv_first TYPE string.
    " blocks of 10 mm from 100 mm on: 17 fit above the bottom margin at
    " 277 mm, the 18th starts the next page at the top margin
    items( 30 ).
    ms_form-absolute = abap_true.
    CLEAR temp160.
    CLEAR temp161.
    temp161-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp161-name = `rows`.
    temp161-x = 20.
    temp161-y = 100.
    temp161-h = 10.
    temp161-source = `T_ITEMS`.
    INSERT temp161 INTO TABLE temp160.
    CLEAR temp161.
    temp161-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp161-block = `rows`.
    temp161-x = 30.
    temp161-y = 2.
    temp161-text = `Item {POS}`.
    INSERT temp161 INTO TABLE temp160.
    ms_form-t_element = temp160.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Item 17` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_pdf page = 1 text = `Item 18` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 2 text = `Item 18` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 2 text = `Item 30` ) ).

    ls_fixed = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp162.
    temp163-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp163-fixed = abap_true.
    temp163-x = 30.
    temp163-y = 22.
    temp163-text = `Item 18`.
    INSERT temp163 INTO TABLE temp162.
    ls_fixed-t_element = temp162.
    lv_first = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed )->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = lv_first
                                        act = substring( val = lo_pdf->page( 2 )->content( )
                                                         len = strlen( lv_first ) ) ).
  ENDMETHOD.

  METHOD check_block_and_condition.

    DATA lt_exp TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    DATA temp164 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp165 LIKE LINE OF temp164.
    DATA temp166 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    DATA temp167 LIKE LINE OF temp166.

    " a block names the components of a row - also when the table is
    " empty - and those of the data
    CLEAR ms_data-t_items.
    CLEAR temp164.
    CLEAR temp165.
    temp165-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp165-name = `item`.
    temp165-source = `T_ITEMS`.
    INSERT temp165 INTO TABLE temp164.
    CLEAR temp165.
    temp165-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp165-block = `item`.
    temp165-text = `{POS} {TEXT} {NAME} {PRICE}`.
    temp165-condition = `!TEXT`.
    INSERT temp165 INTO TABLE temp164.
    CLEAR temp165.
    temp165-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp165-block = `lost`.
    temp165-text = `x`.
    INSERT temp165 INTO TABLE temp164.
    CLEAR temp165.
    temp165-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp165-text = `{POS}`.
    temp165-condition = `HEAD-NONE`.
    INSERT temp165 INTO TABLE temp164.
    CLEAR temp165.
    temp165-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp165-name = `bad`.
    temp165-source = `NAME`.
    INSERT temp165 INTO TABLE temp164.
    ms_form-t_element = temp164.
    CLEAR temp166.
    CLEAR temp167.
    temp167-name = `PRICE`.
    temp167-part = zabapdoc_cl_adoc_pdf_form=>cs_part-text.
    temp167-element = 2.
    INSERT temp167 INTO TABLE temp166.
    CLEAR temp167.
    temp167-name = `lost`.
    temp167-part = zabapdoc_cl_adoc_pdf_form=>cs_part-block.
    temp167-element = 3.
    INSERT temp167 INTO TABLE temp166.
    CLEAR temp167.
    temp167-name = `HEAD-NONE`.
    temp167-part = zabapdoc_cl_adoc_pdf_form=>cs_part-condition.
    temp167-element = 4.
    INSERT temp167 INTO TABLE temp166.
    CLEAR temp167.
    temp167-name = `POS`.
    temp167-part = zabapdoc_cl_adoc_pdf_form=>cs_part-text.
    temp167-element = 4.
    INSERT temp167 INTO TABLE temp166.
    CLEAR temp167.
    temp167-name = `NAME`.
    temp167-part = zabapdoc_cl_adoc_pdf_form=>cs_part-source.
    temp167-element = 5.
    temp167-label = `bad`.
    INSERT temp167 INTO TABLE temp166.
    lt_exp = temp166.
    cl_abap_unit_assert=>assert_equals( exp = lt_exp
                                        act = zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                                            data = ms_data ) ).

  ENDMETHOD.

  METHOD table_options.
    DATA temp168 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp169 LIKE LINE OF temp168.
    DATA temp22 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp23 LIKE LINE OF temp22.
    DATA temp1 TYPE string_table.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp37 TYPE xsdboolean.
    DATA temp38 TYPE xsdboolean.
    CLEAR temp168.
    temp169-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp169-source = `T_ITEMS`.
    CLEAR temp22.
    CLEAR temp23.
    temp23-name = `TEXT`.
    temp23-title = `Item`.
    temp23-width = 40.
    INSERT temp23 INTO TABLE temp22.
    CLEAR temp23.
    temp23-name = `POS`.
    temp23-title = `Pos`.
    temp23-width = 20.
    temp23-align = `R`.
    INSERT temp23 INTO TABLE temp22.
    temp169-t_column = temp22.
    CLEAR temp169-options.
    CLEAR temp1.
    INSERT `POS` INTO TABLE temp1.
    temp169-options-t_sum = temp1.
    temp169-options-total_text = `Summe`.
    temp169-options-zebra = `CCCCCC`.
    INSERT temp169 INTO TABLE temp168.
    ms_form-t_element = temp168.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `30` ) ).
    " the total row is in the bold cut, as the header row
    temp37 = boolc( lo_pdf->page( 1 )->content( ) CS |{ lo_pdf->font( `Helvetica-Bold` )->encode( `Summe` ) } Tj| ).
    cl_abap_unit_assert=>assert_true(
        temp37 ).
    temp38 = boolc( lo_pdf->page( 1 )->content( ) CS `0.8 0.8 0.8 rg` ).
    cl_abap_unit_assert=>assert_true( temp38 ).
  ENDMETHOD.

  METHOD header_footer_areas.
    DATA lt_exp TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    DATA temp170 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp171 LIKE LINE OF temp170.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp39 TYPE xsdboolean.
    DATA temp40 TYPE xsdboolean.
    DATA temp172 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    DATA temp173 LIKE LINE OF temp172.

    CLEAR ms_form-header_area.
    ms_form-header_area-left = |{ `{NAME}` }\n{ `{HEAD-CITY}` }|.
    ms_form-header_area-right = `Page {page}`.
    CLEAR ms_form-footer_area.
    ms_form-footer_area-center = `{page}/{pages}`.
    " the letterhead of the first page: a logo, no page number
    ms_form-first_page = abap_true.
    CLEAR ms_form-header_first.
    ms_form-header_first-image = image_rgb( ).
    ms_form-header_first-image_align = `R`.
    ms_form-header_first-image_h = 10.
    CLEAR ms_form-footer_first.
    ms_form-footer_first-left = `Bank {NONE}`.
    CLEAR temp170.
    temp171-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    INSERT temp171 INTO TABLE temp170.
    ms_form-t_element = temp170.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_pdf page = 1 text = `Ada` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Bank {NONE}` ) ).
    temp39 = boolc( lo_pdf->page( 1 )->content( ) CS `/I1 Do` ).
    cl_abap_unit_assert=>assert_true( temp39 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 2 text = `Ada` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 2 text = `Bonn` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 2 text = `Page 2` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 2 text = `2/2` ) ).
    temp40 = boolc( lo_pdf->page( 2 )->content( ) CS `/I1 Do` ).
    cl_abap_unit_assert=>assert_false( temp40 ).

    CLEAR temp172.
    temp173-name = `NONE`.
    temp173-part = zabapdoc_cl_adoc_pdf_form=>cs_part-footer.
    INSERT temp173 INTO TABLE temp172.
    lt_exp = temp172.
    cl_abap_unit_assert=>assert_equals( exp = lt_exp
                                        act = zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                                            data = ms_data ) ).
  ENDMETHOD.

  METHOD markup_text.
    DATA temp174 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp175 LIKE LINE OF temp174.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA temp41 TYPE xsdboolean.
    DATA temp42 TYPE xsdboolean.
    CLEAR temp174.
    CLEAR temp175.
    temp175-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp175-markup = abap_true.
    temp175-text = `Dear <b>{NAME}</b>`.
    INSERT temp175 INTO TABLE temp174.
    CLEAR temp175.
    temp175-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp175-fixed = abap_true.
    temp175-markup = abap_true.
    temp175-x = 20.
    temp175-y = 100.
    temp175-w = 50.
    temp175-text = `<i>fixed</i>`.
    INSERT temp175 INTO TABLE temp174.
    CLEAR temp175.
    temp175-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp175-text = `<b>plain</b>`.
    INSERT temp175 INTO TABLE temp174.
    ms_form-t_element = temp174.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    lv_content = lo_pdf->page( 1 )->content( ).
    temp41 = boolc( lv_content CS |{ lo_pdf->font( `Helvetica-Bold` )->encode( `Ada` ) } Tj| ).
    cl_abap_unit_assert=>assert_true(
        temp41 ).
    temp42 = boolc( lv_content CS |{ lo_pdf->font( `Helvetica-Oblique` )->encode( `fixed` ) } Tj| ).
    cl_abap_unit_assert=>assert_true(
        temp42 ).
    " without markup the tags are text
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `<b>plain</b>` ) ).
  ENDMETHOD.

  METHOD justified_fixed_text.
    " two lines in 30 mm: the first is stretched, so its last word ends at
    " the right edge of the box; the last one is not
    DATA temp176 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp177 LIKE LINE OF temp176.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_font TYPE REF TO zabapdoc_if_adoc_pdf_font.
    DATA lv_content TYPE string.
    DATA temp43 TYPE xsdboolean.
    DATA temp44 TYPE xsdboolean.
    DATA temp45 TYPE xsdboolean.
    CLEAR temp176.
    temp177-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp177-fixed = abap_true.
    temp177-x = 20.
    temp177-y = 100.
    temp177-w = 30.
    temp177-align = `J`.
    temp177-text = |aaa bbb ccc ddd eee fff ggg\nhhh iii|.
    INSERT temp177 INTO TABLE temp176.
    ms_form-t_element = temp176.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    lo_font = lo_pdf->font( `Helvetica` ).
    lv_content = lo_pdf->page( 1 )->content( ).
    " the words are written one by one, the last lines of the paragraphs whole
    temp43 = boolc( lv_content CS |{ lo_font->encode( `aaa` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp43 ).
    temp44 = boolc( lv_content CS |{ lo_font->encode( `hhh iii` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp44 ).
    temp45 = boolc( lv_content CS |{ lo_font->encode( `aaa bbb` ) }| ).
    cl_abap_unit_assert=>assert_false( temp45 ).
  ENDMETHOD.

  METHOD paragraph_options.
    DATA temp178 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp179 LIKE LINE OF temp178.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA ls_plain TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp180 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp181 LIKE LINE OF temp180.
    ms_form-space_after = 5.
    ms_form-keep_lines = 2.
    CLEAR temp178.
    temp179-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp179-text = |a\nb|.
    INSERT temp179 INTO TABLE temp178.
    temp179-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp179-text = `c`.
    INSERT temp179 INTO TABLE temp178.
    ms_form-t_element = temp178.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    ls_plain = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp180.
    CLEAR temp181.
    temp181-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp181-text = `a`.
    INSERT temp181 INTO TABLE temp180.
    CLEAR temp181.
    temp181-type = zabapdoc_cl_adoc_pdf_form=>cs_type-spacer.
    temp181-h = 5.
    INSERT temp181 INTO TABLE temp180.
    CLEAR temp181.
    temp181-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp181-text = `b`.
    INSERT temp181 INTO TABLE temp180.
    CLEAR temp181.
    temp181-type = zabapdoc_cl_adoc_pdf_form=>cs_type-spacer.
    temp181-h = 5.
    INSERT temp181 INTO TABLE temp180.
    CLEAR temp181.
    temp181-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp181-text = `c`.
    INSERT temp181 INTO TABLE temp180.
    ls_plain-t_element = temp180.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>build( ls_plain )->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD watermark_and_corners.
    " a watermark on every page, turned and see-through; a rectangle with
    " rounded corners
    DATA temp182 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp183 LIKE LINE OF temp182.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA temp46 TYPE xsdboolean.
    DATA temp47 TYPE xsdboolean.
    CLEAR temp182.
    CLEAR temp183.
    temp183-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp183-fixed = abap_true.
    temp183-every_page = abap_true.
    temp183-x = 40.
    temp183-y = 200.
    temp183-size = 60.
    temp183-angle = 45.
    temp183-opacity = `0.2`.
    temp183-color = `CC0000`.
    temp183-text = `DRAFT`.
    INSERT temp183 INTO TABLE temp182.
    CLEAR temp183.
    temp183-type = zabapdoc_cl_adoc_pdf_form=>cs_type-rect.
    temp183-fixed = abap_true.
    temp183-x = 20.
    temp183-y = 20.
    temp183-w = 50.
    temp183-h = 20.
    temp183-radius = 3.
    INSERT temp183 INTO TABLE temp182.
    ms_form-t_element = temp182.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    lv_content = lo_pdf->page( 1 )->content( ).
    temp46 = boolc( lv_content CS |q\n/GS200_200 gs\n0.707 0.707 -0.707 0.707 | ).
    cl_abap_unit_assert=>assert_true( temp46 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `DRAFT` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 4 act = count( val = lv_content sub = | c\n| ) ).
    " the rectangle is not inside the graphics state of the watermark
    temp47 = boolc( lv_content CS |Q\n| ).
    cl_abap_unit_assert=>assert_true( temp47 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = lv_content sub = `/GS200_200 gs` ) ).
  ENDMETHOD.

  METHOD barcode_elements.
    " in the flow at the left margin, moving the flow on; at a fixed
    " position in its box; its text with placeholders
    DATA temp184 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp185 LIKE LINE OF temp184.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA temp48 TYPE xsdboolean.
    DATA ls_flow TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp186 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp187 LIKE LINE OF temp186.
    DATA lv_below TYPE string.
    DATA temp49 TYPE xsdboolean.
    DATA temp50 TYPE xsdboolean.
    FIELD-SYMBOLS <temp188> LIKE LINE OF ms_form-t_element.
    DATA temp189 LIKE sy-tabix.
    DATA lt_unknown TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    FIELD-SYMBOLS <temp190> LIKE LINE OF lt_unknown.
    DATA temp191 LIKE sy-tabix.
    CLEAR temp184.
    CLEAR temp185.
    temp185-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp185-symbology = `CODE128`.
    temp185-text = `{NAME}-{NUMBER}`.
    temp185-w = 60.
    temp185-h = 15.
    INSERT temp185 INTO TABLE temp184.
    CLEAR temp185.
    temp185-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp185-text = `below`.
    INSERT temp185 INTO TABLE temp184.
    CLEAR temp185.
    temp185-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp185-fixed = abap_true.
    temp185-symbology = `QR`.
    temp185-text = `{HEAD-CITY}`.
    temp185-x = 150.
    temp185-y = 20.
    temp185-w = 30.
    INSERT temp185 INTO TABLE temp184.
    ms_form-t_element = temp184.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    lv_content = lo_pdf->page( 1 )->content( ).
    " the bars of Ada-4711 start at the left margin, 20 mm from the top
    temp48 = boolc( lv_content CS `56.693 742.677 ` ).
    cl_abap_unit_assert=>assert_true( temp48 ).
    " below it: the flow 15 mm further down
    ls_flow = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp186.
    CLEAR temp187.
    temp187-type = zabapdoc_cl_adoc_pdf_form=>cs_type-spacer.
    temp187-h = 15.
    INSERT temp187 INTO TABLE temp186.
    CLEAR temp187.
    temp187-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp187-text = `below`.
    INSERT temp187 INTO TABLE temp186.
    ls_flow-t_element = temp186.
    lv_below = zabapdoc_cl_adoc_pdf_form=>build( ls_flow )->page( 1 )->content( ).
    temp49 = boolc( lv_content CS lv_below ).
    cl_abap_unit_assert=>assert_true( temp49 ).
    " the QR code of Bonn: 21 modules in 30 mm, square
    cl_abap_unit_assert=>assert_equals( exp = 21 act = lines( zabapdoc_cl_adoc_pdf_barcode=>qr( `Bonn` ) ) ).
    temp50 = boolc( lv_content CS `425.197 ` ).
    cl_abap_unit_assert=>assert_true( temp50 ).
    " a placeholder the data does not have is reported
    temp189 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp188>.
    sy-tabix = temp189.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp188>-text = `{NONE}`.
    lt_unknown = zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                     data = ms_data ).
    temp191 = sy-tabix.
    READ TABLE lt_unknown INDEX 1 ASSIGNING <temp190>.
    sy-tabix = temp191.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `NONE`
                                        act = <temp190>-name ).
  ENDMETHOD.

  METHOD bookmark_headings.
    " headings in the flow and at a fixed position are entries of the outline
    DATA lv_hex TYPE string.
    DATA temp192 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp193 LIKE LINE OF temp192.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp51 TYPE xsdboolean.
    DATA temp52 TYPE xsdboolean.
    DATA temp53 TYPE xsdboolean.
    CLEAR temp192.
    CLEAR temp193.
    temp193-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp193-text = `Chapter {NAME}`.
    temp193-bookmark = 1.
    INSERT temp193 INTO TABLE temp192.
    CLEAR temp193.
    temp193-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    INSERT temp193 INTO TABLE temp192.
    CLEAR temp193.
    temp193-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp193-text = `Section`.
    temp193-bookmark = 2.
    INSERT temp193 INTO TABLE temp192.
    CLEAR temp193.
    temp193-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp193-text = `plain`.
    INSERT temp193 INTO TABLE temp192.
    ms_form-t_element = temp192.
    lv_hex = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                           data = ms_data )->render( ).
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    lv_hex = lo_pdf->render( ).
    temp51 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/PageMode /UseOutlines` ) ).
    cl_abap_unit_assert=>assert_true( temp51 ).
    temp52 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( |/Title <{ zabapdoc_cl_adoc_pdf_writer=>hex_utf16( `Chapter Ada` ) }>| ) ).
    cl_abap_unit_assert=>assert_true(
        temp52 ).
    temp53 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( |/Title <{ zabapdoc_cl_adoc_pdf_writer=>hex_utf16( `plain` ) }>| ) ).
    cl_abap_unit_assert=>assert_false(
        temp53 ).
  ENDMETHOD.

  METHOD text_of_new_fields.
    DATA temp194 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp195 LIKE LINE OF temp194.
    DATA temp3 TYPE string_table.
    " what an editor sets beyond the elements of old comes back from the text
    CLEAR ms_form-header_area.
    ms_form-header_area-left = |A\nB|.
    ms_form-header_area-right = `{page}`.
    ms_form-header_area-size = 9.
    ms_form-header_area-image = image_rgb( ).
    ms_form-header_area-image_align = `R`.
    ms_form-header_area-image_h = 10.
    ms_form-first_page = abap_true.
    CLEAR ms_form-footer_first.
    ms_form-footer_first-center = `first`.
    ms_form-space_after = `2.5`.
    ms_form-keep_lines = 2.
    ms_form-background = image_rgb( ).
    CLEAR temp194.
    CLEAR temp195.
    temp195-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp195-text = `<b>x</b>`.
    temp195-markup = abap_true.
    temp195-condition = `!NAME`.
    temp195-bookmark = 2.
    temp195-angle = 45.
    temp195-opacity = `0.5`.
    temp195-align = `J`.
    INSERT temp195 INTO TABLE temp194.
    CLEAR temp195.
    temp195-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp195-name = `item`.
    temp195-source = `T_ITEMS`.
    temp195-h = 10.
    INSERT temp195 INTO TABLE temp194.
    CLEAR temp195.
    temp195-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp195-block = `item`.
    temp195-text = `{POS}`.
    INSERT temp195 INTO TABLE temp194.
    CLEAR temp195.
    temp195-type = zabapdoc_cl_adoc_pdf_form=>cs_type-rect.
    temp195-radius = 3.
    temp195-w = 10.
    temp195-h = 10.
    INSERT temp195 INTO TABLE temp194.
    CLEAR temp195.
    temp195-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp195-symbology = `QR`.
    temp195-text = `{NAME}`.
    temp195-w = 20.
    INSERT temp195 INTO TABLE temp194.
    CLEAR temp195.
    temp195-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp195-source = `T_ITEMS`.
    CLEAR temp195-options.
    CLEAR temp3.
    INSERT `POS` INTO TABLE temp3.
    temp195-options-t_sum = temp3.
    temp195-options-group = `TEXT`.
    temp195-options-carry = abap_true.
    temp195-options-zebra = `EEEEEE`.
    temp195-options-border = `ROWS`.
    temp195-options-total_text = `Summe`.
    INSERT temp195 INTO TABLE temp194.
    ms_form-t_element = temp194.
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabapdoc_cl_adoc_pdf_form=>parse( zabapdoc_cl_adoc_pdf_form=>stringify( ms_form ) ) ).
  ENDMETHOD.

  METHOD absolute_pushed_over.
    DATA temp196 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp197 LIKE LINE OF temp196.
    DATA temp24 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp25 LIKE LINE OF temp24.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA ls_fixed TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp198 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp199 LIKE LINE OF temp198.
    DATA lo_fixed TYPE REF TO zabapdoc_cl_adoc_pdf.
    " an element the table pushed over the bottom margin starts the next
    " page at the top margin, and what was below it follows at its distance
    items( 10 ).
    ms_form-absolute = abap_true.
    CLEAR temp196.
    CLEAR temp197.
    temp197-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp197-x = 10.
    temp197-y = 115.
    temp197-h = 160.
    temp197-text = `Box`.
    INSERT temp197 INTO TABLE temp196.
    CLEAR temp197.
    temp197-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp197-x = 10.
    temp197-y = 125.
    temp197-text = `After`.
    INSERT temp197 INTO TABLE temp196.
    CLEAR temp197.
    temp197-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp197-x = 20.
    temp197-y = 100.
    temp197-w = 100.
    temp197-h = 10.
    temp197-source = `t_items`.
    CLEAR temp24.
    temp25-name = `pos`.
    temp25-title = `Pos`.
    temp25-width = 20.
    temp25-align = `R`.
    INSERT temp25 INTO TABLE temp24.
    temp197-t_column = temp24.
    INSERT temp197 INTO TABLE temp196.
    ms_form-t_element = temp196.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lo_pdf->page_count( ) ).

    " the second page is the page of two fixed texts, 20 and 30 mm from the top
    ls_fixed = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp198.
    temp199-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp199-fixed = abap_true.
    temp199-x = 10.
    temp199-y = 20.
    temp199-text = `Box`.
    INSERT temp199 INTO TABLE temp198.
    temp199-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp199-fixed = abap_true.
    temp199-x = 10.
    temp199-y = 30.
    temp199-text = `After`.
    INSERT temp199 INTO TABLE temp198.
    ls_fixed-t_element = temp198.
    lo_fixed = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed ).
    cl_abap_unit_assert=>assert_equals( exp = lo_fixed->page( 1 )->content( )
                                        act = lo_pdf->page( 2 )->content( ) ).
  ENDMETHOD.

  METHOD absolute_every_page.
    DATA temp200 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp201 LIKE LINE OF temp200.
    DATA temp26 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp27 LIKE LINE OF temp26.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp54 TYPE xsdboolean.
    items( 80 ).
    ms_form-absolute = abap_true.
    CLEAR temp200.
    CLEAR temp201.
    temp201-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp201-every_page = abap_true.
    temp201-x = 150.
    temp201-y = 10.
    temp201-text = `Letterhead`.
    INSERT temp201 INTO TABLE temp200.
    CLEAR temp201.
    temp201-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp201-x = 20.
    temp201-y = 100.
    temp201-w = 100.
    temp201-h = 10.
    temp201-source = `t_items`.
    CLEAR temp26.
    temp27-name = `pos`.
    temp27-title = `Pos`.
    temp27-width = 20.
    temp27-align = `R`.
    INSERT temp27 INTO TABLE temp26.
    temp201-t_column = temp26.
    INSERT temp201 INTO TABLE temp200.
    ms_form-t_element = temp200.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    temp54 = boolc( lo_pdf->page_count( ) > 1 ).
    cl_abap_unit_assert=>assert_true( temp54 ).
    DO lo_pdf->page_count( ) TIMES.
      cl_abap_unit_assert=>assert_equals( exp = 1
                                          act = shown( pdf  = lo_pdf
                                                       page = sy-index
                                                       text = `Letterhead` ) ).
    ENDDO.
  ENDMETHOD.

  METHOD text_keeps_blanks.
    " blanks in a row, at the start and at the end of a text are the text's
    " own; what stands around the form is not
    DATA temp202 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp203 LIKE LINE OF temp202.
    DATA lv_text TYPE string.
    CLEAR temp202.
    temp203-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp203-text = `  Aisle {AISLE}    Level {LEVEL}  `.
    INSERT temp203 INTO TABLE temp202.
    ms_form-t_element = temp202.
    lv_text = zabapdoc_cl_adoc_pdf_form=>stringify( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabapdoc_cl_adoc_pdf_form=>parse( lv_text ) ).
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabapdoc_cl_adoc_pdf_form=>parse( |\n  { lv_text }\n| ) ).
  ENDMETHOD.

  METHOD to_absolute_places.
    " the flow laid out once more: each element where it began, as wide as
    " the margins leave, as high as it was; a space is the distance between
    " two, a page break begins the page again at its top margin
    DATA temp204 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp205 LIKE LINE OF temp204.
    DATA ls_absolute TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA ls_a TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp28> LIKE LINE OF ls_absolute-t_element.
    DATA temp29 LIKE sy-tabix.
    DATA ls_b TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp30> LIKE LINE OF ls_absolute-t_element.
    DATA temp31 LIKE sy-tabix.
    DATA ls_rule TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp32> LIKE LINE OF ls_absolute-t_element.
    DATA temp33 LIKE sy-tabix.
    DATA ls_box TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp34> LIKE LINE OF ls_absolute-t_element.
    DATA temp35 LIKE sy-tabix.
    DATA ls_c TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp36> LIKE LINE OF ls_absolute-t_element.
    DATA temp37 LIKE sy-tabix.
    DATA temp55 TYPE xsdboolean.
    CLEAR temp204.
    CLEAR temp205.
    temp205-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp205-name = `a`.
    temp205-text = `a`.
    INSERT temp205 INTO TABLE temp204.
    CLEAR temp205.
    temp205-type = zabapdoc_cl_adoc_pdf_form=>cs_type-spacer.
    temp205-h = 30.
    INSERT temp205 INTO TABLE temp204.
    CLEAR temp205.
    temp205-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp205-name = `b`.
    temp205-text = `b`.
    temp205-align = `R`.
    INSERT temp205 INTO TABLE temp204.
    CLEAR temp205.
    temp205-type = zabapdoc_cl_adoc_pdf_form=>cs_type-line.
    temp205-name = `rule`.
    INSERT temp205 INTO TABLE temp204.
    CLEAR temp205.
    temp205-type = zabapdoc_cl_adoc_pdf_form=>cs_type-rect.
    temp205-name = `box`.
    temp205-x = 5.
    temp205-y = 6.
    temp205-w = 7.
    temp205-h = 8.
    INSERT temp205 INTO TABLE temp204.
    CLEAR temp205.
    temp205-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    INSERT temp205 INTO TABLE temp204.
    CLEAR temp205.
    temp205-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp205-name = `c`.
    temp205-text = `c`.
    INSERT temp205 INTO TABLE temp204.
    ms_form-t_element = temp204.
    ls_absolute = zabapdoc_cl_adoc_pdf_form=>to_absolute( ms_form ).

    cl_abap_unit_assert=>assert_true( ls_absolute-absolute ).
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lines( ls_absolute-t_element ) ).
    temp29 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 1 ASSIGNING <temp28>.
    sy-tabix = temp29.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_a = <temp28>.
    temp31 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 2 ASSIGNING <temp30>.
    sy-tabix = temp31.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_b = <temp30>.
    temp33 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 3 ASSIGNING <temp32>.
    sy-tabix = temp33.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_rule = <temp32>.
    temp35 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 4 ASSIGNING <temp34>.
    sy-tabix = temp35.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_box = <temp34>.
    temp37 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 5 ASSIGNING <temp36>.
    sy-tabix = temp37.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_c = <temp36>.

    " one line of 10 points is 12.5 points high: 4.41 mm
    cl_abap_unit_assert=>assert_equals( exp = `a 20.00 20.00 170.00 4.41`
                                        act = |{ ls_a-name } { ls_a-x } { ls_a-y } { ls_a-w } { ls_a-h }| ).
    cl_abap_unit_assert=>assert_equals( exp = `b 20.00 54.41 170.00 4.41 R`
                                        act = |{ ls_b-name } { ls_b-x } { ls_b-y } { ls_b-w } { ls_b-h } { ls_b-align }| ).
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = ls_b-fixed ).
    " a line of no height across the margins, below b
    temp55 = boolc( ls_rule-y > ls_b-y + ls_b-h AND ls_rule-y < ls_b-y + ls_b-h + 5 ).
    cl_abap_unit_assert=>assert_true( temp55 ).
    cl_abap_unit_assert=>assert_equals( exp = `rule 20.00 170.00 0.00`
                                        act = |{ ls_rule-name } { ls_rule-x } { ls_rule-w } { ls_rule-h }| ).
    " what had a position keeps it
    cl_abap_unit_assert=>assert_equals( exp = `box 5.00 6.00 7.00 8.00`
                                        act = |{ ls_box-name } { ls_box-x } { ls_box-y } { ls_box-w } { ls_box-h }| ).
    " c is the first line of page 2
    cl_abap_unit_assert=>assert_equals( exp = `c 20.00 20.00`
                                        act = |{ ls_c-name } { ls_c-x } { ls_c-y }| ).
  ENDMETHOD.

  METHOD to_absolute_with_data.
    " a table is as high as its rows with the data, the text below follows
    DATA temp206 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp207 LIKE LINE OF temp206.
    DATA temp38 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp39 LIKE LINE OF temp38.
    DATA ls_one TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA ls_more LIKE ms_data.
    DATA ls_two TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA ls_table TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp40> LIKE LINE OF ls_one-t_element.
    DATA temp41 LIKE sy-tabix.
    DATA ls_below TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp42> LIKE LINE OF ls_one-t_element.
    DATA temp43 LIKE sy-tabix.
    DATA temp56 TYPE xsdboolean.
    FIELD-SYMBOLS <temp208> LIKE LINE OF ls_two-t_element.
    DATA temp209 LIKE sy-tabix.
    DATA temp57 TYPE xsdboolean.
    CLEAR temp206.
    CLEAR temp207.
    temp207-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp207-name = `items`.
    temp207-source = `t_items`.
    CLEAR temp38.
    temp39-name = `pos`.
    temp39-title = `Pos`.
    temp39-width = 20.
    temp39-align = `R`.
    INSERT temp39 INTO TABLE temp38.
    temp39-name = `text`.
    temp39-title = `Item`.
    temp39-width = 0.
    temp39-align = `L`.
    INSERT temp39 INTO TABLE temp38.
    temp207-t_column = temp38.
    INSERT temp207 INTO TABLE temp206.
    CLEAR temp207.
    temp207-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp207-name = `below`.
    temp207-text = `Total {NUMBER}`.
    INSERT temp207 INTO TABLE temp206.
    ms_form-t_element = temp206.

    ls_one = zabapdoc_cl_adoc_pdf_form=>to_absolute( val  = ms_form
                                                       data = ms_data ).
    ls_more = ms_data.
    INSERT LINES OF ms_data-t_items INTO TABLE ls_more-t_items.
    ls_two = zabapdoc_cl_adoc_pdf_form=>to_absolute( val  = ms_form
                                                       data = ls_more ).

    temp41 = sy-tabix.
    READ TABLE ls_one-t_element INDEX 1 ASSIGNING <temp40>.
    sy-tabix = temp41.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_table = <temp40>.
    temp43 = sy-tabix.
    READ TABLE ls_one-t_element INDEX 2 ASSIGNING <temp42>.
    sy-tabix = temp43.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_below = <temp42>.
    cl_abap_unit_assert=>assert_equals( exp = `items T_ITEMS`
                                        act = |{ ls_table-name } { to_upper( ls_table-source ) }| ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_table-t_column ) ).
    temp56 = boolc( ls_table-h > 0 ).
    cl_abap_unit_assert=>assert_true( temp56 ).
    cl_abap_unit_assert=>assert_equals( exp = ls_table-y + ls_table-h
                                        act = ls_below-y ).
    " twice the rows: a higher table
    temp209 = sy-tabix.
    READ TABLE ls_two-t_element INDEX 1 ASSIGNING <temp208>.
    sy-tabix = temp209.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp57 = boolc( <temp208>-h > ls_table-h ).
    cl_abap_unit_assert=>assert_true( temp57 ).
  ENDMETHOD.

  METHOD to_absolute_unchanged.
    DATA temp210 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp211 LIKE LINE OF temp210.
    ms_form-absolute = abap_true.
    CLEAR temp210.
    temp211-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp211-x = 10.
    temp211-y = 30.
    temp211-text = `Here`.
    INSERT temp211 INTO TABLE temp210.
    ms_form-t_element = temp210.
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabapdoc_cl_adoc_pdf_form=>to_absolute( ms_form ) ).
  ENDMETHOD.

  METHOD barcode_fixed.
    " the bars of the resolved text, 40 mm wide, and the text below them
    DATA temp212 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp213 LIKE LINE OF temp212.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA temp58 TYPE xsdboolean.
    CLEAR temp212.
    temp213-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp213-fixed = abap_true.
    temp213-x = 20.
    temp213-y = 30.
    temp213-w = 40.
    temp213-h = 20.
    temp213-size = 8.
    temp213-text = `{NUMBER}`.
    INSERT temp213 INTO TABLE temp212.
    ms_form-t_element = temp212.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    lv_content = lo_pdf->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 16
                                        act = count( val = lv_content
                                                     sub = ` re f` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `4711` ) ).
    " the first bar at the left edge: two of 57 modules of 40 mm
    temp58 = boolc( lv_content CS `56.693 ` ).
    cl_abap_unit_assert=>assert_true( temp58 ).
  ENDMETHOD.

  METHOD barcode_ean13_readable.
    " twelve digits: the bars carry the check digit, and so does the text
    DATA temp214 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp215 LIKE LINE OF temp214.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    CLEAR temp214.
    temp215-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp215-symbology = `EAN13`.
    temp215-fixed = abap_true.
    temp215-x = 20.
    temp215-y = 30.
    temp215-w = 40.
    temp215-h = 20.
    temp215-size = 8.
    temp215-text = `400638133393`.
    INSERT temp215 INTO TABLE temp214.
    ms_form-t_element = temp214.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `4006381333931` ) ).
  ENDMETHOD.

  METHOD barcode_in_the_flow.
    " 0.33 mm a module without a width, 15 mm high without a height: the
    " text behind it starts 15 mm lower
    DATA temp216 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp217 LIKE LINE OF temp216.
    DATA ls_absolute TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA ls_bar TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp44> LIKE LINE OF ls_absolute-t_element.
    DATA temp45 LIKE sy-tabix.
    FIELD-SYMBOLS <temp218> LIKE LINE OF ls_absolute-t_element.
    DATA temp219 LIKE sy-tabix.
    CLEAR temp216.
    CLEAR temp217.
    temp217-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp217-text = `4711`.
    INSERT temp217 INTO TABLE temp216.
    CLEAR temp217.
    temp217-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp217-name = `after`.
    temp217-text = `after`.
    INSERT temp217 INTO TABLE temp216.
    ms_form-t_element = temp216.
    ls_absolute = zabapdoc_cl_adoc_pdf_form=>to_absolute( ms_form ).
    temp45 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 1 ASSIGNING <temp44>.
    sy-tabix = temp45.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_bar = <temp44>.
    cl_abap_unit_assert=>assert_equals( exp = `20.00 20.00 18.81 15.00`
                                        act = |{ ls_bar-x } { ls_bar-y } { ls_bar-w } { ls_bar-h }| ).
    temp219 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 2 ASSIGNING <temp218>.
    sy-tabix = temp219.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `35.00`
                                        act = |{ <temp218>-y }| ).
    cl_abap_unit_assert=>assert_equals(
        exp = 16
        act = count( val = zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 )->content( )
                     sub = ` re f` ) ).
  ENDMETHOD.

  METHOD barcode_absolute.
    DATA temp220 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp221 LIKE LINE OF temp220.
    DATA lv_content TYPE string.
    DATA temp59 TYPE xsdboolean.
    ms_form-absolute = abap_true.
    CLEAR temp220.
    temp221-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp221-x = 100.
    temp221-y = 50.
    temp221-h = 10.
    temp221-text = `(00)340123450000000018`.
    INSERT temp221 INTO TABLE temp220.
    ms_form-t_element = temp220.
    lv_content = zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 )->content( ).
    temp59 = boolc( count( val = lv_content
sub = ` re f` ) > 20 ).
    cl_abap_unit_assert=>assert_true( temp59 ).
  ENDMETHOD.

  METHOD barcode_column.
    " a column of the table as Code 128: bars in every row, no text
    DATA temp222 TYPE ltcl_form=>ty_s_data-t_items.
    DATA temp223 LIKE LINE OF temp222.
    DATA temp224 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp225 LIKE LINE OF temp224.
    DATA temp46 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp47 LIKE LINE OF temp46.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA lv_bars TYPE i.
    DATA temp60 TYPE xsdboolean.
    FIELD-SYMBOLS <temp226> LIKE LINE OF ms_form-t_element.
    DATA temp227 LIKE sy-tabix.
    FIELD-SYMBOLS <temp48> LIKE LINE OF <temp226>-t_column.
    DATA temp49 LIKE sy-tabix.
    DATA ls_form TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp228> LIKE LINE OF ls_form-t_element.
    DATA temp229 LIKE sy-tabix.
    FIELD-SYMBOLS <temp50> LIKE LINE OF <temp228>-t_column.
    DATA temp51 LIKE sy-tabix.
    FIELD-SYMBOLS <temp230> LIKE LINE OF ls_form-t_element.
    DATA temp231 LIKE sy-tabix.
    FIELD-SYMBOLS <temp52> LIKE LINE OF <temp230>-t_column.
    DATA temp53 LIKE sy-tabix.
    CLEAR temp222.
    temp223-pos = 1.
    temp223-text = `LOT42`.
    INSERT temp223 INTO TABLE temp222.
    temp223-pos = 2.
    temp223-text = `LOT43`.
    INSERT temp223 INTO TABLE temp222.
    ms_data-t_items = temp222.
    CLEAR temp224.
    temp225-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp225-source = `T_ITEMS`.
    CLEAR temp46.
    CLEAR temp47.
    temp47-name = `POS`.
    temp47-title = `Pos`.
    temp47-width = 20.
    INSERT temp47 INTO TABLE temp46.
    CLEAR temp47.
    temp47-name = `TEXT`.
    temp47-title = `Lot`.
    temp47-symbology = `CODE128`.
    temp47-height = 8.
    INSERT temp47 INTO TABLE temp46.
    temp225-t_column = temp46.
    INSERT temp225 INTO TABLE temp224.
    ms_form-t_element = temp224.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    lv_content = lo_pdf->page( 1 )->content( ).
    lv_bars = 1 + count( val = zabapdoc_cl_adoc_pdf_barcode=>code128( `LOT42` )
                               sub = `01` ).
    cl_abap_unit_assert=>assert_equals( exp = 2 * lv_bars
                                        act = count( val = lv_content
                                                     sub = ` re f` ) ).
    temp60 = boolc( lv_content CS lo_pdf->font( )->encode( `LOT42` ) ).
    cl_abap_unit_assert=>assert_false( temp60 ).

    " without data the rows are the placeholders, as texts - also those an
    " EAN-13 could not encode
    temp227 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp226>.
    sy-tabix = temp227.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp49 = sy-tabix.
    READ TABLE <temp226>-t_column INDEX 2 ASSIGNING <temp48>.
    sy-tabix = temp49.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp48>-symbology = `EAN13`.
    lv_content = zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = count( val = lv_content
                                                     sub = ` re f` ) ).

    " the text of the form keeps the column's barcode
    ls_form = zabapdoc_cl_adoc_pdf_form=>parse( zabapdoc_cl_adoc_pdf_form=>stringify( ms_form ) ).
    temp229 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp228>.
    sy-tabix = temp229.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp51 = sy-tabix.
    READ TABLE <temp228>-t_column INDEX 2 ASSIGNING <temp50>.
    sy-tabix = temp51.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `EAN13`
                                        act = <temp50>-symbology ).
    temp231 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp230>.
    sy-tabix = temp231.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp53 = sy-tabix.
    READ TABLE <temp230>-t_column INDEX 2 ASSIGNING <temp52>.
    sy-tabix = temp53.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `8.00`
                                        act = |{ <temp52>-height }| ).
  ENDMETHOD.

  METHOD barcode_readable_gs1.
    DATA temp232 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp233 LIKE LINE OF temp232.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA temp61 TYPE xsdboolean.
    " below the bars the SSCC reads with the check digit the bars encode
    ms_form-absolute = abap_true.
    CLEAR temp232.
    temp233-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp233-x = 100.
    temp233-y = 50.
    temp233-h = 20.
    temp233-size = 8.
    temp233-text = `(00)34012345000000001`.
    INSERT temp233 INTO TABLE temp232.
    ms_form-t_element = temp232.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    lv_content = lo_pdf->page( 1 )->content( ).
    temp61 = boolc( lv_content CS lo_pdf->font( )->encode( `(00)340123450000000017` ) ).
    cl_abap_unit_assert=>assert_true( temp61 ).
  ENDMETHOD.

  METHOD placeholders_of_a_text.
    DATA lt_name TYPE string_table.
    FIELD-SYMBOLS <temp234> LIKE LINE OF lt_name.
    DATA temp235 LIKE sy-tabix.
    FIELD-SYMBOLS <temp236> LIKE LINE OF lt_name.
    DATA temp237 LIKE sy-tabix.
    DATA temp238 TYPE string_table.
    lt_name = zabapdoc_cl_adoc_pdf_form=>placeholders( `{name}, { Head-City }: {NAME} {} {open` ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_name ) ).
    temp235 = sy-tabix.
    READ TABLE lt_name INDEX 1 ASSIGNING <temp234>.
    sy-tabix = temp235.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `NAME` act = <temp234> ).
    temp237 = sy-tabix.
    READ TABLE lt_name INDEX 2 ASSIGNING <temp236>.
    sy-tabix = temp237.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `HEAD-CITY` act = <temp236> ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_form=>placeholders( `no name` ) ).
    " the name of a placeholder with a format, without the format
    CLEAR temp238.
    INSERT `BSTDK` INTO TABLE temp238.
    INSERT `NETWR` INTO TABLE temp238.
    cl_abap_unit_assert=>assert_equals( exp = temp238
                                        act = zabapdoc_cl_adoc_pdf_form=>placeholders( `{BSTDK:date} {netwr:amount:WAERS}` ) ).
  ENDMETHOD.

  METHOD sample_by_type.
    TYPES:
      BEGIN OF ty_s_inner,
        text TYPE string,
      END OF ty_s_inner.
    TYPES:
      BEGIN OF ty_s_row,
        key  TYPE i,
        text TYPE c LENGTH 10,
      END OF ty_s_row.
    TYPES:
      BEGIN OF ty_s_sample,
        name     TYPE string,
        code     TYPE c LENGTH 3,
        number   TYPE n LENGTH 4,
        day      TYPE d,
        time     TYPE t,
        count    TYPE i,
        amount   TYPE p LENGTH 8 DECIMALS 2,
        digit    TYPE p LENGTH 1 DECIMALS 0,
        bytes    TYPE xstring,
        inner    TYPE ty_s_inner,
        t_text   TYPE string_table,
        t_sorted TYPE SORTED TABLE OF ty_s_row WITH UNIQUE KEY key,
      END OF ty_s_sample.
    DATA ls_sample TYPE ty_s_sample.
    DATA temp240 TYPE string_table.
    FIELD-SYMBOLS <temp242> LIKE LINE OF ls_sample-t_sorted.
    DATA temp243 LIKE sy-tabix.

    zabapdoc_cl_adoc_pdf_form=>sample( CHANGING data = ls_sample ).
    cl_abap_unit_assert=>assert_equals( exp = `NAME` act = ls_sample-name ).
    " a short field takes what fits of its name
    cl_abap_unit_assert=>assert_equals( exp = `COD` act = ls_sample-code ).
    cl_abap_unit_assert=>assert_equals( exp = `0001` act = ls_sample-number ).
    cl_abap_unit_assert=>assert_equals( exp = `20260131` act = ls_sample-day ).
    cl_abap_unit_assert=>assert_equals( exp = `120000` act = ls_sample-time ).
    cl_abap_unit_assert=>assert_equals( exp = 10 act = ls_sample-count ).
    cl_abap_unit_assert=>assert_equals( exp = `12.50` act = |{ ls_sample-amount }| ).
    " 12.5 does not fit one digit: the field stays empty rather than wrong
    cl_abap_unit_assert=>assert_initial( ls_sample-digit ).
    cl_abap_unit_assert=>assert_initial( ls_sample-bytes ).
    cl_abap_unit_assert=>assert_equals( exp = `TEXT` act = ls_sample-inner-text ).
    " a table: three rows, each field with the number of its row
    CLEAR temp240.
    INSERT `T_TEXT 1` INTO TABLE temp240.
    INSERT `T_TEXT 2` INTO TABLE temp240.
    INSERT `T_TEXT 3` INTO TABLE temp240.
    cl_abap_unit_assert=>assert_equals( exp = temp240
                                        act = ls_sample-t_text ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( ls_sample-t_sorted ) ).
    temp243 = sy-tabix.
    READ TABLE ls_sample-t_sorted WITH KEY key = 20 ASSIGNING <temp242>.
    sy-tabix = temp243.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `TEXT 2` act = <temp242>-text ).
  ENDMETHOD.

  METHOD sample_keeps_what_is_set.
    " an object: its public attributes, and only the ones that are initial
    DATA lo_data TYPE REF TO lcl_data.
    CREATE OBJECT lo_data TYPE lcl_data.
    zabapdoc_cl_adoc_pdf_form=>sample( CHANGING data = lo_data ).
    cl_abap_unit_assert=>assert_equals( exp = `visible` act = lo_data->shown ).
    cl_abap_unit_assert=>assert_equals( exp = `Bonn` act = lo_data->head-city ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( lo_data->t_rows ) ).
    cl_abap_unit_assert=>assert_not_bound( lo_data->other ).
    cl_abap_unit_assert=>assert_equals( exp = `{HIDDEN}`
                                        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{HIDDEN}`
                                                                              data = lo_data ) ).
  ENDMETHOD.

  METHOD text_of_a_form.
    DATA temp244 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp245 LIKE LINE OF temp244.
    DATA temp54 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp55 LIKE LINE OF temp54.
    DATA lv_text TYPE string.
    DATA temp62 TYPE xsdboolean.
    " a form comes back from its text as it went in - with everything a
    " text can hold that XML or an ABAP literal has a meaning for
    ms_form-name = `NOTE`.
    ms_form-absolute = abap_true.
    ms_form-margin_left = `12.5`.
    CLEAR temp244.
    CLEAR temp245.
    temp245-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp245-name = `Odd`.
    temp245-x = 20.
    temp245-y = `95.25`.
    temp245-size = 16.
    temp245-text = |a < b & c > d, <FILL/> "quoted" `tick` 'single' \{X\}\nsecond line\r\n\ttab, &#10; end|.
    INSERT temp245 INTO TABLE temp244.
    CLEAR temp245.
    temp245-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp245-source = `T_ITEMS`.
    temp245-every_page = abap_true.
    CLEAR temp54.
    CLEAR temp55.
    temp55-name = `POS`.
    temp55-title = `Pos`.
    temp55-width = 20.
    temp55-align = `R`.
    INSERT temp55 INTO TABLE temp54.
    CLEAR temp55.
    temp55-name = `TEXT`.
    INSERT temp55 INTO TABLE temp54.
    temp245-t_column = temp54.
    INSERT temp245 INTO TABLE temp244.
    CLEAR temp245.
    temp245-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp245-image = image_rgb( ).
    INSERT temp245 INTO TABLE temp244.
    CLEAR temp245.
    temp245-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    INSERT temp245 INTO TABLE temp244.
    ms_form-t_element = temp244.
    lv_text = zabapdoc_cl_adoc_pdf_form=>stringify( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabapdoc_cl_adoc_pdf_form=>parse( lv_text ) ).
    " one line of printable characters: it is kept in ABAP literals
    temp62 = boolc( lv_text CA |\n\r\t| ).
    cl_abap_unit_assert=>assert_false( temp62 ).
  ENDMETHOD.

  METHOD text_without_initial.
    " what is initial is not written: the text is kept in a source code
    DATA temp246 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp247 LIKE LINE OF temp246.
    DATA lv_text TYPE string.
    DATA temp63 TYPE xsdboolean.
    DATA temp64 TYPE xsdboolean.
    DATA temp65 TYPE xsdboolean.
    DATA temp66 TYPE xsdboolean.
    DATA temp67 TYPE xsdboolean.
    DATA temp68 TYPE xsdboolean.
    CLEAR temp246.
    temp247-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp247-text = `Hello`.
    INSERT temp247 INTO TABLE temp246.
    ms_form-t_element = temp246.
    lv_text = zabapdoc_cl_adoc_pdf_form=>stringify( ms_form ).
    temp63 = boolc( lv_text CS `<TEXT>Hello</TEXT>` ).
    cl_abap_unit_assert=>assert_true( temp63 ).
    temp64 = boolc( lv_text CS `<FORMAT>A4</FORMAT>` ).
    cl_abap_unit_assert=>assert_true( temp64 ).
    temp65 = boolc( lv_text CS `<FILL` ).
    cl_abap_unit_assert=>assert_false( temp65 ).
    temp66 = boolc( lv_text CS `<T_COLUMN` ).
    cl_abap_unit_assert=>assert_false( temp66 ).
    temp67 = boolc( lv_text CS `<HEADER` ).
    cl_abap_unit_assert=>assert_false( temp67 ).
    temp68 = boolc( lv_text CS `/>` ).
    cl_abap_unit_assert=>assert_false( temp68 ).
    " the whole text: the page, and the one thing the element has
    cl_abap_unit_assert=>assert_equals(
        exp = `<form version="1"><FORMAT>A4</FORMAT><ORIENTATION>P</ORIENTATION>` &&
              `<MARGIN_LEFT>20.00</MARGIN_LEFT><MARGIN_TOP>20.00</MARGIN_TOP>` &&
              `<MARGIN_RIGHT>20.00</MARGIN_RIGHT><MARGIN_BOTTOM>20.00</MARGIN_BOTTOM>` &&
              `<T_ELEMENT><item><TYPE>TEXT</TYPE><TEXT>Hello</TEXT></item></T_ELEMENT></form>`
        act = lv_text ).
  ENDMETHOD.

  METHOD text_read_tolerantly.
    " written by hand, or by another release: line breaks between the
    " elements, an empty element, a component and a whole table the form
    " does not have, a row without anything
    DATA lv_text TYPE string.
    DATA ls_form TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp248> LIKE LINE OF ls_form-t_element.
    DATA temp249 LIKE sy-tabix.
    FIELD-SYMBOLS <temp250> LIKE LINE OF ls_form-t_element.
    DATA temp251 LIKE sy-tabix.
    FIELD-SYMBOLS <temp252> LIKE LINE OF ls_form-t_element.
    DATA temp253 LIKE sy-tabix.
    DATA temp69 TYPE xsdboolean.
    lv_text = |<form version="9">\n  <FORMAT>A5</FORMAT>\n  <HEADER/>\n  <LATER>new</LATER>\n| &&
                    |  <T_LATER><item><A>1</A><T_B><item>2</item></T_B></item></T_LATER>\n| &&
                    |  <MARGIN_TOP>-7.5</MARGIN_TOP>\n| &&
                    |  <T_ELEMENT>\n    <item><TYPE>TEXT</TYPE><TEXT>a &lt; b &amp;amp; c</TEXT><X>12</X></item>\n| &&
                    |    <item/>\n    <item></item>\n  </T_ELEMENT>\n</form>\n|.
    ls_form = zabapdoc_cl_adoc_pdf_form=>parse( lv_text ).
    cl_abap_unit_assert=>assert_equals( exp = `A5` act = ls_form-format ).
    cl_abap_unit_assert=>assert_initial( ls_form-header ).
    cl_abap_unit_assert=>assert_equals( exp = `-7.50` act = |{ ls_form-margin_top }| ).
    " what the text does not name is initial - not the 20 mm of a new form
    cl_abap_unit_assert=>assert_initial( ls_form-margin_left ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( ls_form-t_element ) ).
    temp249 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp248>.
    sy-tabix = temp249.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `a < b &amp; c` act = <temp248>-text ).
    temp251 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp250>.
    sy-tabix = temp251.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 12 act = <temp250>-x ).
    temp253 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 3 ASSIGNING <temp252>.
    sy-tabix = temp253.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp252> ).
    " a negative number is written with its sign in front, and read again
    temp69 = boolc( zabapdoc_cl_adoc_pdf_form=>stringify( ls_form ) CS `<MARGIN_TOP>-7.50</MARGIN_TOP>` ).
    cl_abap_unit_assert=>assert_true(
        temp69 ).
  ENDMETHOD.

  METHOD text_that_is_none.
    DATA temp254 TYPE string_table.
    DATA lt_text LIKE temp254.
    DATA lv_text LIKE LINE OF lt_text.
    " no text is a form to start on
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>new_form( )
                                        act = zabapdoc_cl_adoc_pdf_form=>parse( `` ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>new_form( )
                                        act = zabapdoc_cl_adoc_pdf_form=>parse( `   ` ) ).
    " no XML, another document, one that ends too early, a tag left open,
    " a text where a number belongs
    CLEAR temp254.
    INSERT `this is no form` INTO TABLE temp254.
    INSERT `<asx:abap><FORMAT>A4</FORMAT></asx:abap>` INTO TABLE temp254.
    INSERT `<form><FORMAT>A4` INTO TABLE temp254.
    INSERT `<form><FORMAT>A4</FORMAT` INTO TABLE temp254.
    INSERT `<form><T_ELEMENT><item><TYPE>TEXT</TYPE>` INTO TABLE temp254.
    INSERT `<form><MARGIN_LEFT>wide</MARGIN_LEFT></form>` INTO TABLE temp254.
    lt_text = temp254.
    LOOP AT lt_text INTO lv_text.
      TRY.
          zabapdoc_cl_adoc_pdf_form=>parse( lv_text ).
          cl_abap_unit_assert=>fail( lv_text ).
        CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.

  METHOD form_of_a_data_class.
    " the demo carries a form: a delivery note with a table of five columns
    DATA lo_name TYPE REF TO zabapdoc_cl_adoc_pdf_demo.
    DATA lo_demo TYPE REF TO zabapdoc_cl_adoc_pdf_demo.
    DATA ls_form TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA ls_table TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp56> LIKE LINE OF ls_form-t_element.
    DATA temp57 LIKE sy-tabix.
    DATA li_none TYPE REF TO zabapdoc_if_adoc_pdf_data.
    CREATE OBJECT lo_demo TYPE zabapdoc_cl_adoc_pdf_demo.
    ls_form = zabapdoc_cl_adoc_pdf_form=>form_of( lo_demo ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_context=>rtti_get_ref_type_name( lo_name )
                                        act = ls_form-data_class ).
    cl_abap_unit_assert=>assert_equals( exp = `A4` act = ls_form-format ).
    cl_abap_unit_assert=>assert_equals( exp = 11 act = lines( ls_form-t_element ) ).
    temp57 = sy-tabix.
    READ TABLE ls_form-t_element WITH KEY type = zabapdoc_cl_adoc_pdf_form=>cs_type-table ASSIGNING <temp56>.
    sy-tabix = temp57.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_table = <temp56>.
    cl_abap_unit_assert=>assert_equals( exp = `T_ITEMS` act = ls_table-source ).
    cl_abap_unit_assert=>assert_equals( exp = 5 act = lines( ls_table-t_column ) ).
    " what the class returns is what stringify( ) writes of it
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>parse( lo_demo->zabapdoc_if_adoc_pdf_data~get( ) )
                                        act = zabapdoc_cl_adoc_pdf_form=>parse(
                                                  zabapdoc_cl_adoc_pdf_form=>stringify(
                                                      zabapdoc_cl_adoc_pdf_form=>parse(
                                                          lo_demo->zabapdoc_if_adoc_pdf_data~get( ) ) ) ) ).

    TRY.
        zabapdoc_cl_adoc_pdf_form=>form_of( li_none ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD print_a_data_class.
    " one object is the whole form: its attributes and its layout
    DATA lo_demo TYPE REF TO zabapdoc_cl_adoc_pdf_demo.
    DATA lv_file TYPE xstring.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    CREATE OBJECT lo_demo TYPE zabapdoc_cl_adoc_pdf_demo.
    lo_demo->vbeln = `80004711`.
    lv_file = zabapdoc_cl_adoc_pdf_form=>print( lo_demo ).
    cl_abap_unit_assert=>assert_equals( exp = `255044462D` act = |{ lv_file(5) }| ).
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = zabapdoc_cl_adoc_pdf_form=>form_of( lo_demo )
                                                 data = lo_demo ).
    " the header line of the page and the headline
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `Delivery note 80004711` ) ).
  ENDMETHOD.

  METHOD font_format_4.

    DATA lv_hex TYPE string.

    lv_hex = `00010000000A0080000300204F532F32652660B7000000AC00000060636D6170000C00740000010C0000002C676C79660A09` &&
             `0940000001380000004468656164620C43A10000017C00000036686865610610028E000001B400000024686D747807080096` &&
             `000001D80000000C6C6F636100110022000001E4000000086D61787000050005000001EC000000206E616D65062715D20000` &&
             `020C0000006E706F7374FF9F00320000027C0000002000020258019000050000028A02BC0000008C028A02BC000001E00032` &&
             `00FA00000000000000000000000000000001000000000000000000000000544553540040004100420320FF38005A032000C8` &&
             `000000010000000001F402BC00000020000100000001000300010000000C00040020000000040002000000020042FFFF0000` &&
             `0041FFFFFFC0000100000000000100320000022602BC00030000010101010032000001F40000000002BC0000FD4400010032` &&
             `0000028A02BC00030000010101010032000002580000000002BC0000FD440001000000010000DD210C395F0F3CF5000B03E8` &&
             `000000000000000000000000000000000032000002BC02BC000000080002000000000000000100000320FF38000003200032` &&
             `003202BC00010000000000000000000000000000000301F400320258003202BC003200000000001100220001000000030004` &&
             `0001000000000001000000000000000000000000000000000000000400360003000104090001000800000003000104090002` &&
             `000E000800030001040900040012001600030001040900060010002800540065007300740052006500670075006C00610072` &&
             `005400650073007400200046006F006E007400540065007300740046006F006E007400000003000000000000FF9C00320000` &&
             `000000000000000000000000000000000000`.
    result = lv_hex.

  ENDMETHOD.

  METHOD pdfua_needs.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_pdf_error.
        DATA temp70 TYPE xsdboolean.
    DATA lv_file TYPE xstring.
    DATA lv_hex TYPE string.
    DATA temp71 TYPE xsdboolean.
    DATA temp72 TYPE xsdboolean.
    " a title and a language, and the one font that is embedded
    ms_form-pdfua = abap_true.
    ms_form-fallback_font = font_format_4( ).
    ms_form-language = `en`.
    TRY.
        zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
        cl_abap_unit_assert=>fail( `no title` ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
    ms_form-title = `AB`.
    CLEAR ms_form-language.
    TRY.
        zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
        cl_abap_unit_assert=>fail( `no language` ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
    ms_form-language = `en`.
    CLEAR ms_form-fallback_font.
    TRY.
        zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
        cl_abap_unit_assert=>fail( `no font` ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx_error.
        temp70 = boolc( lx_error->get_text( ) CS `PDF/UA: the form needs a fallback_font` ).
        cl_abap_unit_assert=>assert_true( temp70 ).
    ENDTRY.
    " a language alone is the language of the file
    CLEAR ms_form-pdfua.
    lv_file = zabapdoc_cl_adoc_pdf_form=>render( ms_form ).
    lv_hex = lv_file.
    temp71 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/Lang <656E>` ) ).
    cl_abap_unit_assert=>assert_true( temp71 ).
    temp72 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/StructTreeRoot` ) ).
    cl_abap_unit_assert=>assert_false( temp72 ).
  ENDMETHOD.

  METHOD pdfua_structure.
    DATA temp256 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp257 LIKE LINE OF temp256.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_struct TYPE REF TO zabapdoc_cl_adoc_pdf_struct.
    DATA temp258 TYPE string_table.
    DATA lt_tag LIKE temp258.
    DATA lv_tag LIKE LINE OF lt_tag.
    DATA lv_content TYPE string.
    DATA temp73 TYPE xsdboolean.
    DATA temp74 TYPE xsdboolean.
    DATA lv_hex TYPE string.
    DATA temp75 TYPE xsdboolean.
    DATA temp76 TYPE xsdboolean.
    " a heading where the text has a bookmark, paragraphs, and what stands
    " at a fixed place before the flow; what is on every page is not read
    ms_form-pdfua = abap_true.
    ms_form-title = `AB`.
    ms_form-language = `en`.
    ms_form-fallback_font = font_format_4( ).
    ms_form-footer = `B`.
    CLEAR temp256.
    CLEAR temp257.
    temp257-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp257-text = `A`.
    temp257-bookmark = 2.
    INSERT temp257 INTO TABLE temp256.
    CLEAR temp257.
    temp257-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp257-text = `B`.
    INSERT temp257 INTO TABLE temp256.
    CLEAR temp257.
    temp257-type = zabapdoc_cl_adoc_pdf_form=>cs_type-line.
    INSERT temp257 INTO TABLE temp256.
    CLEAR temp257.
    temp257-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp257-fixed = abap_true.
    temp257-x = 100.
    temp257-y = 10.
    temp257-text = `AB`.
    INSERT temp257 INTO TABLE temp256.
    CLEAR temp257.
    temp257-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp257-fixed = abap_true.
    temp257-every_page = abap_true.
    temp257-x = 100.
    temp257-y = 280.
    temp257-text = `BA`.
    INSERT temp257 INTO TABLE temp256.
    CLEAR temp257.
    temp257-type = zabapdoc_cl_adoc_pdf_form=>cs_type-rect.
    temp257-fixed = abap_true.
    temp257-x = 10.
    temp257-y = 10.
    temp257-w = 10.
    temp257-h = 10.
    INSERT temp257 INTO TABLE temp256.
    ms_form-t_element = temp256.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    lo_struct = lo_pdf->structure( ).
    CLEAR temp258.
    INSERT `Document` INTO TABLE temp258.
    INSERT `Div` INTO TABLE temp258.
    INSERT `H2` INTO TABLE temp258.
    INSERT `P` INTO TABLE temp258.
    INSERT `P` INTO TABLE temp258.
    lt_tag = temp258.
    LOOP AT lt_tag INTO lv_tag.
      cl_abap_unit_assert=>assert_equals( exp = lv_tag
                                          act = lo_struct->tag( sy-tabix )
                                          msg = |element { sy-tabix }| ).
    ENDLOOP.
    cl_abap_unit_assert=>assert_initial( lo_struct->tag( 6 ) ).
    lv_content = lo_pdf->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = count( val = lv_content
                                                     sub = ` BDC` ) ).
    temp73 = boolc( lv_content CS `/H2 << /MCID 0 >> BDC` ).
    cl_abap_unit_assert=>assert_true( temp73 ).
    temp74 = boolc( lv_content CS `/P << /MCID 2 >> BDC` ).
    cl_abap_unit_assert=>assert_true( temp74 ).

    " the file: the fixed text is below the Div, which is read first
    lv_hex = lo_pdf->render( ).
    temp75 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `<pdfuaid:part>1</pdfuaid:part>` ) ).
    cl_abap_unit_assert=>assert_true( temp75 ).
    temp76 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/Type /StructElem /S /Div /P ` ) ).
    cl_abap_unit_assert=>assert_true( temp76 ).
  ENDMETHOD.

  METHOD pdfua_absolute.
    DATA lv_long TYPE string.
    DATA temp260 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp261 LIKE LINE OF temp260.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_struct TYPE REF TO zabapdoc_cl_adoc_pdf_struct.
    DATA temp77 TYPE xsdboolean.
    DATA temp78 TYPE xsdboolean.
    " an absolute form is read from the top down; a text that grows over
    " the page is one paragraph on both
    ms_form-pdfua = abap_true.
    ms_form-title = `AB`.
    ms_form-language = `en`.
    ms_form-fallback_font = font_format_4( ).
    ms_form-absolute = abap_true.
    lv_long = ``.
    DO 80 TIMES.
      lv_long = |{ lv_long }AB\n|.
    ENDDO.
    CLEAR temp260.
    CLEAR temp261.
    temp261-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp261-x = 20.
    temp261-y = 40.
    temp261-w = 100.
    temp261-h = 10.
    temp261-text = lv_long.
    INSERT temp261 INTO TABLE temp260.
    CLEAR temp261.
    temp261-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp261-x = 20.
    temp261-y = 20.
    temp261-text = `A`.
    temp261-bookmark = 1.
    INSERT temp261 INTO TABLE temp260.
    ms_form-t_element = temp260.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_pdf->page_count( ) ).
    lo_struct = lo_pdf->structure( ).
    cl_abap_unit_assert=>assert_equals( exp = `H1` act = lo_struct->tag( 2 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `P` act = lo_struct->tag( 3 ) ).
    cl_abap_unit_assert=>assert_initial( lo_struct->tag( 4 ) ).
    temp77 = boolc( lo_pdf->page( 1 )->content( ) CS `/P << /MCID 1 >> BDC` ).
    cl_abap_unit_assert=>assert_true( temp77 ).
    temp78 = boolc( lo_pdf->page( 2 )->content( ) CS `/P << /MCID 0 >> BDC` ).
    cl_abap_unit_assert=>assert_true( temp78 ).
  ENDMETHOD.

  METHOD pdfua_figures.
    DATA temp262 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp263 LIKE LINE OF temp262.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_struct TYPE REF TO zabapdoc_cl_adoc_pdf_struct.
    DATA lv_hex TYPE string.
    DATA temp58 TYPE string_table.
    DATA temp264 LIKE temp58.
    DATA lv_alt LIKE LINE OF temp264.
      DATA temp79 TYPE xsdboolean.
    " an image is a figure when the form says what it shows, a barcode
    " always: it is read as what it encodes, or as the form says
    ms_form-pdfua = abap_true.
    ms_form-title = `AB`.
    ms_form-language = `en`.
    ms_form-fallback_font = font_format_4( ).
    CLEAR temp262.
    CLEAR temp263.
    temp263-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp263-image = image_rgb( ).
    temp263-alt = `The logo`.
    INSERT temp263 INTO TABLE temp262.
    CLEAR temp263.
    temp263-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp263-image = image_rgb( ).
    INSERT temp263 INTO TABLE temp262.
    CLEAR temp263.
    temp263-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp263-text = `4711`.
    INSERT temp263 INTO TABLE temp262.
    CLEAR temp263.
    temp263-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp263-fixed = abap_true.
    temp263-x = 100.
    temp263-y = 100.
    temp263-text = `4711`.
    temp263-alt = `Order number`.
    INSERT temp263 INTO TABLE temp262.
    ms_form-t_element = temp262.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    lo_struct = lo_pdf->structure( ).
    " the Div of the fixed barcode, the image, the barcode of the flow, the fixed one
    cl_abap_unit_assert=>assert_equals( exp = `Div` act = lo_struct->tag( 2 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Figure` act = lo_struct->tag( 3 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Figure` act = lo_struct->tag( 4 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Figure` act = lo_struct->tag( 5 ) ).
    cl_abap_unit_assert=>assert_initial( lo_struct->tag( 6 ) ).
    lv_hex = lo_pdf->render( ).
    CLEAR temp58.
    INSERT `The logo` INTO TABLE temp58.
    INSERT `Barcode 4711` INTO TABLE temp58.
    INSERT `Order number` INTO TABLE temp58.
    temp264 = temp58.
    LOOP AT temp264 INTO lv_alt.
      temp79 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( |/Alt <{ zabapdoc_cl_adoc_pdf_writer=>hex_utf16( lv_alt ) }>| ) ).
      cl_abap_unit_assert=>assert_true(
          act = temp79
          msg = lv_alt ).
    ENDLOOP.
  ENDMETHOD.

  METHOD pdfua_as_text.
    DATA temp265 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp266 LIKE LINE OF temp265.
    DATA lv_text TYPE string.
    DATA temp80 TYPE xsdboolean.
    DATA temp81 TYPE xsdboolean.
    " what makes a form tagged is in its text
    ms_form-pdfua = abap_true.
    ms_form-language = `de-DE`.
    CLEAR temp265.
    temp266-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp266-alt = `Logo`.
    INSERT temp266 INTO TABLE temp265.
    ms_form-t_element = temp265.
    lv_text = zabapdoc_cl_adoc_pdf_form=>stringify( ms_form ).
    temp80 = boolc( lv_text CS `<PDFUA>X</PDFUA><LANGUAGE>de-DE</LANGUAGE>` ).
    cl_abap_unit_assert=>assert_true( temp80 ).
    temp81 = boolc( lv_text CS `<ALT>Logo</ALT>` ).
    cl_abap_unit_assert=>assert_true( temp81 ).
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabapdoc_cl_adoc_pdf_form=>parse( lv_text ) ).
  ENDMETHOD.

  METHOD translate_texts.
    DATA temp267 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp268 LIKE LINE OF temp267.
    DATA temp60 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp61 LIKE LINE OF temp60.
    DATA temp269 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_translation.
    DATA temp270 LIKE LINE OF temp269.
    DATA ls_german TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp271> LIKE LINE OF ls_german-t_element.
    DATA temp272 LIKE sy-tabix.
    FIELD-SYMBOLS <temp273> LIKE LINE OF ls_german-t_element.
    DATA temp274 LIKE sy-tabix.
    FIELD-SYMBOLS <temp275> LIKE LINE OF ls_german-t_element.
    DATA temp276 LIKE sy-tabix.
    FIELD-SYMBOLS <temp277> LIKE LINE OF ls_german-t_element.
    DATA temp278 LIKE sy-tabix.
    FIELD-SYMBOLS <temp279> LIKE LINE OF ls_german-t_element.
    DATA temp280 LIKE sy-tabix.
    FIELD-SYMBOLS <temp62> LIKE LINE OF <temp279>-t_column.
    DATA temp63 LIKE sy-tabix.
    FIELD-SYMBOLS <temp281> LIKE LINE OF ls_german-t_element.
    DATA temp282 LIKE sy-tabix.
    FIELD-SYMBOLS <temp64> LIKE LINE OF <temp281>-t_column.
    DATA temp65 LIKE sy-tabix.
    DATA ls_french TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp283> LIKE LINE OF ls_french-t_element.
    DATA temp284 LIKE sy-tabix.
    FIELD-SYMBOLS <temp285> LIKE LINE OF ls_french-t_element.
    DATA temp286 LIKE sy-tabix.
    " every text that has a translation is replaced, with its placeholders;
    " the others stay, and so does what a barcode encodes
    ms_form-title = `Delivery note`.
    ms_form-header = `Delivery note {NUMBER}`.
    ms_form-footer = `Page {page}`.
    ms_form-header_area-left = `Page {page}`.
    ms_form-footer_first-right = `Thank you`.
    CLEAR temp267.
    CLEAR temp268.
    temp268-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp268-text = `Dear {NAME}`.
    INSERT temp268 INTO TABLE temp267.
    CLEAR temp268.
    temp268-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp268-text = `Unknown`.
    INSERT temp268 INTO TABLE temp267.
    CLEAR temp268.
    temp268-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp268-text = `Thank you`.
    temp268-alt = `Thank you`.
    INSERT temp268 INTO TABLE temp267.
    CLEAR temp268.
    temp268-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp268-source = `T_ITEMS`.
    CLEAR temp60.
    temp61-name = `POS`.
    temp61-title = `Item`.
    INSERT temp61 INTO TABLE temp60.
    temp61-name = `TEXT`.
    temp61-title = `Text`.
    INSERT temp61 INTO TABLE temp60.
    temp268-t_column = temp60.
    INSERT temp268 INTO TABLE temp267.
    ms_form-t_element = temp267.
    CLEAR temp269.
    CLEAR temp270.
    temp270-language = `de`.
    temp270-text = `Delivery note`.
    temp270-translation = `Lieferschein`.
    INSERT temp270 INTO TABLE temp269.
    CLEAR temp270.
    temp270-language = `de`.
    temp270-text = `Delivery note {NUMBER}`.
    temp270-translation = `Lieferschein {NUMBER}`.
    INSERT temp270 INTO TABLE temp269.
    CLEAR temp270.
    temp270-language = `de`.
    temp270-text = `Page {page}`.
    temp270-translation = `Seite {page}`.
    INSERT temp270 INTO TABLE temp269.
    CLEAR temp270.
    temp270-language = `de`.
    temp270-text = `Thank you`.
    temp270-translation = `Danke`.
    INSERT temp270 INTO TABLE temp269.
    CLEAR temp270.
    temp270-language = `de`.
    temp270-text = `Dear {NAME}`.
    temp270-translation = `Hallo {NAME}`.
    INSERT temp270 INTO TABLE temp269.
    CLEAR temp270.
    temp270-language = `de`.
    temp270-text = `Item`.
    temp270-translation = `Pos.`.
    INSERT temp270 INTO TABLE temp269.
    CLEAR temp270.
    temp270-language = `de`.
    temp270-text = `Text`.
    temp270-translation = ``.
    INSERT temp270 INTO TABLE temp269.
    CLEAR temp270.
    temp270-language = `de`.
    temp270-language = `fr`.
    temp270-text = `Dear {NAME}`.
    temp270-translation = `Bonjour {NAME}`.
    INSERT temp270 INTO TABLE temp269.
    ms_form-t_translation = temp269.
    ls_german = zabapdoc_cl_adoc_pdf_form=>to_language( val      = ms_form
                                                               language = `de` ).
    cl_abap_unit_assert=>assert_equals( exp = `de` act = ls_german-language ).
    cl_abap_unit_assert=>assert_equals( exp = `Lieferschein` act = ls_german-title ).
    cl_abap_unit_assert=>assert_equals( exp = `Lieferschein {NUMBER}` act = ls_german-header ).
    cl_abap_unit_assert=>assert_equals( exp = `Seite {page}` act = ls_german-footer ).
    cl_abap_unit_assert=>assert_equals( exp = `Seite {page}` act = ls_german-header_area-left ).
    cl_abap_unit_assert=>assert_equals( exp = `Danke` act = ls_german-footer_first-right ).
    temp272 = sy-tabix.
    READ TABLE ls_german-t_element INDEX 1 ASSIGNING <temp271>.
    sy-tabix = temp272.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Hallo {NAME}` act = <temp271>-text ).
    temp274 = sy-tabix.
    READ TABLE ls_german-t_element INDEX 2 ASSIGNING <temp273>.
    sy-tabix = temp274.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Unknown` act = <temp273>-text ).
    temp276 = sy-tabix.
    READ TABLE ls_german-t_element INDEX 3 ASSIGNING <temp275>.
    sy-tabix = temp276.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Thank you` act = <temp275>-text ).
    temp278 = sy-tabix.
    READ TABLE ls_german-t_element INDEX 3 ASSIGNING <temp277>.
    sy-tabix = temp278.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Danke` act = <temp277>-alt ).
    temp280 = sy-tabix.
    READ TABLE ls_german-t_element INDEX 4 ASSIGNING <temp279>.
    sy-tabix = temp280.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp63 = sy-tabix.
    READ TABLE <temp279>-t_column INDEX 1 ASSIGNING <temp62>.
    sy-tabix = temp63.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Pos.` act = <temp62>-title ).
    temp282 = sy-tabix.
    READ TABLE ls_german-t_element INDEX 4 ASSIGNING <temp281>.
    sy-tabix = temp282.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp65 = sy-tabix.
    READ TABLE <temp281>-t_column INDEX 2 ASSIGNING <temp64>.
    sy-tabix = temp65.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Text` act = <temp64>-title ).
    " the translations stay with the form: it can be translated again
    ls_french = zabapdoc_cl_adoc_pdf_form=>to_language( val      = ls_german
                                                               language = `fr` ).
    temp284 = sy-tabix.
    READ TABLE ls_french-t_element INDEX 1 ASSIGNING <temp283>.
    sy-tabix = temp284.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Hallo {NAME}` act = <temp283>-text ).
    ls_french = zabapdoc_cl_adoc_pdf_form=>to_language( val      = ms_form
                                                         language = `fr` ).
    temp286 = sy-tabix.
    READ TABLE ls_french-t_element INDEX 1 ASSIGNING <temp285>.
    sy-tabix = temp286.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Bonjour {NAME}` act = <temp285>-text ).
    cl_abap_unit_assert=>assert_equals( exp = `Delivery note` act = ls_french-title ).
  ENDMETHOD.

  METHOD translate_language.
    " not case-sensitive; a region without translations of its own takes
    " those of its language; without a language the form is the form
    DATA temp287 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp288 LIKE LINE OF temp287.
    DATA temp289 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_translation.
    DATA temp290 LIKE LINE OF temp289.
    DATA ls_form TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp291> LIKE LINE OF ls_form-t_element.
    DATA temp292 LIKE sy-tabix.
    FIELD-SYMBOLS <temp293> LIKE LINE OF ls_form-t_element.
    DATA temp294 LIKE sy-tabix.
    FIELD-SYMBOLS <temp295> LIKE LINE OF ls_form-t_element.
    DATA temp296 LIKE sy-tabix.
    CLEAR temp287.
    temp288-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp288-text = `Colour`.
    INSERT temp288 INTO TABLE temp287.
    ms_form-t_element = temp287.
    CLEAR temp289.
    temp290-language = `de`.
    temp290-text = `Colour`.
    temp290-translation = `Farbe`.
    INSERT temp290 INTO TABLE temp289.
    temp290-language = `en-US`.
    temp290-text = `Colour`.
    temp290-translation = `Color`.
    INSERT temp290 INTO TABLE temp289.
    ms_form-t_translation = temp289.
    ls_form = zabapdoc_cl_adoc_pdf_form=>to_language( val      = ms_form
                                                             language = `DE-at` ).
    temp292 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp291>.
    sy-tabix = temp292.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Farbe` act = <temp291>-text ).
    cl_abap_unit_assert=>assert_equals( exp = `DE-at` act = ls_form-language ).
    ls_form = zabapdoc_cl_adoc_pdf_form=>to_language( val      = ms_form
                                                       language = `en-us` ).
    temp294 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp293>.
    sy-tabix = temp294.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Color` act = <temp293>-text ).
    " en has none: en-US is no fallback for it
    ls_form = zabapdoc_cl_adoc_pdf_form=>to_language( val      = ms_form
                                                       language = `en` ).
    temp296 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp295>.
    sy-tabix = temp296.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Colour` act = <temp295>-text ).
    cl_abap_unit_assert=>assert_equals( exp = `en` act = ls_form-language ).
    ms_form-language = `en-GB`.
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabapdoc_cl_adoc_pdf_form=>to_language( val      = ms_form
                                                                                       language = `` ) ).
  ENDMETHOD.

  METHOD translate_sums.
    " the texts of the sums: the form's, or the ones a table prints
    " without being told - those stay empty when they have no translation
    DATA temp297 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp298 LIKE LINE OF temp297.
    DATA temp66 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp67 LIKE LINE OF temp66.
    DATA temp5 TYPE string_table.
    DATA temp299 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_translation.
    DATA temp300 LIKE LINE OF temp299.
    DATA ls_form TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp301> LIKE LINE OF ls_form-t_element.
    DATA temp302 LIKE sy-tabix.
    FIELD-SYMBOLS <temp303> LIKE LINE OF ls_form-t_element.
    DATA temp304 LIKE sy-tabix.
    FIELD-SYMBOLS <temp305> LIKE LINE OF ls_form-t_element.
    DATA temp306 LIKE sy-tabix.
    FIELD-SYMBOLS <temp307> LIKE LINE OF ls_form-t_element.
    DATA temp308 LIKE sy-tabix.
    DATA temp309 TYPE string_table.
    CLEAR temp297.
    temp298-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp298-source = `T_ITEMS`.
    CLEAR temp66.
    temp67-name = `TEXT`.
    INSERT temp67 INTO TABLE temp66.
    temp67-name = `POS`.
    INSERT temp67 INTO TABLE temp66.
    temp298-t_column = temp66.
    CLEAR temp298-options.
    CLEAR temp5.
    INSERT `POS` INTO TABLE temp5.
    temp298-options-t_sum = temp5.
    temp298-options-carry = abap_true.
    temp298-options-carry_text = `To the next page`.
    INSERT temp298 INTO TABLE temp297.
    ms_form-t_element = temp297.
    CLEAR temp299.
    temp300-language = `de`.
    temp300-text = `Total`.
    temp300-translation = `Summe`.
    INSERT temp300 INTO TABLE temp299.
    temp300-text = `To the next page`.
    temp300-translation = `Uebertrag`.
    INSERT temp300 INTO TABLE temp299.
    ms_form-t_translation = temp299.
    ls_form = zabapdoc_cl_adoc_pdf_form=>to_language( val      = ms_form
                                                             language = `de` ).
    temp302 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp301>.
    sy-tabix = temp302.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Summe` act = <temp301>-options-total_text ).
    temp304 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp303>.
    sy-tabix = temp304.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Uebertrag` act = <temp303>-options-carry_text ).
    temp306 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp305>.
    sy-tabix = temp306.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp305>-options-brought_text ).
    temp308 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp307>.
    sy-tabix = temp308.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp307>-options-subtotal_text ).
    " what a translator is given: the texts that are printed
    CLEAR temp309.
    INSERT `Total` INTO TABLE temp309.
    INSERT `To the next page` INTO TABLE temp309.
    INSERT `Brought forward` INTO TABLE temp309.
    cl_abap_unit_assert=>assert_equals(
        exp = temp309
        act = zabapdoc_cl_adoc_pdf_form=>texts( ms_form ) ).
  ENDMETHOD.

  METHOD translate_lists_texts.
    DATA temp311 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp312 LIKE LINE OF temp311.
    DATA temp68 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp69 LIKE LINE OF temp68.
    DATA temp313 TYPE string_table.
    " each text once, in the order of the form; no barcode, nothing empty
    ms_form-title = `Note`.
    ms_form-footer = `Page {page}`.
    ms_form-header_area-right = `Note`.
    CLEAR temp311.
    CLEAR temp312.
    temp312-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp312-text = `Hello`.
    INSERT temp312 INTO TABLE temp311.
    CLEAR temp312.
    temp312-type = zabapdoc_cl_adoc_pdf_form=>cs_type-line.
    INSERT temp312 INTO TABLE temp311.
    CLEAR temp312.
    temp312-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp312-text = `4711`.
    INSERT temp312 INTO TABLE temp311.
    CLEAR temp312.
    temp312-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp312-alt = `The logo`.
    INSERT temp312 INTO TABLE temp311.
    CLEAR temp312.
    temp312-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    CLEAR temp68.
    CLEAR temp69.
    temp69-name = `POS`.
    temp69-title = `Item`.
    INSERT temp69 INTO TABLE temp68.
    CLEAR temp69.
    temp69-name = `TEXT`.
    INSERT temp69 INTO TABLE temp68.
    temp312-t_column = temp68.
    INSERT temp312 INTO TABLE temp311.
    CLEAR temp312.
    temp312-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp312-text = `Hello`.
    INSERT temp312 INTO TABLE temp311.
    ms_form-t_element = temp311.
    CLEAR temp313.
    INSERT `Note` INTO TABLE temp313.
    INSERT `Page {page}` INTO TABLE temp313.
    INSERT `Hello` INTO TABLE temp313.
    INSERT `The logo` INTO TABLE temp313.
    INSERT `Item` INTO TABLE temp313.
    cl_abap_unit_assert=>assert_equals(
        exp = temp313
        act = zabapdoc_cl_adoc_pdf_form=>texts( ms_form ) ).
  ENDMETHOD.

  METHOD translate_printed.
    DATA temp315 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp316 LIKE LINE OF temp315.
    DATA temp317 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_translation.
    DATA temp318 LIKE LINE OF temp317.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_hex TYPE string.
    DATA temp82 TYPE xsdboolean.
    DATA temp83 TYPE xsdboolean.
    DATA lo_demo TYPE REF TO zabapdoc_cl_adoc_pdf_demo.
    DATA temp84 TYPE xsdboolean.
    " asked for a language, a form is printed in it and says so
    ms_form-language = `en`.
    CLEAR temp315.
    temp316-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp316-text = `Dear {NAME}`.
    INSERT temp316 INTO TABLE temp315.
    ms_form-t_element = temp315.
    CLEAR temp317.
    temp318-language = `de`.
    temp318-text = `Dear {NAME}`.
    temp318-translation = `Hallo {NAME}`.
    INSERT temp318 INTO TABLE temp317.
    ms_form-t_translation = temp317.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val      = ms_form
                                                 data     = ms_data
                                                 language = `de` ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `Hallo Ada` ) ).
    " without data: the placeholders, translated
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val      = ms_form
                                           language = `de` ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `Hallo {NAME}` ) ).
    lv_hex = zabapdoc_cl_adoc_pdf_form=>render( val      = ms_form
                                            data     = ms_data
                                            language = `de` ).
    temp82 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/Lang <6465>` ) ).
    cl_abap_unit_assert=>assert_true( temp82 ).
    lv_hex = zabapdoc_cl_adoc_pdf_form=>render( val  = ms_form
                                            data = ms_data ).
    temp83 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/Lang <656E>` ) ).
    cl_abap_unit_assert=>assert_true( temp83 ).
    " a data class: its form, in the language asked for - it has none
    " in French, and is printed as it is
    CREATE OBJECT lo_demo TYPE zabapdoc_cl_adoc_pdf_demo.
    lv_hex = zabapdoc_cl_adoc_pdf_form=>print( data     = lo_demo
                                           language = `fr` ).
    temp84 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/Lang <6672>` ) ).
    cl_abap_unit_assert=>assert_true( temp84 ).
  ENDMETHOD.

  METHOD translate_as_text.
    " the translations are part of the text of a form
    DATA temp319 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_translation.
    DATA temp320 LIKE LINE OF temp319.
    DATA lv_text TYPE string.
    DATA temp85 TYPE xsdboolean.
    CLEAR temp319.
    temp320-language = `de`.
    temp320-text = |Dear \{NAME\},\nthank you|.
    temp320-translation = |Hallo \{NAME\},\ndanke|.
    INSERT temp320 INTO TABLE temp319.
    ms_form-t_translation = temp319.
    lv_text = zabapdoc_cl_adoc_pdf_form=>stringify( ms_form ).
    temp85 = boolc( lv_text CS
`<T_TRANSLATION><item><LANGUAGE>de</LANGUAGE><TEXT>Dear {NAME},&#10;thank you</TEXT>` &&
`<TRANSLATION>Hallo {NAME},&#10;danke</TRANSLATION></item></T_TRANSLATION>` ).
    cl_abap_unit_assert=>assert_true( temp85 ).
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabapdoc_cl_adoc_pdf_form=>parse( lv_text ) ).
  ENDMETHOD.

  METHOD html_element.
    " an element that is HTML: flowed where it stands, in the font and
    " the size of the element; what follows goes on below it
    DATA temp321 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp322 LIKE LINE OF temp321.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA lo_courier TYPE REF TO zabapdoc_if_adoc_pdf_font.
    DATA temp86 TYPE xsdboolean.
    DATA temp87 TYPE xsdboolean.
    DATA temp88 TYPE xsdboolean.
    DATA lv_holder TYPE string.
    DATA temp89 TYPE xsdboolean.
    DATA temp323 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp324 LIKE LINE OF temp323.
    DATA lt_unknown TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    CLEAR temp321.
    CLEAR temp322.
    temp322-type = zabapdoc_cl_adoc_pdf_form=>cs_type-html.
    temp322-text = `<p>No. <b>{NUMBER}</b></p><ul><li>{HEAD-CITY}</li></ul>`.
    temp322-font = `Courier`.
    temp322-size = 10.
    INSERT temp322 INTO TABLE temp321.
    CLEAR temp322.
    temp322-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp322-text = `after`.
    INSERT temp322 INTO TABLE temp321.
    ms_form-t_element = temp321.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    lv_content = lo_pdf->page( 1 )->content( ).
    lo_courier = lo_pdf->font( `Courier` ).
    temp86 = boolc( lv_content CS |{ lo_courier->encode( `No. ` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp86 ).
    temp87 = boolc( lv_content CS |{ lo_courier->encode( `4711` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp87 ).
    temp88 = boolc( lv_content CS |{ lo_courier->encode( `Bonn` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp88 ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `after` ) ).
    " without data the placeholders are printed
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    lv_holder = `{NUMBER}`.
    temp89 = boolc( lo_pdf->page( 1 )->content( ) CS |{ lo_courier->encode( lv_holder ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp89 ).
    " a name the data does not have is reported
    CLEAR temp323.
    temp324-type = zabapdoc_cl_adoc_pdf_form=>cs_type-html.
    temp324-text = `<p>{NOPE}</p>`.
    INSERT temp324 INTO TABLE temp323.
    ms_form-t_element = temp323.
    lt_unknown = zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                     data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_unknown ) ).
  ENDMETHOD.

  METHOD html_values_are_text.
    DATA temp325 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp326 LIKE LINE OF temp325.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp90 TYPE xsdboolean.
    " a value is text, whatever is in it: no tag, no entity
    ms_data-name = `<b>A&amp;B</b>`.
    CLEAR temp325.
    temp326-type = zabapdoc_cl_adoc_pdf_form=>cs_type-html.
    temp326-text = `<p title="{NAME}">x {NAME} &amp; y</p>`.
    temp326-font = `Courier`.
    INSERT temp326 INTO TABLE temp325.
    ms_form-t_element = temp325.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    temp90 = boolc( lo_pdf->page( 1 )->content( ) CS
|{ lo_pdf->font( `Courier` )->encode( `x <b>A&amp;B</b> & y` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp90 ).
  ENDMETHOD.

  METHOD right_to_left_form.
    DATA temp327 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp328 LIKE LINE OF temp327.
    DATA temp70 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp71 LIKE LINE OF temp70.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA lo_courier TYPE REF TO zabapdoc_if_adoc_pdf_font.
    DATA temp91 TYPE xsdboolean.
    DATA temp92 TYPE xsdboolean.
    DATA temp93 TYPE xsdboolean.
    DATA temp94 TYPE xsdboolean.
    DATA temp95 TYPE xsdboolean.
    DATA temp96 TYPE xsdboolean.
    " a form from right to left: its tables are mirrored, a text without
    " an alignment ends at the right margin - 170 mm are 481.89 points
    ms_form-rtl = abap_true.
    CLEAR temp327.
    CLEAR temp328.
    temp328-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp328-text = `ab`.
    temp328-font = `Courier`.
    INSERT temp328 INTO TABLE temp327.
    CLEAR temp328.
    temp328-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp328-text = `cd`.
    temp328-font = `Courier`.
    temp328-align = `L`.
    INSERT temp328 INTO TABLE temp327.
    CLEAR temp328.
    temp328-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp328-source = `T_ITEMS`.
    temp328-font = `Courier`.
    CLEAR temp70.
    temp71-name = `POS`.
    temp71-width = 20.
    INSERT temp71 INTO TABLE temp70.
    temp71-name = `TEXT`.
    temp71-width = 30.
    INSERT temp71 INTO TABLE temp70.
    temp328-t_column = temp70.
    INSERT temp328 INTO TABLE temp327.
    ms_form-t_element = temp327.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    lv_content = lo_pdf->page( 1 )->content( ).
    lo_courier = lo_pdf->font( `Courier` ).
    " the right margin is at 538.587: `ab` is 12 wide and ends there, `cd`
    " starts at the left margin
    temp91 = boolc( lv_content CS |Tf 526.587 776.587 Td { lo_courier->encode( `ab` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp91 ).
    temp92 = boolc( lv_content CS |Tf 56.693 764.087 Td { lo_courier->encode( `cd` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp92 ).
    " the first column, 20 mm wide, is the one at the right margin; its
    " cells end three points before their right edge
    temp93 = boolc( lv_content CS `481.894 741.697 56.693 18.5 re S` ).
    cl_abap_unit_assert=>assert_true( temp93 ).
    temp94 = boolc( lv_content CS `396.855 741.697 85.039 18.5 re S` ).
    cl_abap_unit_assert=>assert_true( temp94 ).
    temp95 = boolc( lv_content CS |Tf 523.587 748.587 Td { lo_courier->encode( `10` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp95 ).
    " it is part of the text of the form
    temp96 = boolc( zabapdoc_cl_adoc_pdf_form=>stringify( ms_form ) CS `<RTL>X</RTL>` ).
    cl_abap_unit_assert=>assert_true( temp96 ).
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabapdoc_cl_adoc_pdf_form=>parse( zabapdoc_cl_adoc_pdf_form=>stringify( ms_form ) ) ).
  ENDMETHOD.

  METHOD html_in_an_absolute_form.
    DATA temp329 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp330 LIKE LINE OF temp329.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA lo_courier TYPE REF TO zabapdoc_if_adoc_pdf_font.
    DATA temp97 TYPE xsdboolean.
    DATA temp98 TYPE xsdboolean.
    DATA temp99 TYPE xsdboolean.
    DATA temp100 TYPE xsdboolean.
    " on a canvas the HTML flows from its y on between x and x + w, as
    " long as it is; what stood below it follows where it ends
    ms_form-absolute = abap_true.
    CLEAR temp329.
    CLEAR temp330.
    temp330-type = zabapdoc_cl_adoc_pdf_form=>cs_type-html.
    temp330-x = 30.
    temp330-y = 50.
    temp330-w = 20.
    temp330-h = 5.
    temp330-text = `<p>aaaa bbbb cccc</p><p>dd</p>`.
    temp330-font = `Courier`.
    INSERT temp330 INTO TABLE temp329.
    CLEAR temp330.
    temp330-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp330-x = 30.
    temp330-y = 60.
    temp330-text = `below`.
    temp330-font = `Courier`.
    INSERT temp330 INTO TABLE temp329.
    ms_form-t_element = temp329.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    lv_content = lo_pdf->page( 1 )->content( ).
    lo_courier = lo_pdf->font( `Courier` ).
    " 30 mm are 85.039 points; 20 mm take nine characters of Courier, so
    " the third word starts a line
    temp97 = boolc( lv_content CS |Tf 85.039 691.548 Td { lo_courier->encode( `aaaa bbbb` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp97 ).
    temp98 = boolc( lv_content CS |Tf 85.039 679.048 Td { lo_courier->encode( `cccc` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp98 ).
    temp99 = boolc( lv_content CS |Tf 85.039 661.548 Td { lo_courier->encode( `dd` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp99 ).
    " the HTML was drawn 5 mm high and needs more: the text that stood 5 mm
    " below it follows where the HTML ends
    temp100 = boolc( lv_content CS |Tf 85.039 637.203 Td { lo_courier->encode( `below` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp100 ).
  ENDMETHOD.

ENDCLASS.
