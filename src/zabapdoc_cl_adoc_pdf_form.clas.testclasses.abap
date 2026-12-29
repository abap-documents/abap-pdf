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

"! An object with a table and an image in a structure
CLASS lcl_order DEFINITION FINAL.

  PUBLIC SECTION.

    TYPES:
      BEGIN OF ty_s_item,
        pos  TYPE i,
        text TYPE string,
      END OF ty_s_item.
    TYPES:
      BEGIN OF ty_s_order,
        t_items TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY,
        logo    TYPE xstring,
      END OF ty_s_order.

    DATA order TYPE ty_s_order.

ENDCLASS.

"! A code and a text, for the choices of a placeholder
CLASS lcl_choice DEFINITION FINAL.

  PUBLIC SECTION.

    TYPES:
      BEGIN OF ty_s_data,
        name TYPE string,
        t    TYPE string,
      END OF ty_s_data.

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
    METHODS resolve_format_number   FOR TESTING.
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
    METHODS repeat_option_of_the_form FOR TESTING.
    METHODS repeat_absolute         FOR TESTING.
    METHODS repeat_absolute_pages   FOR TESTING.
    METHODS check_block_and_condition FOR TESTING.
    METHODS check_repeat_in_block   FOR TESTING.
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
    METHODS barcode_without_value   FOR TESTING.
    METHODS barcode_column          FOR TESTING.
    METHODS barcode_readable_gs1    FOR TESTING.
    METHODS barcode_ean13_readable  FOR TESTING.
    METHODS resolve_no_such_day     FOR TESTING.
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
    METHODS markup_over_line_feeds  FOR TESTING.
    METHODS source_by_path          FOR TESTING.
    METHODS block_values_are_text   FOR TESTING.
    METHODS barcode_turned_no_value FOR TESTING.
    METHODS condition_with_a_value  FOR TESTING.
    METHODS resolve_choice          FOR TESTING.
    METHODS resolve_inner_brace     FOR TESTING.
    METHODS resolve_escaped_brace   FOR TESTING.
    METHODS bookmark_of_a_markup_text FOR TESTING.
    METHODS to_absolute_block       FOR TESTING.
    METHODS to_absolute_paragraphs  FOR TESTING.
    METHODS absolute_beside_a_table FOR TESTING.
    METHODS absolute_break_at_a_place FOR TESTING.
    METHODS image_starts_a_page     FOR TESTING.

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

  METHOD resolve_format_number.
    " the digits of a number are the date and the time, not a count of
    " days and of seconds; a text without either is empty
    TYPES:
      BEGIN OF ty_s_number,
        date  TYPE i,
        time  TYPE i,
        none  TYPE i,
        empty TYPE string,
        blank TYPE string,
      END OF ty_s_number.
    DATA temp8 TYPE ty_s_number.
    DATA temp1 TYPE d.
    DATA temp2 TYPE t.
    CLEAR temp8.
    temp8-date = 20261231.
    temp8-time = 134501.
    temp8-blank = `   `.
    temp1 = '20261231'.
    temp2 = '134501'.
    cl_abap_unit_assert=>assert_equals(
        exp = |{ temp1 DATE = USER } { temp2 TIME = USER } [] [] [] [] []|
        act = zabapdoc_cl_adoc_pdf_form=>resolve(
                  val  = `{DATE:date} {TIME:time} [{NONE:date}] [{EMPTY:date}] [{EMPTY:time}] [{BLANK:date}] [{BLANK:time}]`
                  data = temp8 ) ).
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
    DATA temp9 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp10 LIKE LINE OF temp9.
    DATA temp2 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp3 LIKE LINE OF temp2.
    ms_form-header = `{NAME} {page} of {PAGES}`.
    ms_form-footer = `{HEAD-CITY}`.
    CLEAR temp9.
    CLEAR temp10.
    temp10-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp10-text = `{NAME} {number:number:0} {HEAD.CITY}`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp10-source = `t_items`.
    CLEAR temp2.
    temp3-name = `POS`.
    INSERT temp3 INTO TABLE temp2.
    temp3-name = `text`.
    INSERT temp3 INTO TABLE temp2.
    temp10-t_column = temp2.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp10-source = `LOGO`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp10-image = image_rgb( ).
    INSERT temp10 INTO TABLE temp9.
    ms_form-t_element = temp9.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                                           data = ms_data ) ).
    " a table without rows has its columns all the same
    CLEAR ms_data-t_items.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                                           data = ms_data ) ).
  ENDMETHOD.

  METHOD check_reports_unknown.

    DATA lt_exp TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    DATA temp11 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp12 LIKE LINE OF temp11.
    DATA temp4 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp5 LIKE LINE OF temp4.
    DATA temp13 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    DATA temp14 LIKE LINE OF temp13.
    DATA temp15 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp16 LIKE LINE OF temp15.
    DATA temp17 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    DATA temp18 LIKE LINE OF temp17.
    DATA temp19 TYPE REF TO lcl_data.

    ms_form-header = `{NONE} {page}`.
    ms_form-footer = `{page}`.
    CLEAR temp11.
    CLEAR temp12.
    temp12-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp12-name = `greeting`.
    temp12-text = `{NAME} {NAMEX} {NAME:upper}`.
    INSERT temp12 INTO TABLE temp11.
    CLEAR temp12.
    temp12-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp12-name = `items`.
    temp12-source = `T_ITEMS`.
    CLEAR temp4.
    temp5-name = `POS`.
    INSERT temp5 INTO TABLE temp4.
    temp5-name = `PRICE`.
    INSERT temp5 INTO TABLE temp4.
    temp12-t_column = temp4.
    INSERT temp12 INTO TABLE temp11.
    CLEAR temp12.
    temp12-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp12-name = `no rows`.
    temp12-source = `NAME`.
    INSERT temp12 INTO TABLE temp11.
    CLEAR temp12.
    temp12-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp12-name = `logo`.
    temp12-source = `PICTURE`.
    INSERT temp12 INTO TABLE temp11.
    CLEAR temp12.
    temp12-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp12-text = `{page}`.
    INSERT temp12 INTO TABLE temp11.
    ms_form-t_element = temp11.

    CLEAR temp13.
    CLEAR temp14.
    temp14-name = `NONE`.
    temp14-part = zabapdoc_cl_adoc_pdf_form=>cs_part-header.
    temp14-element = 0.
    INSERT temp14 INTO TABLE temp13.
    CLEAR temp14.
    temp14-name = `NAMEX`.
    temp14-part = zabapdoc_cl_adoc_pdf_form=>cs_part-text.
    temp14-element = 1.
    temp14-label = `greeting`.
    INSERT temp14 INTO TABLE temp13.
    CLEAR temp14.
    temp14-name = `NAME:upper`.
    temp14-part = zabapdoc_cl_adoc_pdf_form=>cs_part-text.
    temp14-element = 1.
    temp14-label = `greeting`.
    INSERT temp14 INTO TABLE temp13.
    CLEAR temp14.
    temp14-name = `PRICE`.
    temp14-part = zabapdoc_cl_adoc_pdf_form=>cs_part-column.
    temp14-element = 2.
    temp14-label = `items`.
    INSERT temp14 INTO TABLE temp13.
    CLEAR temp14.
    temp14-name = `NAME`.
    temp14-part = zabapdoc_cl_adoc_pdf_form=>cs_part-source.
    temp14-element = 3.
    temp14-label = `no rows`.
    INSERT temp14 INTO TABLE temp13.
    CLEAR temp14.
    temp14-name = `PICTURE`.
    temp14-part = zabapdoc_cl_adoc_pdf_form=>cs_part-source.
    temp14-element = 4.
    temp14-label = `logo`.
    INSERT temp14 INTO TABLE temp13.
    CLEAR temp14.
    temp14-name = `page`.
    temp14-part = zabapdoc_cl_adoc_pdf_form=>cs_part-text.
    temp14-element = 5.
    INSERT temp14 INTO TABLE temp13.
    lt_exp = temp13.
    cl_abap_unit_assert=>assert_equals( exp = lt_exp
                                        act = zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                                                data = ms_data ) ).

    " an object as the data: what it keeps to itself is unknown to a form
    ms_form-header = ``.
    ms_form-footer = ``.
    CLEAR temp15.
    temp16-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp16-text = `{SHOWN} {HIDDEN}`.
    INSERT temp16 INTO TABLE temp15.
    ms_form-t_element = temp15.
    CLEAR temp17.
    temp18-name = `HIDDEN`.
    temp18-part = zabapdoc_cl_adoc_pdf_form=>cs_part-text.
    temp18-element = 1.
    INSERT temp18 INTO TABLE temp17.
    lt_exp = temp17.
    CREATE OBJECT temp19 TYPE lcl_data.
    cl_abap_unit_assert=>assert_equals( exp = lt_exp
                                        act = zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                                                data = temp19 ) ).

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
    DATA temp20 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp21 LIKE LINE OF temp20.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    CLEAR temp20.
    temp21-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp21-text = `Hi`.
    temp21-font = `Courier`.
    temp21-size = 12.
    temp21-color = `FF0000`.
    INSERT temp21 INTO TABLE temp20.
    ms_form-t_element = temp20.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    " 20 mm are 56.693 points; the line is 15 high, the baseline of
    " Courier at 12 points 10.332 below its top
    cl_abap_unit_assert=>assert_equals( exp = `q 1 0 0 rg BT /F2 12 Tf 56.693 774.865 Td <4869> Tj ET Q`
                                        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD flow_text_placeholders.
    DATA temp22 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp23 LIKE LINE OF temp22.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    CLEAR temp22.
    temp23-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp23-text = `Dear {NAME}`.
    INSERT temp23 INTO TABLE temp22.
    ms_form-t_element = temp22.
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
    DATA temp24 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp25 LIKE LINE OF temp24.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA temp1 TYPE xsdboolean.
    DATA temp2 TYPE xsdboolean.
    CLEAR temp24.
    temp25-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp25-text = `a`.
    temp25-h = 0.
    INSERT temp25 INTO TABLE temp24.
    temp25-type = zabapdoc_cl_adoc_pdf_form=>cs_type-spacer.
    temp25-text = ``.
    temp25-h = 30.
    INSERT temp25 INTO TABLE temp24.
    temp25-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp25-text = `b`.
    temp25-h = 0.
    INSERT temp25 INTO TABLE temp24.
    temp25-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    temp25-text = ``.
    temp25-h = 0.
    INSERT temp25 INTO TABLE temp24.
    temp25-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp25-text = `c`.
    temp25-h = 0.
    INSERT temp25 INTO TABLE temp24.
    ms_form-t_element = temp24.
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
    DATA temp26 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp27 LIKE LINE OF temp26.
    DATA lv_content TYPE string.
    DATA temp3 TYPE xsdboolean.
    CLEAR temp26.
    temp27-type = zabapdoc_cl_adoc_pdf_form=>cs_type-line.
    INSERT temp27 INTO TABLE temp26.
    ms_form-t_element = temp26.
    lv_content = zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 )->content( ).
    " from margin to margin
    temp3 = boolc( lv_content CS `56.693 778.947 m 538.587 778.947 l S` ).
    cl_abap_unit_assert=>assert_true( temp3 ).
  ENDMETHOD.

  METHOD flow_table_rows.
    DATA temp28 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp29 LIKE LINE OF temp28.
    DATA temp6 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp7 LIKE LINE OF temp6.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA temp4 TYPE xsdboolean.
    CLEAR temp28.
    temp29-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp29-source = `t_items`.
    CLEAR temp6.
    temp7-name = `pos`.
    temp7-title = `Pos`.
    temp7-width = 20.
    temp7-align = `R`.
    INSERT temp7 INTO TABLE temp6.
    temp7-name = `text`.
    temp7-title = `Item`.
    temp7-width = 0.
    temp7-align = `L`.
    INSERT temp7 INTO TABLE temp6.
    temp29-t_column = temp6.
    INSERT temp29 INTO TABLE temp28.
    ms_form-t_element = temp28.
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
    DATA temp30 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp31 LIKE LINE OF temp30.
    DATA temp8 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp9 LIKE LINE OF temp8.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    FIELD-SYMBOLS <temp32> LIKE LINE OF ms_form-t_element.
    DATA temp33 LIKE sy-tabix.
    FIELD-SYMBOLS <temp34> LIKE LINE OF ms_form-t_element.
    DATA temp35 LIKE sy-tabix.
    CLEAR temp30.
    temp31-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp31-source = `t_items`.
    CLEAR temp8.
    temp9-name = `pos`.
    temp9-title = `Pos`.
    temp9-width = 20.
    temp9-align = `R`.
    INSERT temp9 INTO TABLE temp8.
    temp9-name = `text`.
    temp9-title = `Item`.
    temp9-width = 0.
    temp9-align = `L`.
    INSERT temp9 INTO TABLE temp8.
    temp31-t_column = temp8.
    INSERT temp31 INTO TABLE temp30.
    ms_form-t_element = temp30.
    " printed without data: three rows that name the components
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `{TEXT}` ) ).
    " and with data that has no such table
    temp33 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp32>.
    sy-tabix = temp33.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp32>-source = `none`.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                               data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `{POS}` ) ).
    " a component that is no table
    temp35 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp34>.
    sy-tabix = temp35.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp34>-source = `name`.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                               data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `{POS}` ) ).
  ENDMETHOD.

  METHOD flow_table_no_columns.
    DATA temp36 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp37 LIKE LINE OF temp36.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    CLEAR temp36.
    temp37-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp37-source = `t_items`.
    INSERT temp37 INTO TABLE temp36.
    ms_form-t_element = temp36.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                     data = ms_data ).
    cl_abap_unit_assert=>assert_initial( lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD fixed_text_position.
    " y is the top of the line: the baseline of Helvetica at 10 points is
    " 7.18 points below it. 10 mm from the left, 30 mm from the top
    DATA temp38 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp39 LIKE LINE OF temp38.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    CLEAR temp38.
    temp39-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp39-fixed = abap_true.
    temp39-x = 10.
    temp39-y = 30.
    temp39-text = `No. {NUMBER}`.
    INSERT temp39 INTO TABLE temp38.
    ms_form-t_element = temp38.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                     data = ms_data ).
    cl_abap_unit_assert=>assert_equals(
        exp = |BT /F1 10 Tf 28.346 749.671 Td { lo_pdf->font( `Helvetica` )->encode( `No. 4711` ) } Tj ET|
        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD fixed_text_wraps.
    " 20 mm are 56.693 points: `aaaa bbbb` in Courier at 10 points is 54
    " wide and fits, the third word does not. Right aligned in the box
    DATA temp40 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp41 LIKE LINE OF temp40.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA temp5 TYPE xsdboolean.
    DATA temp6 TYPE xsdboolean.
    DATA temp7 TYPE xsdboolean.
    CLEAR temp40.
    temp41-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp41-fixed = abap_true.
    temp41-x = 10.
    temp41-y = 30.
    temp41-w = 20.
    temp41-font = `Courier`.
    temp41-align = `R`.
    temp41-text = |aaaa bbbb cccc\nd|.
    INSERT temp41 INTO TABLE temp40.
    ms_form-t_element = temp40.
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
    DATA temp42 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp43 LIKE LINE OF temp42.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    CLEAR temp42.
    temp43-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    temp43-fixed = abap_false.
    temp43-every_page = abap_false.
    temp43-text = ``.
    INSERT temp43 INTO TABLE temp42.
    temp43-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp43-fixed = abap_true.
    temp43-every_page = abap_false.
    temp43-text = `first`.
    INSERT temp43 INTO TABLE temp42.
    temp43-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp43-fixed = abap_true.
    temp43-every_page = abap_true.
    temp43-text = `every`.
    INSERT temp43 INTO TABLE temp42.
    ms_form-t_element = temp42.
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
    DATA temp44 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp45 LIKE LINE OF temp44.
    DATA lv_content TYPE string.
    CLEAR temp44.
    temp45-type = zabapdoc_cl_adoc_pdf_form=>cs_type-line.
    temp45-fixed = abap_true.
    temp45-x = 10.
    temp45-y = 10.
    temp45-w = 100.
    temp45-h = 0.
    temp45-size = 2.
    temp45-color = `FF0000`.
    temp45-fill = ``.
    INSERT temp45 INTO TABLE temp44.
    temp45-type = zabapdoc_cl_adoc_pdf_form=>cs_type-rect.
    temp45-fixed = abap_false.
    temp45-x = 10.
    temp45-y = 10.
    temp45-w = 100.
    temp45-h = 20.
    temp45-size = 0.
    temp45-color = ``.
    temp45-fill = ``.
    INSERT temp45 INTO TABLE temp44.
    temp45-type = zabapdoc_cl_adoc_pdf_form=>cs_type-rect.
    temp45-fixed = abap_true.
    temp45-x = 10.
    temp45-y = 10.
    temp45-w = 100.
    temp45-h = 20.
    temp45-size = 0.
    temp45-color = ``.
    temp45-fill = `0000FF`.
    INSERT temp45 INTO TABLE temp44.
    ms_form-t_element = temp44.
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
    DATA temp46 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp47 LIKE LINE OF temp46.
    DATA lv_content TYPE string.
    DATA temp8 TYPE xsdboolean.
    DATA temp9 TYPE xsdboolean.
    DATA temp10 TYPE xsdboolean.
    DATA temp48 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp49 LIKE LINE OF temp48.
    CLEAR temp46.
    temp47-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp47-fixed = abap_true.
    temp47-x = 10.
    temp47-y = 10.
    temp47-w = 40.
    temp47-text = ``.
    temp47-image = image_rgb( ).
    INSERT temp47 INTO TABLE temp46.
    temp47-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp47-fixed = abap_false.
    temp47-x = 0.
    temp47-y = 0.
    temp47-w = 10.
    temp47-text = ``.
    temp47-image = image_rgb( ).
    INSERT temp47 INTO TABLE temp46.
    temp47-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp47-fixed = abap_false.
    temp47-x = 0.
    temp47-y = 0.
    temp47-w = 0.
    temp47-text = `a`.
    temp47-image = ``.
    INSERT temp47 INTO TABLE temp46.
    ms_form-t_element = temp46.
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
    CLEAR temp48.
    temp49-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp49-fixed = abap_true.
    INSERT temp49 INTO TABLE temp48.
    ms_form-t_element = temp48.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD image_as_svg.
    " an SVG picture is drawn as what it is, and no image of the file.
    " Fixed: 40 mm wide, 20 mm high as the picture is 2 by 1. In the
    " flow: 10 mm wide at the left margin, and the text starts below it
    DATA lv_svg TYPE xstring.
    DATA temp50 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp51 LIKE LINE OF temp50.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA temp11 TYPE xsdboolean.
    DATA temp12 TYPE xsdboolean.
    DATA temp13 TYPE xsdboolean.
    DATA temp14 TYPE xsdboolean.
    DATA temp52 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp53 LIKE LINE OF temp52.
    DATA temp15 TYPE xsdboolean.
    lv_svg = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string(
                       `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 2 1"><rect width="2" height="1" fill="#f00"/></svg>` ).
    CLEAR temp50.
    temp51-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp51-fixed = abap_true.
    temp51-x = 10.
    temp51-y = 10.
    temp51-w = 40.
    temp51-text = ``.
    temp51-image = lv_svg.
    INSERT temp51 INTO TABLE temp50.
    temp51-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp51-fixed = abap_false.
    temp51-x = 0.
    temp51-y = 0.
    temp51-w = 10.
    temp51-text = ``.
    temp51-image = lv_svg.
    INSERT temp51 INTO TABLE temp50.
    temp51-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp51-fixed = abap_false.
    temp51-x = 0.
    temp51-y = 0.
    temp51-w = 0.
    temp51-text = `a`.
    temp51-image = ``.
    INSERT temp51 INTO TABLE temp50.
    ms_form-t_element = temp50.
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
    CLEAR temp52.
    temp53-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp53-source = `LOGO`.
    temp53-w = 10.
    INSERT temp53 INTO TABLE temp52.
    ms_form-t_element = temp52.
    lv_content = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                   data = ms_data )->page( 1 )->content( ).
    temp15 = boolc( lv_content CS |1 0 0 rg\n56.693 785.197 m| ).
    cl_abap_unit_assert=>assert_true( temp15 ).
  ENDMETHOD.

  METHOD image_from_data.
    DATA temp54 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp55 LIKE LINE OF temp54.
    DATA lv_content TYPE string.
    ms_data-logo = image_rgb( ).
    CLEAR temp54.
    temp55-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp55-fixed = abap_true.
    temp55-x = 10.
    temp55-y = 10.
    temp55-w = 40.
    temp55-source = `logo`.
    INSERT temp55 INTO TABLE temp54.
    ms_form-t_element = temp54.
    lv_content = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                         data = ms_data )->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = `q 113.386 0 0 113.386 28.346 700.158 cm /I1 Do Q`
                                        act = lv_content ).
    " without data there is nothing to show
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD header_and_footer.
    DATA temp56 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp57 LIKE LINE OF temp56.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    ms_form-header = `Order {NUMBER}`.
    ms_form-footer = `{page}/{pages}`.
    CLEAR temp56.
    temp57-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    INSERT temp57 INTO TABLE temp56.
    ms_form-t_element = temp56.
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
    DATA temp58 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp59 LIKE LINE OF temp58.
    DATA lv_hex TYPE string.
    DATA temp17 TYPE xsdboolean.
    CLEAR temp58.
    temp59-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp59-text = `Dear {NAME}`.
    INSERT temp59 INTO TABLE temp58.
    ms_form-t_element = temp58.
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
    DATA temp60 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp61 LIKE LINE OF temp60.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    CLEAR temp60.
    temp61-type = `CHART`.
    temp61-fixed = abap_false.
    temp61-text = `x`.
    INSERT temp61 INTO TABLE temp60.
    temp61-type = `CHART`.
    temp61-fixed = abap_true.
    temp61-text = `x`.
    INSERT temp61 INTO TABLE temp60.
    temp61-type = ``.
    temp61-fixed = abap_false.
    temp61-text = `x`.
    INSERT temp61 INTO TABLE temp60.
    ms_form-t_element = temp60.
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
    DATA temp62 TYPE zabapdoc_cl_adoc_pdf_demo=>ty_t_item.
    DATA temp63 LIKE LINE OF temp62.
    DATA temp64 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp65 LIKE LINE OF temp64.
    DATA temp10 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp11 LIKE LINE OF temp10.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    CREATE OBJECT lo_demo TYPE zabapdoc_cl_adoc_pdf_demo.
    lo_demo->vbeln = `80004711`.
    lo_demo->address-city = `Bonn`.
    CLEAR temp62.
    temp63-posnr = 10.
    temp63-arktx = `Hex nut M8`.
    INSERT temp63 INTO TABLE temp62.
    temp63-posnr = 20.
    temp63-arktx = `Hex bolt M8 x 40`.
    INSERT temp63 INTO TABLE temp62.
    temp63-posnr = 30.
    temp63-arktx = `Washer 8.4 mm`.
    INSERT temp63 INTO TABLE temp62.
    temp63-posnr = 40.
    temp63-arktx = `Thread locking fluid`.
    INSERT temp63 INTO TABLE temp62.
    lo_demo->t_items = temp62.
    CLEAR temp64.
    CLEAR temp65.
    temp65-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp65-text = `Delivery {VBELN} to {ADDRESS-CITY}`.
    INSERT temp65 INTO TABLE temp64.
    CLEAR temp65.
    temp65-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp65-source = `t_items`.
    CLEAR temp10.
    temp11-name = `posnr`.
    temp11-title = `Item`.
    temp11-width = 20.
    temp11-align = `R`.
    INSERT temp11 INTO TABLE temp10.
    temp11-name = `arktx`.
    temp11-title = `Material`.
    temp11-width = 0.
    temp11-align = `L`.
    INSERT temp11 INTO TABLE temp10.
    temp65-t_column = temp10.
    INSERT temp65 INTO TABLE temp64.
    ms_form-t_element = temp64.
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
    DATA temp66 TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_field.
    FIELD-SYMBOLS <temp12> LIKE LINE OF lt_field.
    DATA temp13 LIKE sy-tabix.
    DATA temp67 TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_field.
    FIELD-SYMBOLS <temp14> LIKE LINE OF lt_field.
    DATA temp15 LIKE sy-tabix.
    DATA temp68 TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_field.
    FIELD-SYMBOLS <temp16> LIKE LINE OF lt_field.
    DATA temp17 LIKE sy-tabix.
    DATA temp69 TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_field.
    FIELD-SYMBOLS <temp18> LIKE LINE OF lt_field.
    DATA temp19 LIKE sy-tabix.
    lt_field = zabapdoc_cl_adoc_pdf_form=>fields( ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 7 act = lines( lt_field ) ).
    CLEAR temp66.
    temp66-path = `NAME`.
    temp66-kind = `VALUE`.
    temp13 = sy-tabix.
    READ TABLE lt_field INDEX 1 ASSIGNING <temp12>.
    sy-tabix = temp13.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
        exp = temp66
        act = <temp12> ).
    " a structure is a level of the path, not a field of its own
    CLEAR temp67.
    temp67-path = `HEAD-CITY`.
    temp67-kind = `VALUE`.
    temp15 = sy-tabix.
    READ TABLE lt_field INDEX 3 ASSIGNING <temp14>.
    sy-tabix = temp15.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
        exp = temp67
        act = <temp14> ).
    " a table, then one row per component of its rows
    CLEAR temp68.
    temp68-path = `T_ITEMS`.
    temp68-kind = `TABLE`.
    temp17 = sy-tabix.
    READ TABLE lt_field INDEX 4 ASSIGNING <temp16>.
    sy-tabix = temp17.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
        exp = temp68
        act = <temp16> ).
    CLEAR temp69.
    temp69-path = `TEXT`.
    temp69-kind = `COLUMN`.
    temp69-parent = `T_ITEMS`.
    temp19 = sy-tabix.
    READ TABLE lt_field INDEX 6 ASSIGNING <temp18>.
    sy-tabix = temp19.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
        exp = temp69
        act = <temp18> ).
    " a text has no fields
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_form=>fields( `text` ) ).
  ENDMETHOD.

  METHOD fields_of_an_object.
    DATA lo_demo TYPE REF TO zabapdoc_cl_adoc_pdf_demo.
    DATA lt_field TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_field.
    DATA temp18 TYPE xsdboolean.
    DATA temp1 LIKE sy-subrc.
    DATA temp19 TYPE xsdboolean.
    DATA temp2 LIKE sy-subrc.
    DATA temp21 TYPE xsdboolean.
    DATA temp3 LIKE sy-subrc.
    DATA temp22 TYPE xsdboolean.
    DATA temp4 LIKE sy-subrc.
    DATA lt_local TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_field.
    DATA temp20 TYPE REF TO lcl_data.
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
    temp19 = boolc( temp2 = 0 ).
    cl_abap_unit_assert=>assert_true( temp19 ).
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
    CREATE OBJECT temp20 TYPE lcl_data.
    lt_local = zabapdoc_cl_adoc_pdf_form=>fields( temp20 ).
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
    FIELD-SYMBOLS <temp70> LIKE LINE OF lo_demo->t_items.
    DATA temp71 LIKE sy-tabix.
    FIELD-SYMBOLS <temp72> LIKE LINE OF lo_demo->t_items.
    DATA temp73 LIKE sy-tabix.
    FIELD-SYMBOLS <temp74> LIKE LINE OF lo_demo->t_items.
    DATA temp75 LIKE sy-tabix.
    li_data = zabapdoc_cl_adoc_pdf_form=>data_sample( zabapdoc_cl_adoc_pdf_context=>rtti_get_ref_type_name( lo_demo ) ).
    cl_abap_unit_assert=>assert_bound( li_data ).
    " the class sets nothing: a text shows its name, a table has three rows
    cl_abap_unit_assert=>assert_equals( exp = `NAME in CITY`
                                        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{NAME} in {ADDRESS-CITY}`
                                                                                  data = li_data ) ).
    lo_demo ?= li_data.
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( lo_demo->t_items ) ).
    temp71 = sy-tabix.
    READ TABLE lo_demo->t_items INDEX 2 ASSIGNING <temp70>.
    sy-tabix = temp71.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 20 act = <temp70>-posnr ).
    temp73 = sy-tabix.
    READ TABLE lo_demo->t_items INDEX 2 ASSIGNING <temp72>.
    sy-tabix = temp73.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `MATNR 2` act = <temp72>-matnr ).
    temp75 = sy-tabix.
    READ TABLE lo_demo->t_items INDEX 3 ASSIGNING <temp74>.
    sy-tabix = temp75.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `37.50` act = |{ <temp74>-lfimg }| ).
  ENDMETHOD.

  METHOD data_sample_refused.
    " a class that is no data class, a name that is no class, no name
    DATA lt_name TYPE string_table.
    DATA lo_writer TYPE REF TO zabapdoc_cl_adoc_pdf_writer.
    DATA li_data   TYPE REF TO zabapdoc_if_adoc_pdf_data.
    DATA temp76 TYPE string_table.
    DATA lv_name LIKE LINE OF lt_name.
    CLEAR temp76.
    INSERT zabapdoc_cl_adoc_pdf_context=>rtti_get_ref_type_name( lo_writer ) INTO TABLE temp76.
    INSERT zabapdoc_cl_adoc_pdf_context=>rtti_get_ref_type_name( li_data ) INTO TABLE temp76.
    INSERT `ZABAPDOC_NO_SUCH_CLASS` INTO TABLE temp76.
    INSERT `` INTO TABLE temp76.
    lt_name = temp76.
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
    DATA temp78 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp79 LIKE LINE OF temp78.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    ms_form-data_class = zabapdoc_cl_adoc_pdf_context=>rtti_get_ref_type_name( lo_demo ).
    CLEAR temp78.
    temp79-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp79-text = `Order {BSTNK}`.
    INSERT temp79 INTO TABLE temp78.
    ms_form-t_element = temp78.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                     data = zabapdoc_cl_adoc_pdf_form=>data_sample( ms_form-data_class ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `Order BSTNK` ) ).
  ENDMETHOD.

  METHOD items.
      DATA temp80 TYPE ltcl_form=>ty_s_item.
    CLEAR ms_data-t_items.
    DO val TIMES.
      CLEAR temp80.
      temp80-pos = sy-index.
      temp80-text = `Nut`.
      INSERT temp80 INTO TABLE ms_data-t_items.
    ENDDO.
  ENDMETHOD.

  METHOD absolute_text_position.
    DATA temp81 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp82 LIKE LINE OF temp81.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    " an element of an absolute form stands at its position without being
    " marked as fixed - the same line fixed_text_position expects
    ms_form-absolute = abap_true.
    CLEAR temp81.
    temp82-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp82-x = 10.
    temp82-y = 30.
    temp82-text = `No. {NUMBER}`.
    INSERT temp82 INTO TABLE temp81.
    ms_form-t_element = temp81.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                     data = ms_data ).
    cl_abap_unit_assert=>assert_equals(
        exp = |BT /F1 10 Tf 28.346 749.671 Td { lo_pdf->font( `Helvetica` )->encode( `No. 4711` ) } Tj ET|
        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD absolute_has_no_flow.
    DATA temp83 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp84 LIKE LINE OF temp83.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    " a space and a page break mean nothing on a canvas
    ms_form-absolute = abap_true.
    CLEAR temp83.
    CLEAR temp84.
    temp84-type = zabapdoc_cl_adoc_pdf_form=>cs_type-spacer.
    temp84-h = 50.
    INSERT temp84 INTO TABLE temp83.
    CLEAR temp84.
    temp84-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    INSERT temp84 INTO TABLE temp83.
    CLEAR temp84.
    temp84-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp84-x = 10.
    temp84-y = 30.
    temp84-text = `Here`.
    INSERT temp84 INTO TABLE temp83.
    ms_form-t_element = temp83.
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
    DATA temp85 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp86 LIKE LINE OF temp85.
    DATA lt_column LIKE temp85.
    DATA ls_flow LIKE ms_form.
    DATA temp87 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp88 LIKE LINE OF temp87.
    DATA lo_flow TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp89 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp90 LIKE LINE OF temp89.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    FIELD-SYMBOLS <temp91> LIKE LINE OF ms_form-t_element.
    DATA temp92 LIKE sy-tabix.
    DATA lv_content TYPE string.
    DATA temp31 TYPE xsdboolean.
    DATA temp32 TYPE xsdboolean.
    CLEAR temp85.
    temp86-name = `pos`.
    temp86-title = `Pos`.
    temp86-width = 20.
    temp86-align = `R`.
    INSERT temp86 INTO TABLE temp85.
    temp86-name = `text`.
    temp86-title = `Item`.
    temp86-width = 0.
    temp86-align = `L`.
    INSERT temp86 INTO TABLE temp85.
    lt_column = temp85.

    ls_flow = ms_form.
    ls_flow-margin_left = 30.
    CLEAR temp87.
    CLEAR temp88.
    temp88-type = zabapdoc_cl_adoc_pdf_form=>cs_type-spacer.
    temp88-h = 80.
    INSERT temp88 INTO TABLE temp87.
    CLEAR temp88.
    temp88-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp88-source = `t_items`.
    temp88-t_column = lt_column.
    INSERT temp88 INTO TABLE temp87.
    ls_flow-t_element = temp87.
    lo_flow = zabapdoc_cl_adoc_pdf_form=>build( val  = ls_flow
                                                      data = ms_data ).

    " without a width it ends at the right margin of the form
    ms_form-absolute = abap_true.
    CLEAR temp89.
    temp90-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp90-x = 30.
    temp90-y = 100.
    temp90-h = 20.
    temp90-source = `t_items`.
    temp90-t_column = lt_column.
    INSERT temp90 INTO TABLE temp89.
    ms_form-t_element = temp89.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                     data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = lo_flow->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).

    " 100 mm wide: 20 mm for the first column, 80 mm (226.772 points) for
    " the second, which starts 50 mm (141.732 points) from the left. The
    " header row is 18.5 points high, its top edge 100 mm from the top
    temp92 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp91>.
    sy-tabix = temp92.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp91>-w = 100.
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
    DATA temp93 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp94 LIKE LINE OF temp93.
    DATA lt_column LIKE temp93.
    DATA temp95 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp96 LIKE LINE OF temp95.
    DATA lo_low TYPE REF TO zabapdoc_cl_adoc_pdf.
    FIELD-SYMBOLS <temp97> LIKE LINE OF ms_form-t_element.
    DATA temp98 LIKE sy-tabix.
    FIELD-SYMBOLS <temp99> LIKE LINE OF ms_form-t_element.
    DATA temp100 LIKE sy-tabix.
    DATA lo_high TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp33 TYPE xsdboolean.
    DATA lo_empty TYPE REF TO zabapdoc_cl_adoc_pdf.
    CLEAR temp93.
    temp94-name = `pos`.
    temp94-title = `Pos`.
    temp94-width = 20.
    temp94-align = `R`.
    INSERT temp94 INTO TABLE temp93.
    temp94-name = `text`.
    temp94-title = `Item`.
    temp94-width = 0.
    temp94-align = `L`.
    INSERT temp94 INTO TABLE temp93.
    lt_column = temp93.

    ms_form-absolute = abap_true.
    CLEAR temp95.
    CLEAR temp96.
    temp96-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp96-x = 20.
    temp96-y = 115.
    temp96-text = `Below`.
    INSERT temp96 INTO TABLE temp95.
    CLEAR temp96.
    temp96-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp96-x = 150.
    temp96-y = 102.
    temp96-text = `Beside`.
    INSERT temp96 INTO TABLE temp95.
    CLEAR temp96.
    temp96-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp96-x = 20.
    temp96-y = 100.
    temp96-w = 100.
    temp96-h = 10.
    temp96-source = `t_items`.
    temp96-t_column = lt_column.
    INSERT temp96 INTO TABLE temp95.
    ms_form-t_element = temp95.
    lo_low = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                     data = ms_data ).

    temp98 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp97>.
    sy-tabix = temp98.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp97>-y = 135.
    temp100 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 3 ASSIGNING <temp99>.
    sy-tabix = temp100.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp99>-h = 30.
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
    DATA temp101 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp102 LIKE LINE OF temp101.
    DATA temp21 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp22 LIKE LINE OF temp21.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_last TYPE i.
    DATA temp34 TYPE xsdboolean.
    " a table that goes on on the next page takes what is below it along
    items( 80 ).
    ms_form-absolute = abap_true.
    CLEAR temp101.
    CLEAR temp102.
    temp102-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp102-x = 20.
    temp102-y = 30.
    temp102-text = `Above`.
    INSERT temp102 INTO TABLE temp101.
    CLEAR temp102.
    temp102-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp102-x = 20.
    temp102-y = 115.
    temp102-text = `Below`.
    INSERT temp102 INTO TABLE temp101.
    CLEAR temp102.
    temp102-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp102-x = 20.
    temp102-y = 100.
    temp102-w = 100.
    temp102-h = 10.
    temp102-source = `t_items`.
    CLEAR temp21.
    temp22-name = `pos`.
    temp22-title = `Pos`.
    temp22-width = 20.
    temp22-align = `R`.
    INSERT temp22 INTO TABLE temp21.
    temp102-t_column = temp21.
    INSERT temp102 INTO TABLE temp101.
    ms_form-t_element = temp101.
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
    DATA temp103 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp104 LIKE LINE OF temp103.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA ls_fixed TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp105 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp106 LIKE LINE OF temp105.
    DATA lo_fixed TYPE REF TO zabapdoc_cl_adoc_pdf.
    FIELD-SYMBOLS <temp107> LIKE LINE OF ms_form-t_element.
    DATA temp108 LIKE sy-tabix.
    FIELD-SYMBOLS <temp109> LIKE LINE OF ms_form-t_element.
    DATA temp110 LIKE sy-tabix.
    FIELD-SYMBOLS <temp111> LIKE LINE OF ls_fixed-t_element.
    DATA temp112 LIKE sy-tabix.
    " 14.4 points: a line is 6.35 mm high, four lines 25.4 mm. The text is
    " drawn 5 mm high: what stands below it keeps its distance to where
    " its lines end, what stands beside it stays where it is
    ms_form-absolute = abap_true.
    CLEAR temp103.
    CLEAR temp104.
    temp104-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp104-x = 20.
    temp104-y = 60.
    temp104-text = `Below`.
    INSERT temp104 INTO TABLE temp103.
    CLEAR temp104.
    temp104-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp104-x = 150.
    temp104-y = 52.
    temp104-text = `Beside`.
    INSERT temp104 INTO TABLE temp103.
    CLEAR temp104.
    temp104-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp104-x = 20.
    temp104-y = 50.
    temp104-h = 5.
    temp104-size = `14.4`.
    temp104-text = |A\nB\nC\nD|.
    INSERT temp104 INTO TABLE temp103.
    ms_form-t_element = temp103.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).

    ls_fixed = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp105.
    CLEAR temp106.
    temp106-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp106-fixed = abap_true.
    temp106-x = 20.
    temp106-y = 50.
    temp106-size = `14.4`.
    temp106-text = |A\nB\nC\nD|.
    INSERT temp106 INTO TABLE temp105.
    CLEAR temp106.
    temp106-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp106-fixed = abap_true.
    temp106-x = 150.
    temp106-y = 52.
    temp106-text = `Beside`.
    INSERT temp106 INTO TABLE temp105.
    CLEAR temp106.
    temp106-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp106-fixed = abap_true.
    temp106-x = 20.
    temp106-y = `80.4`.
    temp106-text = `Below`.
    INSERT temp106 INTO TABLE temp105.
    ls_fixed-t_element = temp105.
    lo_fixed = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed ).
    cl_abap_unit_assert=>assert_equals( exp = lo_fixed->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).

    " drawn high enough, nothing moves
    temp108 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 3 ASSIGNING <temp107>.
    sy-tabix = temp108.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp107>-h = 30.
    temp110 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp109>.
    sy-tabix = temp110.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp109>-y = 85.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    temp112 = sy-tabix.
    READ TABLE ls_fixed-t_element INDEX 3 ASSIGNING <temp111>.
    sy-tabix = temp112.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp111>-y = 85.
    lo_fixed = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed ).
    cl_abap_unit_assert=>assert_equals( exp = lo_fixed->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD absolute_text_next_page.
    DATA temp113 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp114 LIKE LINE OF temp113.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA ls_fixed TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp115 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp116 LIKE LINE OF temp115.
    DATA lo_fixed TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp117 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp118 LIKE LINE OF temp117.
    " from 250 mm on, four lines of 6.35 mm fit above the bottom margin at
    " 277 mm; the other four go on at the top margin of the next page, and
    " what stood 5 mm below the text follows them at that distance
    ms_form-absolute = abap_true.
    CLEAR temp113.
    CLEAR temp114.
    temp114-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp114-x = 20.
    temp114-y = 250.
    temp114-h = 5.
    temp114-size = `14.4`.
    temp114-text = |A\nB\nC\nD\nE\nF\nG\nH|.
    INSERT temp114 INTO TABLE temp113.
    CLEAR temp114.
    temp114-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp114-x = 20.
    temp114-y = 260.
    temp114-text = `Below`.
    INSERT temp114 INTO TABLE temp113.
    ms_form-t_element = temp113.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lo_pdf->page_count( ) ).

    ls_fixed = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp115.
    temp116-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp116-fixed = abap_true.
    temp116-x = 20.
    temp116-y = 250.
    temp116-size = `14.4`.
    temp116-text = |A\nB\nC\nD|.
    INSERT temp116 INTO TABLE temp115.
    ls_fixed-t_element = temp115.
    lo_fixed = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed ).
    cl_abap_unit_assert=>assert_equals( exp = lo_fixed->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).

    CLEAR temp117.
    CLEAR temp118.
    temp118-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp118-fixed = abap_true.
    temp118-x = 20.
    temp118-y = 20.
    temp118-size = `14.4`.
    temp118-text = |E\nF\nG\nH|.
    INSERT temp118 INTO TABLE temp117.
    CLEAR temp118.
    temp118-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp118-fixed = abap_true.
    temp118-x = 20.
    temp118-y = `50.4`.
    temp118-text = `Below`.
    INSERT temp118 INTO TABLE temp117.
    ls_fixed-t_element = temp117.
    lo_fixed = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed ).
    cl_abap_unit_assert=>assert_equals( exp = lo_fixed->page( 1 )->content( )
                                        act = lo_pdf->page( 2 )->content( ) ).
  ENDMETHOD.

  METHOD absolute_page_break.
    DATA temp119 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp120 LIKE LINE OF temp119.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA ls_fixed TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp121 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp122 LIKE LINE OF temp121.
    DATA temp123 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp124 LIKE LINE OF temp123.
    DATA temp125 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp126 LIKE LINE OF temp125.
    " what stands at the y of a page break and below it is on the next
    " page, from the top margin on - at the distance it has to the break
    ms_form-absolute = abap_true.
    CLEAR temp119.
    CLEAR temp120.
    temp120-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp120-x = 20.
    temp120-y = 30.
    temp120-text = `Above`.
    INSERT temp120 INTO TABLE temp119.
    CLEAR temp120.
    temp120-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    temp120-y = 100.
    INSERT temp120 INTO TABLE temp119.
    CLEAR temp120.
    temp120-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp120-x = 20.
    temp120-y = 100.
    temp120-text = `Top`.
    INSERT temp120 INTO TABLE temp119.
    CLEAR temp120.
    temp120-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp120-x = 20.
    temp120-y = 130.
    temp120-text = `Below`.
    INSERT temp120 INTO TABLE temp119.
    CLEAR temp120.
    temp120-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    temp120-y = 200.
    INSERT temp120 INTO TABLE temp119.
    CLEAR temp120.
    temp120-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp120-x = 20.
    temp120-y = 210.
    temp120-text = `Third`.
    INSERT temp120 INTO TABLE temp119.
    ms_form-t_element = temp119.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lo_pdf->page_count( ) ).

    ls_fixed = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp121.
    temp122-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp122-fixed = abap_true.
    temp122-x = 20.
    temp122-y = 30.
    temp122-text = `Above`.
    INSERT temp122 INTO TABLE temp121.
    ls_fixed-t_element = temp121.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed )->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).
    CLEAR temp123.
    temp124-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp124-fixed = abap_true.
    temp124-x = 20.
    temp124-y = 20.
    temp124-text = `Top`.
    INSERT temp124 INTO TABLE temp123.
    temp124-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp124-fixed = abap_true.
    temp124-x = 20.
    temp124-y = 50.
    temp124-text = `Below`.
    INSERT temp124 INTO TABLE temp123.
    ls_fixed-t_element = temp123.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed )->page( 1 )->content( )
                                        act = lo_pdf->page( 2 )->content( ) ).
    CLEAR temp125.
    temp126-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp126-fixed = abap_true.
    temp126-x = 20.
    temp126-y = 30.
    temp126-text = `Third`.
    INSERT temp126 INTO TABLE temp125.
    ls_fixed-t_element = temp125.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed )->page( 1 )->content( )
                                        act = lo_pdf->page( 3 )->content( ) ).
  ENDMETHOD.

  METHOD every_page_numbers.
    DATA temp127 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp128 LIKE LINE OF temp127.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lt_unknown TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    FIELD-SYMBOLS <temp129> LIKE LINE OF lt_unknown.
    DATA temp130 LIKE sy-tabix.
    " a text on every page knows the numbers of the pages, as a header
    " does - with data and without, and the check does not miss them
    ms_form-absolute = abap_true.
    CLEAR temp127.
    CLEAR temp128.
    temp128-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp128-every_page = abap_true.
    temp128-x = 150.
    temp128-y = 10.
    temp128-text = `{NAME} {page}/{pages}`.
    INSERT temp128 INTO TABLE temp127.
    CLEAR temp128.
    temp128-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp128-x = 20.
    temp128-y = 30.
    temp128-text = `{page}`.
    INSERT temp128 INTO TABLE temp127.
    CLEAR temp128.
    temp128-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    temp128-y = 100.
    INSERT temp128 INTO TABLE temp127.
    ms_form-t_element = temp127.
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
    temp130 = sy-tabix.
    READ TABLE lt_unknown INDEX 1 ASSIGNING <temp129>.
    sy-tabix = temp130.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = <temp129>-element ).
  ENDMETHOD.

  METHOD every_page_some_pages.
    DATA temp131 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp132 LIKE LINE OF temp131.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_shown TYPE string.
    " of the elements of every page: one for the first page, one for the
    " others, one for the last, one for all
    ms_form-absolute = abap_true.
    CLEAR temp131.
    CLEAR temp132.
    temp132-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp132-every_page = abap_true.
    temp132-pages = `FIRST`.
    temp132-x = 20.
    temp132-y = 10.
    temp132-text = `Letter`.
    INSERT temp132 INTO TABLE temp131.
    CLEAR temp132.
    temp132-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp132-every_page = abap_true.
    temp132-pages = `following`.
    temp132-x = 20.
    temp132-y = 10.
    temp132-text = `Page`.
    INSERT temp132 INTO TABLE temp131.
    CLEAR temp132.
    temp132-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp132-every_page = abap_true.
    temp132-pages = `LAST`.
    temp132-x = 20.
    temp132-y = 280.
    temp132-text = `End`.
    INSERT temp132 INTO TABLE temp131.
    CLEAR temp132.
    temp132-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp132-every_page = abap_true.
    temp132-x = 100.
    temp132-y = 10.
    temp132-text = `All`.
    INSERT temp132 INTO TABLE temp131.
    CLEAR temp132.
    temp132-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    temp132-y = 100.
    INSERT temp132 INTO TABLE temp131.
    CLEAR temp132.
    temp132-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    temp132-y = 200.
    INSERT temp132 INTO TABLE temp131.
    ms_form-t_element = temp131.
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
    DATA temp133 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp134 LIKE LINE OF temp133.
    DATA lv_content TYPE string.
    " dashes of 2 mm, 5.669 points, and a solid line after them
    ms_form-absolute = abap_true.
    CLEAR temp133.
    CLEAR temp134.
    temp134-type = zabapdoc_cl_adoc_pdf_form=>cs_type-line.
    temp134-x = 20.
    temp134-y = 30.
    temp134-w = 100.
    temp134-dash = 2.
    INSERT temp134 INTO TABLE temp133.
    CLEAR temp134.
    temp134-type = zabapdoc_cl_adoc_pdf_form=>cs_type-rect.
    temp134-x = 20.
    temp134-y = 40.
    temp134-w = 100.
    temp134-h = 10.
    temp134-dash = 1.
    INSERT temp134 INTO TABLE temp133.
    CLEAR temp134.
    temp134-type = zabapdoc_cl_adoc_pdf_form=>cs_type-line.
    temp134-x = 20.
    temp134-y = 60.
    temp134-w = 100.
    INSERT temp134 INTO TABLE temp133.
    ms_form-t_element = temp133.
    lv_content = zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = lv_content sub = `[5.669 5.669] 0 d` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = lv_content sub = `[2.835 2.835] 0 d` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = count( val = lv_content sub = `[] 0 d` ) ).
  ENDMETHOD.

  METHOD leading_of_a_text.
    DATA temp135 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp136 LIKE LINE OF temp135.
    DATA lv_content TYPE string.
    DATA temp137 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp138 LIKE LINE OF temp137.
    " two lines of 14.4 points, 36 points apart instead of 18: 12.7 mm
    ms_form-absolute = abap_true.
    CLEAR temp135.
    temp136-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp136-x = 20.
    temp136-y = 30.
    temp136-size = `14.4`.
    temp136-leading = `2.5`.
    temp136-text = |A\nB|.
    INSERT temp136 INTO TABLE temp135.
    ms_form-t_element = temp135.
    lv_content = zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 )->content( ).
    CLEAR temp137.
    temp138-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp138-x = 20.
    temp138-y = 30.
    temp138-size = `14.4`.
    temp138-text = `A`.
    INSERT temp138 INTO TABLE temp137.
    temp138-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp138-x = 20.
    temp138-y = `42.7`.
    temp138-size = `14.4`.
    temp138-text = `B`.
    INSERT temp138 INTO TABLE temp137.
    ms_form-t_element = temp137.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 )->content( )
                                        act = lv_content ).
  ENDMETHOD.

  METHOD condition_flow.
    DATA temp139 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp140 LIKE LINE OF temp139.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_without TYPE REF TO zabapdoc_cl_adoc_pdf.
    CLEAR temp139.
    temp140-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp140-text = `Name`.
    temp140-condition = `NAME`.
    INSERT temp140 INTO TABLE temp139.
    temp140-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp140-text = `City`.
    temp140-condition = `head.city`.
    INSERT temp140 INTO TABLE temp139.
    temp140-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp140-text = `Items`.
    temp140-condition = `T_ITEMS`.
    INSERT temp140 INTO TABLE temp139.
    temp140-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp140-text = `No items`.
    temp140-condition = `!T_ITEMS`.
    INSERT temp140 INTO TABLE temp139.
    temp140-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp140-text = `Unknown`.
    temp140-condition = `NONE`.
    INSERT temp140 INTO TABLE temp139.
    temp140-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp140-text = `Not unknown`.
    temp140-condition = `! NONE`.
    INSERT temp140 INTO TABLE temp139.
    ms_form-t_element = temp139.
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
    DATA temp141 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp142 LIKE LINE OF temp141.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA ls_fixed TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp143 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp144 LIKE LINE OF temp143.
    ms_form-absolute = abap_true.
    CLEAR temp141.
    CLEAR temp142.
    temp142-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp142-x = 20.
    temp142-y = 30.
    temp142-text = `Name`.
    temp142-condition = `NAME`.
    INSERT temp142 INTO TABLE temp141.
    CLEAR temp142.
    temp142-type = zabapdoc_cl_adoc_pdf_form=>cs_type-rect.
    temp142-x = 20.
    temp142-y = 40.
    temp142-w = 10.
    temp142-h = 10.
    temp142-condition = `!NAME`.
    INSERT temp142 INTO TABLE temp141.
    CLEAR temp142.
    temp142-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp142-x = 20.
    temp142-y = 50.
    temp142-text = `Every`.
    temp142-every_page = abap_true.
    temp142-condition = `NONE`.
    INSERT temp142 INTO TABLE temp141.
    ms_form-t_element = temp141.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                     data = ms_data ).
    ls_fixed = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp143.
    temp144-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp144-fixed = abap_true.
    temp144-x = 20.
    temp144-y = 30.
    temp144-text = `Name`.
    INSERT temp144 INTO TABLE temp143.
    ls_fixed-t_element = temp143.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed )->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD hidden_is_not_printed.
    DATA temp145 TYPE ltcl_form=>ty_s_item.
    DATA temp146 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp147 LIKE LINE OF temp146.
    DATA ls_without LIKE ms_form.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_text TYPE string.
    DATA temp35 TYPE xsdboolean.
    DATA temp36 TYPE xsdboolean.
    DATA ls_drawn TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp148> LIKE LINE OF ls_drawn-t_element.
    DATA temp149 LIKE sy-tabix.
    DATA ls_shown LIKE ls_drawn.
    CLEAR temp145.
    temp145-pos = 30.
    INSERT temp145 INTO TABLE ms_data-t_items.
    CLEAR temp146.
    CLEAR temp147.
    temp147-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp147-text = `Before`.
    INSERT temp147 INTO TABLE temp146.
    CLEAR temp147.
    temp147-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp147-text = `Hidden`.
    temp147-hidden = abap_true.
    INSERT temp147 INTO TABLE temp146.
    CLEAR temp147.
    temp147-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp147-text = `With a condition`.
    temp147-hidden = abap_true.
    temp147-condition = `NAME`.
    INSERT temp147 INTO TABLE temp146.
    CLEAR temp147.
    temp147-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp147-fixed = abap_true.
    temp147-x = 20.
    temp147-y = 200.
    temp147-text = `Fixed`.
    temp147-hidden = abap_true.
    INSERT temp147 INTO TABLE temp146.
    CLEAR temp147.
    temp147-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp147-name = `item`.
    temp147-source = `t_items`.
    INSERT temp147 INTO TABLE temp146.
    CLEAR temp147.
    temp147-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp147-block = `item`.
    temp147-text = `Item {POS}`.
    INSERT temp147 INTO TABLE temp146.
    CLEAR temp147.
    temp147-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp147-block = `item`.
    temp147-text = `Of the block`.
    temp147-hidden = abap_true.
    INSERT temp147 INTO TABLE temp146.
    CLEAR temp147.
    temp147-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp147-text = `After`.
    INSERT temp147 INTO TABLE temp146.
    ms_form-t_element = temp146.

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
    temp149 = sy-tabix.
    READ TABLE ls_drawn-t_element INDEX 2 ASSIGNING <temp148>.
    sy-tabix = temp149.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_true( <temp148>-hidden ).
    ls_shown = ls_drawn.
    DELETE ls_shown-t_element WHERE hidden = abap_true.
    cl_abap_unit_assert=>assert_equals(
        exp = zabapdoc_cl_adoc_pdf_form=>build( val  = ls_shown
                                                data = ms_data )->page( 1 )->content( )
        act = zabapdoc_cl_adoc_pdf_form=>build( val  = ls_drawn
                                                data = ms_data )->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD repeat_flow.
    DATA temp150 TYPE ltcl_form=>ty_s_item.
    DATA temp151 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp152 LIKE LINE OF temp151.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA ls_flow TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp153 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp154 LIKE LINE OF temp153.
    CLEAR temp150.
    temp150-pos = 30.
    INSERT temp150 INTO TABLE ms_data-t_items.
    CLEAR temp151.
    CLEAR temp152.
    temp152-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp152-text = `Before`.
    INSERT temp152 INTO TABLE temp151.
    CLEAR temp152.
    temp152-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp152-name = `item`.
    temp152-source = `t_items`.
    INSERT temp152 INTO TABLE temp151.
    CLEAR temp152.
    temp152-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp152-text = `After`.
    INSERT temp152 INTO TABLE temp151.
    CLEAR temp152.
    temp152-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp152-block = `ITEM`.
    temp152-text = `Item {POS}: {TEXT} for {NAME}`.
    INSERT temp152 INTO TABLE temp151.
    CLEAR temp152.
    temp152-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp152-block = `item`.
    temp152-text = `({TEXT})`.
    temp152-condition = `TEXT`.
    INSERT temp152 INTO TABLE temp151.
    ms_form-t_element = temp151.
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
    CLEAR temp153.
    temp154-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp154-text = `Before`.
    INSERT temp154 INTO TABLE temp153.
    temp154-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp154-text = `Item 10: Nut for Ada`.
    INSERT temp154 INTO TABLE temp153.
    temp154-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp154-text = `(Nut)`.
    INSERT temp154 INTO TABLE temp153.
    temp154-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp154-text = `Item 20: Bolt for Ada`.
    INSERT temp154 INTO TABLE temp153.
    temp154-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp154-text = `(Bolt)`.
    INSERT temp154 INTO TABLE temp153.
    temp154-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp154-text = `Item 30:  for Ada`.
    INSERT temp154 INTO TABLE temp153.
    temp154-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp154-text = `After`.
    INSERT temp154 INTO TABLE temp153.
    ls_flow-t_element = temp153.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>build( ls_flow )->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD repeat_option_of_the_form.
    " the currency and the unit of the rows are fields of the form's data,
    " as the currency of the items of an order is: a format in a block
    " finds them there, as a plain placeholder is found there
    TYPES ty_p2 TYPE p LENGTH 16 DECIMALS 2.
    TYPES ty_p0 TYPE p LENGTH 16 DECIMALS 0.
    TYPES:
      BEGIN OF ty_s_row,
        netwr TYPE p LENGTH 8 DECIMALS 2,
        menge TYPE p LENGTH 8 DECIMALS 3,
        meins TYPE c LENGTH 3,
      END OF ty_s_row.
    TYPES:
      BEGIN OF ty_s_order,
        waers   TYPE c LENGTH 5,
        meins   TYPE c LENGTH 3,
        t_items TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY,
      END OF ty_s_order.
    DATA ls_order TYPE ty_s_order.
    DATA temp155 TYPE ty_s_order-t_items.
    DATA temp156 LIKE LINE OF temp155.
    DATA temp157 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp158 LIKE LINE OF temp157.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp159 TYPE ty_p2.
    DATA temp160 TYPE ty_p2.
    DATA temp161 TYPE ty_p0.
    DATA temp162 TYPE ty_p2.
    DATA temp163 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp164 LIKE LINE OF temp163.
    DATA temp165 TYPE ty_p2.

    ls_order-waers = `EUR`.
    ls_order-meins = `KG`.
    CLEAR temp155.
    temp156-netwr = '1234.50'.
    temp156-menge = 3.
    temp156-meins = `PC`.
    INSERT temp156 INTO TABLE temp155.
    ls_order-t_items = temp155.
    CLEAR temp157.
    CLEAR temp158.
    temp158-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp158-name = `item`.
    temp158-source = `T_ITEMS`.
    INSERT temp158 INTO TABLE temp157.
    CLEAR temp158.
    temp158-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp158-block = `item`.
    temp158-text = `{NETWR:amount:WAERS}`.
    INSERT temp158 INTO TABLE temp157.
    CLEAR temp158.
    temp158-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp158-block = `item`.
    temp158-text = `{MENGE:quantity:MEINS}`.
    INSERT temp158 INTO TABLE temp157.
    CLEAR temp158.
    temp158-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp158-block = `item`.
    temp158-text = `{NETWR:amount:USD}`.
    INSERT temp158 INTO TABLE temp157.
    ms_form-t_element = temp157.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                     data = ls_order ).
    temp159 = '1234.50'.
    cl_abap_unit_assert=>assert_equals(
        exp = 0
        act = shown( pdf = lo_pdf page = 1 text = |{ temp159 NUMBER = USER } WAERS| ) ).
    temp160 = '1234.50'.
    cl_abap_unit_assert=>assert_equals(
        exp = 1
        act = shown( pdf = lo_pdf page = 1 text = |{ temp160 NUMBER = USER } EUR| ) ).
    temp161 = 3.
    cl_abap_unit_assert=>assert_equals(
        exp = 1
        act = shown( pdf = lo_pdf page = 1 text = |{ temp161 NUMBER = USER } PC| ) ).
    temp162 = '1234.50'.
    cl_abap_unit_assert=>assert_equals(
        exp = 1
        act = shown( pdf = lo_pdf page = 1 text = |{ temp162 NUMBER = USER } USD| ) ).

    " and at a fixed place, on a canvas
    ms_form-absolute = abap_true.
    CLEAR temp163.
    CLEAR temp164.
    temp164-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp164-name = `rows`.
    temp164-x = 20.
    temp164-y = 100.
    temp164-h = 10.
    temp164-source = `T_ITEMS`.
    INSERT temp164 INTO TABLE temp163.
    CLEAR temp164.
    temp164-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp164-block = `rows`.
    temp164-x = 0.
    temp164-y = 0.
    temp164-w = 100.
    temp164-text = `{NETWR:amount:WAERS}`.
    INSERT temp164 INTO TABLE temp163.
    ms_form-t_element = temp163.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                               data = ls_order ).
    temp165 = '1234.50'.
    cl_abap_unit_assert=>assert_equals(
        exp = 1
        act = shown( pdf = lo_pdf page = 1 text = |{ temp165 NUMBER = USER } EUR| ) ).
  ENDMETHOD.

  METHOD repeat_flow_without_data.
    DATA temp166 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp167 LIKE LINE OF temp166.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    CLEAR temp166.
    CLEAR temp167.
    temp167-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp167-name = `item`.
    temp167-source = `T_ITEMS`.
    INSERT temp167 INTO TABLE temp166.
    CLEAR temp167.
    temp167-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp167-block = `item`.
    temp167-text = `Item {POS}`.
    INSERT temp167 INTO TABLE temp166.
    ms_form-t_element = temp166.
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
    DATA temp168 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp169 LIKE LINE OF temp168.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA ls_fixed TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp170 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp171 LIKE LINE OF temp170.
    " a block of 10 mm per row from 100 mm on; its elements are placed
    " from the top of the block. What stood 5 mm below the first block
    " follows the last one at that distance
    items( 3 ).
    ms_form-absolute = abap_true.
    CLEAR temp168.
    CLEAR temp169.
    temp169-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp169-x = 20.
    temp169-y = 115.
    temp169-text = `Below`.
    INSERT temp169 INTO TABLE temp168.
    CLEAR temp169.
    temp169-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp169-name = `rows`.
    temp169-x = 20.
    temp169-y = 100.
    temp169-h = 10.
    temp169-source = `T_ITEMS`.
    INSERT temp169 INTO TABLE temp168.
    CLEAR temp169.
    temp169-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp169-block = `rows`.
    temp169-x = 30.
    temp169-y = 2.
    temp169-text = `Item {POS}`.
    INSERT temp169 INTO TABLE temp168.
    ms_form-t_element = temp168.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                     data = ms_data ).

    ls_fixed = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp170.
    temp171-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp171-fixed = abap_true.
    temp171-x = 30.
    temp171-y = 102.
    temp171-text = `Item 1`.
    INSERT temp171 INTO TABLE temp170.
    temp171-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp171-fixed = abap_true.
    temp171-x = 30.
    temp171-y = 112.
    temp171-text = `Item 2`.
    INSERT temp171 INTO TABLE temp170.
    temp171-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp171-fixed = abap_true.
    temp171-x = 30.
    temp171-y = 122.
    temp171-text = `Item 3`.
    INSERT temp171 INTO TABLE temp170.
    temp171-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp171-fixed = abap_true.
    temp171-x = 20.
    temp171-y = 135.
    temp171-text = `Below`.
    INSERT temp171 INTO TABLE temp170.
    ls_fixed-t_element = temp170.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed )->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD repeat_absolute_pages.
    DATA temp172 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp173 LIKE LINE OF temp172.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA ls_fixed TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp174 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp175 LIKE LINE OF temp174.
    DATA lv_first TYPE string.
    " blocks of 10 mm from 100 mm on: 17 fit above the bottom margin at
    " 277 mm, the 18th starts the next page at the top margin
    items( 30 ).
    ms_form-absolute = abap_true.
    CLEAR temp172.
    CLEAR temp173.
    temp173-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp173-name = `rows`.
    temp173-x = 20.
    temp173-y = 100.
    temp173-h = 10.
    temp173-source = `T_ITEMS`.
    INSERT temp173 INTO TABLE temp172.
    CLEAR temp173.
    temp173-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp173-block = `rows`.
    temp173-x = 30.
    temp173-y = 2.
    temp173-text = `Item {POS}`.
    INSERT temp173 INTO TABLE temp172.
    ms_form-t_element = temp172.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                     data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Item 17` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_pdf page = 1 text = `Item 18` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 2 text = `Item 18` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 2 text = `Item 30` ) ).

    ls_fixed = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp174.
    temp175-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp175-fixed = abap_true.
    temp175-x = 30.
    temp175-y = 22.
    temp175-text = `Item 18`.
    INSERT temp175 INTO TABLE temp174.
    ls_fixed-t_element = temp174.
    lv_first = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed )->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = lv_first
                                        act = substring( val = lo_pdf->page( 2 )->content( )
                                                         len = strlen( lv_first ) ) ).
  ENDMETHOD.

  METHOD check_repeat_in_block.
    " a block holds no REPEAT: what is in one is not printed, so it is told
    DATA temp176 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp177 LIKE LINE OF temp176.
    DATA temp178 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    DATA temp179 LIKE LINE OF temp178.
    CLEAR temp176.
    CLEAR temp177.
    temp177-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp177-name = `outer`.
    temp177-source = `T_ITEMS`.
    INSERT temp177 INTO TABLE temp176.
    CLEAR temp177.
    temp177-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp177-name = `inner`.
    temp177-source = `T_ITEMS`.
    temp177-block = `outer`.
    INSERT temp177 INTO TABLE temp176.
    ms_form-t_element = temp176.
    CLEAR temp178.
    temp179-name = `outer`.
    temp179-part = zabapdoc_cl_adoc_pdf_form=>cs_part-block.
    temp179-element = 2.
    temp179-label = `inner`.
    INSERT temp179 INTO TABLE temp178.
    cl_abap_unit_assert=>assert_equals(
        exp = temp178
        act = zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                data = ms_data ) ).
  ENDMETHOD.

  METHOD check_block_and_condition.

    DATA lt_exp TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    DATA temp180 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp181 LIKE LINE OF temp180.
    DATA temp182 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    DATA temp183 LIKE LINE OF temp182.

    " a block names the components of a row - also when the table is
    " empty - and those of the data
    CLEAR ms_data-t_items.
    CLEAR temp180.
    CLEAR temp181.
    temp181-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp181-name = `item`.
    temp181-source = `T_ITEMS`.
    INSERT temp181 INTO TABLE temp180.
    CLEAR temp181.
    temp181-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp181-block = `item`.
    temp181-text = `{POS} {TEXT} {NAME} {PRICE}`.
    temp181-condition = `!TEXT`.
    INSERT temp181 INTO TABLE temp180.
    CLEAR temp181.
    temp181-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp181-block = `lost`.
    temp181-text = `x`.
    INSERT temp181 INTO TABLE temp180.
    CLEAR temp181.
    temp181-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp181-text = `{POS}`.
    temp181-condition = `HEAD-NONE`.
    INSERT temp181 INTO TABLE temp180.
    CLEAR temp181.
    temp181-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp181-name = `bad`.
    temp181-source = `NAME`.
    INSERT temp181 INTO TABLE temp180.
    ms_form-t_element = temp180.
    CLEAR temp182.
    CLEAR temp183.
    temp183-name = `PRICE`.
    temp183-part = zabapdoc_cl_adoc_pdf_form=>cs_part-text.
    temp183-element = 2.
    INSERT temp183 INTO TABLE temp182.
    CLEAR temp183.
    temp183-name = `lost`.
    temp183-part = zabapdoc_cl_adoc_pdf_form=>cs_part-block.
    temp183-element = 3.
    INSERT temp183 INTO TABLE temp182.
    CLEAR temp183.
    temp183-name = `HEAD-NONE`.
    temp183-part = zabapdoc_cl_adoc_pdf_form=>cs_part-condition.
    temp183-element = 4.
    INSERT temp183 INTO TABLE temp182.
    CLEAR temp183.
    temp183-name = `POS`.
    temp183-part = zabapdoc_cl_adoc_pdf_form=>cs_part-text.
    temp183-element = 4.
    INSERT temp183 INTO TABLE temp182.
    CLEAR temp183.
    temp183-name = `NAME`.
    temp183-part = zabapdoc_cl_adoc_pdf_form=>cs_part-source.
    temp183-element = 5.
    temp183-label = `bad`.
    INSERT temp183 INTO TABLE temp182.
    lt_exp = temp182.
    cl_abap_unit_assert=>assert_equals( exp = lt_exp
                                        act = zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                                                data = ms_data ) ).

  ENDMETHOD.

  METHOD table_options.
    DATA temp184 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp185 LIKE LINE OF temp184.
    DATA temp23 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp24 LIKE LINE OF temp23.
    DATA temp3 TYPE string_table.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp37 TYPE xsdboolean.
    DATA temp38 TYPE xsdboolean.
    CLEAR temp184.
    temp185-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp185-source = `T_ITEMS`.
    CLEAR temp23.
    CLEAR temp24.
    temp24-name = `TEXT`.
    temp24-title = `Item`.
    temp24-width = 40.
    INSERT temp24 INTO TABLE temp23.
    CLEAR temp24.
    temp24-name = `POS`.
    temp24-title = `Pos`.
    temp24-width = 20.
    temp24-align = `R`.
    INSERT temp24 INTO TABLE temp23.
    temp185-t_column = temp23.
    CLEAR temp185-options.
    CLEAR temp3.
    INSERT `POS` INTO TABLE temp3.
    temp185-options-t_sum = temp3.
    temp185-options-total_text = `Sum`.
    temp185-options-zebra = `CCCCCC`.
    INSERT temp185 INTO TABLE temp184.
    ms_form-t_element = temp184.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                     data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `30` ) ).
    " the total row is in the bold cut, as the header row
    temp37 = boolc( lo_pdf->page( 1 )->content( ) CS |{ lo_pdf->font( `Helvetica-Bold` )->encode( `Sum` ) } Tj| ).
    cl_abap_unit_assert=>assert_true(
        temp37 ).
    temp38 = boolc( lo_pdf->page( 1 )->content( ) CS `0.8 0.8 0.8 rg` ).
    cl_abap_unit_assert=>assert_true( temp38 ).
  ENDMETHOD.

  METHOD header_footer_areas.
    DATA lt_exp TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    DATA temp186 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp187 LIKE LINE OF temp186.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp39 TYPE xsdboolean.
    DATA temp40 TYPE xsdboolean.
    DATA temp188 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    DATA temp189 LIKE LINE OF temp188.

    CLEAR ms_form-header_area.
    ms_form-header_area-left = |\{NAME\}\n\{HEAD-CITY\}|.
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
    CLEAR temp186.
    temp187-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    INSERT temp187 INTO TABLE temp186.
    ms_form-t_element = temp186.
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

    CLEAR temp188.
    temp189-name = `NONE`.
    temp189-part = zabapdoc_cl_adoc_pdf_form=>cs_part-footer.
    INSERT temp189 INTO TABLE temp188.
    lt_exp = temp188.
    cl_abap_unit_assert=>assert_equals( exp = lt_exp
                                        act = zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                                                data = ms_data ) ).
  ENDMETHOD.

  METHOD markup_text.
    DATA temp190 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp191 LIKE LINE OF temp190.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA temp41 TYPE xsdboolean.
    DATA temp42 TYPE xsdboolean.
    CLEAR temp190.
    CLEAR temp191.
    temp191-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp191-markup = abap_true.
    temp191-text = `Dear <b>{NAME}</b>`.
    INSERT temp191 INTO TABLE temp190.
    CLEAR temp191.
    temp191-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp191-fixed = abap_true.
    temp191-markup = abap_true.
    temp191-x = 20.
    temp191-y = 100.
    temp191-w = 50.
    temp191-text = `<i>fixed</i>`.
    INSERT temp191 INTO TABLE temp190.
    CLEAR temp191.
    temp191-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp191-text = `<b>plain</b>`.
    INSERT temp191 INTO TABLE temp190.
    ms_form-t_element = temp190.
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
    DATA temp192 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp193 LIKE LINE OF temp192.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_font TYPE REF TO zabapdoc_if_adoc_pdf_font.
    DATA lv_content TYPE string.
    DATA temp43 TYPE xsdboolean.
    DATA temp44 TYPE xsdboolean.
    DATA temp45 TYPE xsdboolean.
    CLEAR temp192.
    temp193-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp193-fixed = abap_true.
    temp193-x = 20.
    temp193-y = 100.
    temp193-w = 30.
    temp193-align = `J`.
    temp193-text = |aaa bbb ccc ddd eee fff ggg\nhhh iii|.
    INSERT temp193 INTO TABLE temp192.
    ms_form-t_element = temp192.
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
    DATA temp194 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp195 LIKE LINE OF temp194.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA ls_plain TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp196 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp197 LIKE LINE OF temp196.
    ms_form-space_after = 5.
    ms_form-keep_lines = 2.
    CLEAR temp194.
    temp195-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp195-text = |a\nb|.
    INSERT temp195 INTO TABLE temp194.
    temp195-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp195-text = `c`.
    INSERT temp195 INTO TABLE temp194.
    ms_form-t_element = temp194.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    ls_plain = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp196.
    CLEAR temp197.
    temp197-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp197-text = `a`.
    INSERT temp197 INTO TABLE temp196.
    CLEAR temp197.
    temp197-type = zabapdoc_cl_adoc_pdf_form=>cs_type-spacer.
    temp197-h = 5.
    INSERT temp197 INTO TABLE temp196.
    CLEAR temp197.
    temp197-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp197-text = `b`.
    INSERT temp197 INTO TABLE temp196.
    CLEAR temp197.
    temp197-type = zabapdoc_cl_adoc_pdf_form=>cs_type-spacer.
    temp197-h = 5.
    INSERT temp197 INTO TABLE temp196.
    CLEAR temp197.
    temp197-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp197-text = `c`.
    INSERT temp197 INTO TABLE temp196.
    ls_plain-t_element = temp196.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>build( ls_plain )->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD watermark_and_corners.
    " a watermark on every page, turned and see-through; a rectangle with
    " rounded corners
    DATA temp198 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp199 LIKE LINE OF temp198.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA temp46 TYPE xsdboolean.
    DATA temp47 TYPE xsdboolean.
    CLEAR temp198.
    CLEAR temp199.
    temp199-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp199-fixed = abap_true.
    temp199-every_page = abap_true.
    temp199-x = 40.
    temp199-y = 200.
    temp199-size = 60.
    temp199-angle = 45.
    temp199-opacity = `0.2`.
    temp199-color = `CC0000`.
    temp199-text = `DRAFT`.
    INSERT temp199 INTO TABLE temp198.
    CLEAR temp199.
    temp199-type = zabapdoc_cl_adoc_pdf_form=>cs_type-rect.
    temp199-fixed = abap_true.
    temp199-x = 20.
    temp199-y = 20.
    temp199-w = 50.
    temp199-h = 20.
    temp199-radius = 3.
    INSERT temp199 INTO TABLE temp198.
    ms_form-t_element = temp198.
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
    DATA temp200 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp201 LIKE LINE OF temp200.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA temp48 TYPE xsdboolean.
    DATA ls_flow TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp202 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp203 LIKE LINE OF temp202.
    DATA lv_below TYPE string.
    DATA temp49 TYPE xsdboolean.
    DATA temp50 TYPE xsdboolean.
    FIELD-SYMBOLS <temp204> LIKE LINE OF ms_form-t_element.
    DATA temp205 LIKE sy-tabix.
    DATA lt_unknown TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    FIELD-SYMBOLS <temp206> LIKE LINE OF lt_unknown.
    DATA temp207 LIKE sy-tabix.
    CLEAR temp200.
    CLEAR temp201.
    temp201-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp201-symbology = `CODE128`.
    temp201-text = `{NAME}-{NUMBER}`.
    temp201-w = 60.
    temp201-h = 15.
    INSERT temp201 INTO TABLE temp200.
    CLEAR temp201.
    temp201-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp201-text = `below`.
    INSERT temp201 INTO TABLE temp200.
    CLEAR temp201.
    temp201-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp201-fixed = abap_true.
    temp201-symbology = `QR`.
    temp201-text = `{HEAD-CITY}`.
    temp201-x = 150.
    temp201-y = 20.
    temp201-w = 30.
    INSERT temp201 INTO TABLE temp200.
    ms_form-t_element = temp200.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                     data = ms_data ).
    lv_content = lo_pdf->page( 1 )->content( ).
    " the bars of Ada-4711 start at the left margin, 20 mm from the top
    temp48 = boolc( lv_content CS `56.693 742.677 ` ).
    cl_abap_unit_assert=>assert_true( temp48 ).
    " below it: the flow 15 mm further down
    ls_flow = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp202.
    CLEAR temp203.
    temp203-type = zabapdoc_cl_adoc_pdf_form=>cs_type-spacer.
    temp203-h = 15.
    INSERT temp203 INTO TABLE temp202.
    CLEAR temp203.
    temp203-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp203-text = `below`.
    INSERT temp203 INTO TABLE temp202.
    ls_flow-t_element = temp202.
    lv_below = zabapdoc_cl_adoc_pdf_form=>build( ls_flow )->page( 1 )->content( ).
    temp49 = boolc( lv_content CS lv_below ).
    cl_abap_unit_assert=>assert_true( temp49 ).
    " the QR code of Bonn: 21 modules in 30 mm, square
    cl_abap_unit_assert=>assert_equals( exp = 21 act = lines( zabapdoc_cl_adoc_pdf_barcode=>qr( `Bonn` ) ) ).
    temp50 = boolc( lv_content CS `425.197 ` ).
    cl_abap_unit_assert=>assert_true( temp50 ).
    " a placeholder the data does not have is reported
    temp205 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp204>.
    sy-tabix = temp205.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp204>-text = `{NONE}`.
    lt_unknown = zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                         data = ms_data ).
    temp207 = sy-tabix.
    READ TABLE lt_unknown INDEX 1 ASSIGNING <temp206>.
    sy-tabix = temp207.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `NONE`
                                        act = <temp206>-name ).
  ENDMETHOD.

  METHOD bookmark_headings.
    " headings in the flow and at a fixed position are entries of the outline
    DATA lv_hex TYPE string.
    DATA temp208 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp209 LIKE LINE OF temp208.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp51 TYPE xsdboolean.
    DATA temp52 TYPE xsdboolean.
    DATA temp53 TYPE xsdboolean.
    CLEAR temp208.
    CLEAR temp209.
    temp209-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp209-text = `Chapter {NAME}`.
    temp209-bookmark = 1.
    INSERT temp209 INTO TABLE temp208.
    CLEAR temp209.
    temp209-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    INSERT temp209 INTO TABLE temp208.
    CLEAR temp209.
    temp209-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp209-text = `Section`.
    temp209-bookmark = 2.
    INSERT temp209 INTO TABLE temp208.
    CLEAR temp209.
    temp209-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp209-text = `plain`.
    INSERT temp209 INTO TABLE temp208.
    ms_form-t_element = temp208.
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
    DATA temp210 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp211 LIKE LINE OF temp210.
    DATA temp5 TYPE string_table.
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
    CLEAR temp210.
    CLEAR temp211.
    temp211-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp211-text = `<b>x</b>`.
    temp211-markup = abap_true.
    temp211-condition = `!NAME`.
    temp211-bookmark = 2.
    temp211-angle = 45.
    temp211-opacity = `0.5`.
    temp211-align = `J`.
    INSERT temp211 INTO TABLE temp210.
    CLEAR temp211.
    temp211-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp211-name = `item`.
    temp211-source = `T_ITEMS`.
    temp211-h = 10.
    INSERT temp211 INTO TABLE temp210.
    CLEAR temp211.
    temp211-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp211-block = `item`.
    temp211-text = `{POS}`.
    INSERT temp211 INTO TABLE temp210.
    CLEAR temp211.
    temp211-type = zabapdoc_cl_adoc_pdf_form=>cs_type-rect.
    temp211-radius = 3.
    temp211-w = 10.
    temp211-h = 10.
    INSERT temp211 INTO TABLE temp210.
    CLEAR temp211.
    temp211-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp211-symbology = `QR`.
    temp211-text = `{NAME}`.
    temp211-w = 20.
    INSERT temp211 INTO TABLE temp210.
    CLEAR temp211.
    temp211-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp211-source = `T_ITEMS`.
    CLEAR temp211-options.
    CLEAR temp5.
    INSERT `POS` INTO TABLE temp5.
    temp211-options-t_sum = temp5.
    temp211-options-group = `TEXT`.
    temp211-options-carry = abap_true.
    temp211-options-zebra = `EEEEEE`.
    temp211-options-border = `ROWS`.
    temp211-options-total_text = `Sum`.
    INSERT temp211 INTO TABLE temp210.
    ms_form-t_element = temp210.
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabapdoc_cl_adoc_pdf_form=>parse( zabapdoc_cl_adoc_pdf_form=>stringify( ms_form ) ) ).
  ENDMETHOD.

  METHOD absolute_pushed_over.
    DATA temp212 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp213 LIKE LINE OF temp212.
    DATA temp25 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp26 LIKE LINE OF temp25.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA ls_fixed TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp214 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp215 LIKE LINE OF temp214.
    DATA lo_fixed TYPE REF TO zabapdoc_cl_adoc_pdf.
    " an element the table pushed over the bottom margin starts the next
    " page at the top margin, and what was below it follows at its distance
    items( 10 ).
    ms_form-absolute = abap_true.
    CLEAR temp212.
    CLEAR temp213.
    temp213-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp213-x = 10.
    temp213-y = 115.
    temp213-h = 160.
    temp213-text = `Box`.
    INSERT temp213 INTO TABLE temp212.
    CLEAR temp213.
    temp213-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp213-x = 10.
    temp213-y = 125.
    temp213-text = `After`.
    INSERT temp213 INTO TABLE temp212.
    CLEAR temp213.
    temp213-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp213-x = 20.
    temp213-y = 100.
    temp213-w = 100.
    temp213-h = 10.
    temp213-source = `t_items`.
    CLEAR temp25.
    temp26-name = `pos`.
    temp26-title = `Pos`.
    temp26-width = 20.
    temp26-align = `R`.
    INSERT temp26 INTO TABLE temp25.
    temp213-t_column = temp25.
    INSERT temp213 INTO TABLE temp212.
    ms_form-t_element = temp212.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                     data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lo_pdf->page_count( ) ).

    " the second page is the page of two fixed texts, 20 and 30 mm from the top
    ls_fixed = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    CLEAR temp214.
    temp215-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp215-fixed = abap_true.
    temp215-x = 10.
    temp215-y = 20.
    temp215-text = `Box`.
    INSERT temp215 INTO TABLE temp214.
    temp215-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp215-fixed = abap_true.
    temp215-x = 10.
    temp215-y = 30.
    temp215-text = `After`.
    INSERT temp215 INTO TABLE temp214.
    ls_fixed-t_element = temp214.
    lo_fixed = zabapdoc_cl_adoc_pdf_form=>build( ls_fixed ).
    cl_abap_unit_assert=>assert_equals( exp = lo_fixed->page( 1 )->content( )
                                        act = lo_pdf->page( 2 )->content( ) ).
  ENDMETHOD.

  METHOD absolute_every_page.
    DATA temp216 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp217 LIKE LINE OF temp216.
    DATA temp27 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp28 LIKE LINE OF temp27.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp54 TYPE xsdboolean.
    items( 80 ).
    ms_form-absolute = abap_true.
    CLEAR temp216.
    CLEAR temp217.
    temp217-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp217-every_page = abap_true.
    temp217-x = 150.
    temp217-y = 10.
    temp217-text = `Letterhead`.
    INSERT temp217 INTO TABLE temp216.
    CLEAR temp217.
    temp217-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp217-x = 20.
    temp217-y = 100.
    temp217-w = 100.
    temp217-h = 10.
    temp217-source = `t_items`.
    CLEAR temp27.
    temp28-name = `pos`.
    temp28-title = `Pos`.
    temp28-width = 20.
    temp28-align = `R`.
    INSERT temp28 INTO TABLE temp27.
    temp217-t_column = temp27.
    INSERT temp217 INTO TABLE temp216.
    ms_form-t_element = temp216.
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
    DATA temp218 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp219 LIKE LINE OF temp218.
    DATA lv_text TYPE string.
    CLEAR temp218.
    temp219-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp219-text = `  Aisle {AISLE}    Level {LEVEL}  `.
    INSERT temp219 INTO TABLE temp218.
    ms_form-t_element = temp218.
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
    DATA temp220 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp221 LIKE LINE OF temp220.
    DATA ls_absolute TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA ls_a TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp29> LIKE LINE OF ls_absolute-t_element.
    DATA temp30 LIKE sy-tabix.
    DATA ls_b TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp31> LIKE LINE OF ls_absolute-t_element.
    DATA temp32 LIKE sy-tabix.
    DATA ls_rule TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp33> LIKE LINE OF ls_absolute-t_element.
    DATA temp34 LIKE sy-tabix.
    DATA ls_box TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp35> LIKE LINE OF ls_absolute-t_element.
    DATA temp36 LIKE sy-tabix.
    DATA ls_c TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp37> LIKE LINE OF ls_absolute-t_element.
    DATA temp38 LIKE sy-tabix.
    DATA temp55 TYPE xsdboolean.
    CLEAR temp220.
    CLEAR temp221.
    temp221-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp221-name = `a`.
    temp221-text = `a`.
    INSERT temp221 INTO TABLE temp220.
    CLEAR temp221.
    temp221-type = zabapdoc_cl_adoc_pdf_form=>cs_type-spacer.
    temp221-h = 30.
    INSERT temp221 INTO TABLE temp220.
    CLEAR temp221.
    temp221-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp221-name = `b`.
    temp221-text = `b`.
    temp221-align = `R`.
    INSERT temp221 INTO TABLE temp220.
    CLEAR temp221.
    temp221-type = zabapdoc_cl_adoc_pdf_form=>cs_type-line.
    temp221-name = `rule`.
    INSERT temp221 INTO TABLE temp220.
    CLEAR temp221.
    temp221-type = zabapdoc_cl_adoc_pdf_form=>cs_type-rect.
    temp221-name = `box`.
    temp221-x = 5.
    temp221-y = 6.
    temp221-w = 7.
    temp221-h = 8.
    INSERT temp221 INTO TABLE temp220.
    CLEAR temp221.
    temp221-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    INSERT temp221 INTO TABLE temp220.
    CLEAR temp221.
    temp221-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp221-name = `c`.
    temp221-text = `c`.
    INSERT temp221 INTO TABLE temp220.
    ms_form-t_element = temp220.
    ls_absolute = zabapdoc_cl_adoc_pdf_form=>to_absolute( ms_form ).

    cl_abap_unit_assert=>assert_true( ls_absolute-absolute ).
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lines( ls_absolute-t_element ) ).
    temp30 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 1 ASSIGNING <temp29>.
    sy-tabix = temp30.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_a = <temp29>.
    temp32 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 2 ASSIGNING <temp31>.
    sy-tabix = temp32.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_b = <temp31>.
    temp34 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 3 ASSIGNING <temp33>.
    sy-tabix = temp34.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_rule = <temp33>.
    temp36 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 4 ASSIGNING <temp35>.
    sy-tabix = temp36.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_box = <temp35>.
    temp38 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 5 ASSIGNING <temp37>.
    sy-tabix = temp38.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_c = <temp37>.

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
    DATA temp222 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp223 LIKE LINE OF temp222.
    DATA temp39 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp40 LIKE LINE OF temp39.
    DATA ls_one TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA ls_more LIKE ms_data.
    DATA ls_two TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA ls_table TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp41> LIKE LINE OF ls_one-t_element.
    DATA temp42 LIKE sy-tabix.
    DATA ls_below TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp43> LIKE LINE OF ls_one-t_element.
    DATA temp44 LIKE sy-tabix.
    DATA temp56 TYPE xsdboolean.
    FIELD-SYMBOLS <temp224> LIKE LINE OF ls_two-t_element.
    DATA temp225 LIKE sy-tabix.
    DATA temp57 TYPE xsdboolean.
    CLEAR temp222.
    CLEAR temp223.
    temp223-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp223-name = `items`.
    temp223-source = `t_items`.
    CLEAR temp39.
    temp40-name = `pos`.
    temp40-title = `Pos`.
    temp40-width = 20.
    temp40-align = `R`.
    INSERT temp40 INTO TABLE temp39.
    temp40-name = `text`.
    temp40-title = `Item`.
    temp40-width = 0.
    temp40-align = `L`.
    INSERT temp40 INTO TABLE temp39.
    temp223-t_column = temp39.
    INSERT temp223 INTO TABLE temp222.
    CLEAR temp223.
    temp223-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp223-name = `below`.
    temp223-text = `Total {NUMBER}`.
    INSERT temp223 INTO TABLE temp222.
    ms_form-t_element = temp222.

    ls_one = zabapdoc_cl_adoc_pdf_form=>to_absolute( val  = ms_form
                                                           data = ms_data ).
    ls_more = ms_data.
    INSERT LINES OF ms_data-t_items INTO TABLE ls_more-t_items.
    ls_two = zabapdoc_cl_adoc_pdf_form=>to_absolute( val  = ms_form
                                                           data = ls_more ).

    temp42 = sy-tabix.
    READ TABLE ls_one-t_element INDEX 1 ASSIGNING <temp41>.
    sy-tabix = temp42.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_table = <temp41>.
    temp44 = sy-tabix.
    READ TABLE ls_one-t_element INDEX 2 ASSIGNING <temp43>.
    sy-tabix = temp44.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_below = <temp43>.
    cl_abap_unit_assert=>assert_equals( exp = `items T_ITEMS`
                                        act = |{ ls_table-name } { to_upper( ls_table-source ) }| ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_table-t_column ) ).
    temp56 = boolc( ls_table-h > 0 ).
    cl_abap_unit_assert=>assert_true( temp56 ).
    cl_abap_unit_assert=>assert_equals( exp = ls_table-y + ls_table-h
                                        act = ls_below-y ).
    " twice the rows: a higher table
    temp225 = sy-tabix.
    READ TABLE ls_two-t_element INDEX 1 ASSIGNING <temp224>.
    sy-tabix = temp225.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp57 = boolc( <temp224>-h > ls_table-h ).
    cl_abap_unit_assert=>assert_true( temp57 ).
  ENDMETHOD.

  METHOD to_absolute_unchanged.
    DATA temp226 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp227 LIKE LINE OF temp226.
    ms_form-absolute = abap_true.
    CLEAR temp226.
    temp227-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp227-x = 10.
    temp227-y = 30.
    temp227-text = `Here`.
    INSERT temp227 INTO TABLE temp226.
    ms_form-t_element = temp226.
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabapdoc_cl_adoc_pdf_form=>to_absolute( ms_form ) ).
  ENDMETHOD.

  METHOD barcode_fixed.
    " the bars of the resolved text, 40 mm wide, and the text below them
    DATA temp228 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp229 LIKE LINE OF temp228.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA temp58 TYPE xsdboolean.
    CLEAR temp228.
    temp229-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp229-fixed = abap_true.
    temp229-x = 20.
    temp229-y = 30.
    temp229-w = 40.
    temp229-h = 20.
    temp229-size = 8.
    temp229-text = `{NUMBER}`.
    INSERT temp229 INTO TABLE temp228.
    ms_form-t_element = temp228.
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
    DATA temp230 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp231 LIKE LINE OF temp230.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    CLEAR temp230.
    temp231-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp231-symbology = `EAN13`.
    temp231-fixed = abap_true.
    temp231-x = 20.
    temp231-y = 30.
    temp231-w = 40.
    temp231-h = 20.
    temp231-size = 8.
    temp231-text = `400638133393`.
    INSERT temp231 INTO TABLE temp230.
    ms_form-t_element = temp230.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `4006381333931` ) ).
  ENDMETHOD.

  METHOD barcode_in_the_flow.
    " 0.33 mm a module without a width, 15 mm high without a height: the
    " text behind it starts 15 mm lower
    DATA temp232 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp233 LIKE LINE OF temp232.
    DATA ls_absolute TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA ls_bar TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp45> LIKE LINE OF ls_absolute-t_element.
    DATA temp46 LIKE sy-tabix.
    FIELD-SYMBOLS <temp234> LIKE LINE OF ls_absolute-t_element.
    DATA temp235 LIKE sy-tabix.
    CLEAR temp232.
    CLEAR temp233.
    temp233-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp233-text = `4711`.
    INSERT temp233 INTO TABLE temp232.
    CLEAR temp233.
    temp233-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp233-name = `after`.
    temp233-text = `after`.
    INSERT temp233 INTO TABLE temp232.
    ms_form-t_element = temp232.
    ls_absolute = zabapdoc_cl_adoc_pdf_form=>to_absolute( ms_form ).
    temp46 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 1 ASSIGNING <temp45>.
    sy-tabix = temp46.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_bar = <temp45>.
    cl_abap_unit_assert=>assert_equals( exp = `20.00 20.00 18.81 15.00`
                                        act = |{ ls_bar-x } { ls_bar-y } { ls_bar-w } { ls_bar-h }| ).
    temp235 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 2 ASSIGNING <temp234>.
    sy-tabix = temp235.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `35.00`
                                        act = |{ <temp234>-y }| ).
    cl_abap_unit_assert=>assert_equals(
        exp = 16
        act = count( val = zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 )->content( )
                     sub = ` re f` ) ).
  ENDMETHOD.

  METHOD barcode_absolute.
    DATA temp236 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp237 LIKE LINE OF temp236.
    DATA lv_content TYPE string.
    DATA temp59 TYPE xsdboolean.
    ms_form-absolute = abap_true.
    CLEAR temp236.
    temp237-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp237-x = 100.
    temp237-y = 50.
    temp237-h = 10.
    temp237-text = `(00)340123450000000018`.
    INSERT temp237 INTO TABLE temp236.
    ms_form-t_element = temp236.
    lv_content = zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 )->content( ).
    temp59 = boolc( count( val = lv_content
sub = ` re f` ) > 20 ).
    cl_abap_unit_assert=>assert_true( temp59 ).
  ENDMETHOD.

  METHOD barcode_without_value.
    DATA temp238 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp239 LIKE LINE OF temp238.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA ls_absolute TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp240> LIKE LINE OF ls_absolute-t_element.
    DATA temp241 LIKE sy-tabix.
    " a field without a value: no barcode, and the form is printed - it
    " ended with `there is no text to encode`. In the flow it takes no room
    CLEAR ms_data-name.
    CLEAR temp238.
    CLEAR temp239.
    temp239-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp239-text = `{NAME}`.
    temp239-size = 8.
    INSERT temp239 INTO TABLE temp238.
    CLEAR temp239.
    temp239-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp239-text = `{NAME}`.
    temp239-fixed = abap_true.
    temp239-x = 20.
    temp239-y = 60.
    temp239-symbology = `QR`.
    INSERT temp239 INTO TABLE temp238.
    CLEAR temp239.
    temp239-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp239-text = `after`.
    INSERT temp239 INTO TABLE temp238.
    ms_form-t_element = temp238.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                     data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = count( val = lo_pdf->page( 1 )->content( )
                                                     sub = ` re f` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `after` ) ).
    ls_absolute = zabapdoc_cl_adoc_pdf_form=>to_absolute( val  = ms_form
                                                                data = ms_data ).
    temp241 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 3 ASSIGNING <temp240>.
    sy-tabix = temp241.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `20.00`
                                        act = |{ <temp240>-y }| ).
  ENDMETHOD.

  METHOD barcode_column.
    " a column of the table as Code 128: bars in every row, no text
    DATA temp242 TYPE ltcl_form=>ty_s_data-t_items.
    DATA temp243 LIKE LINE OF temp242.
    DATA temp244 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp245 LIKE LINE OF temp244.
    DATA temp47 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp48 LIKE LINE OF temp47.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA lv_bars TYPE i.
    DATA temp60 TYPE xsdboolean.
    FIELD-SYMBOLS <temp246> LIKE LINE OF ms_form-t_element.
    DATA temp247 LIKE sy-tabix.
    FIELD-SYMBOLS <temp49> LIKE LINE OF <temp246>-t_column.
    DATA temp50 LIKE sy-tabix.
    DATA ls_form TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp248> LIKE LINE OF ls_form-t_element.
    DATA temp249 LIKE sy-tabix.
    FIELD-SYMBOLS <temp51> LIKE LINE OF <temp248>-t_column.
    DATA temp52 LIKE sy-tabix.
    FIELD-SYMBOLS <temp250> LIKE LINE OF ls_form-t_element.
    DATA temp251 LIKE sy-tabix.
    FIELD-SYMBOLS <temp53> LIKE LINE OF <temp250>-t_column.
    DATA temp54 LIKE sy-tabix.
    CLEAR temp242.
    temp243-pos = 1.
    temp243-text = `LOT42`.
    INSERT temp243 INTO TABLE temp242.
    temp243-pos = 2.
    temp243-text = `LOT43`.
    INSERT temp243 INTO TABLE temp242.
    ms_data-t_items = temp242.
    CLEAR temp244.
    temp245-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp245-source = `T_ITEMS`.
    CLEAR temp47.
    CLEAR temp48.
    temp48-name = `POS`.
    temp48-title = `Pos`.
    temp48-width = 20.
    INSERT temp48 INTO TABLE temp47.
    CLEAR temp48.
    temp48-name = `TEXT`.
    temp48-title = `Lot`.
    temp48-symbology = `CODE128`.
    temp48-height = 8.
    INSERT temp48 INTO TABLE temp47.
    temp245-t_column = temp47.
    INSERT temp245 INTO TABLE temp244.
    ms_form-t_element = temp244.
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
    temp247 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp246>.
    sy-tabix = temp247.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp50 = sy-tabix.
    READ TABLE <temp246>-t_column INDEX 2 ASSIGNING <temp49>.
    sy-tabix = temp50.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp49>-symbology = `EAN13`.
    lv_content = zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = count( val = lv_content
                                                     sub = ` re f` ) ).

    " the text of the form keeps the column's barcode
    ls_form = zabapdoc_cl_adoc_pdf_form=>parse( zabapdoc_cl_adoc_pdf_form=>stringify( ms_form ) ).
    temp249 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp248>.
    sy-tabix = temp249.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp52 = sy-tabix.
    READ TABLE <temp248>-t_column INDEX 2 ASSIGNING <temp51>.
    sy-tabix = temp52.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `EAN13`
                                        act = <temp51>-symbology ).
    temp251 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp250>.
    sy-tabix = temp251.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp54 = sy-tabix.
    READ TABLE <temp250>-t_column INDEX 2 ASSIGNING <temp53>.
    sy-tabix = temp54.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `8.00`
                                        act = |{ <temp53>-height }| ).
  ENDMETHOD.

  METHOD barcode_readable_gs1.
    DATA temp252 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp253 LIKE LINE OF temp252.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA temp61 TYPE xsdboolean.
    " below the bars the SSCC reads with the check digit the bars encode
    ms_form-absolute = abap_true.
    CLEAR temp252.
    temp253-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp253-x = 100.
    temp253-y = 50.
    temp253-h = 20.
    temp253-size = 8.
    temp253-text = `(00)34012345000000001`.
    INSERT temp253 INTO TABLE temp252.
    ms_form-t_element = temp252.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    lv_content = lo_pdf->page( 1 )->content( ).
    temp61 = boolc( lv_content CS lo_pdf->font( )->encode( `(00)340123450000000017` ) ).
    cl_abap_unit_assert=>assert_true( temp61 ).
  ENDMETHOD.

  METHOD resolve_no_such_day.
    " eight digits that are no day of the calendar, six that are no time:
    " no date and no time, the placeholder stays - not `00.00.0000`
    DATA:
      BEGIN OF ls_data,
        text  TYPE string,
        day   TYPE d,
        clock TYPE t,
      END OF ls_data.
    DATA temp254 TYPE string_table.
    DATA lt_none LIKE temp254.
    DATA lv_none LIKE LINE OF lt_none.
    DATA temp256 TYPE string_table.
    DATA lt_day LIKE temp256.
    DATA lv_day LIKE LINE OF lt_day.
      DATA temp258 TYPE d.
    DATA temp259 TYPE t.
    CLEAR temp254.
    INSERT `20260231` INTO TABLE temp254.
    INSERT `20261301` INTO TABLE temp254.
    INSERT `20260001` INTO TABLE temp254.
    INSERT `20260431` INTO TABLE temp254.
    INSERT `20250229` INTO TABLE temp254.
    INSERT `21000229` INTO TABLE temp254.
    INSERT `20260100` INTO TABLE temp254.
    INSERT `00000101` INTO TABLE temp254.
    INSERT `99999999` INTO TABLE temp254.
    lt_none = temp254.
    LOOP AT lt_none INTO lv_none.
      ls_data-text = lv_none.
      ls_data-day = lv_none.
      cl_abap_unit_assert=>assert_equals( exp = `{TEXT:date} {DAY:date}`
                                          act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{TEXT:date} {DAY:date}`
                                                                                    data = ls_data )
                                          msg = lv_none ).
    ENDLOOP.
    CLEAR temp256.
    INSERT `20240229` INTO TABLE temp256.
    INSERT `20000229` INTO TABLE temp256.
    INSERT `20260430` INTO TABLE temp256.
    INSERT `99991231` INTO TABLE temp256.
    INSERT `00010101` INTO TABLE temp256.
    lt_day = temp256.
    LOOP AT lt_day INTO lv_day.
      ls_data-text = lv_day.
      temp258 = lv_day.
      cl_abap_unit_assert=>assert_equals( exp = |{ temp258 DATE = USER }|
                                          act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{TEXT:date}`
                                                                                    data = ls_data )
                                          msg = lv_day ).
    ENDLOOP.
    " no date yet is an empty text, also as zeros in a text field
    ls_data-text = `00000000`.
    CLEAR ls_data-day.
    cl_abap_unit_assert=>assert_equals( exp = `[] []`
                                        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `[{TEXT:date}] [{DAY:date}]`
                                                                                  data = ls_data ) ).
    ls_data-text = `126099`.
    ls_data-clock = `256199`.
    cl_abap_unit_assert=>assert_equals( exp = `{TEXT:time} {CLOCK:time}`
                                        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{TEXT:time} {CLOCK:time}`
                                                                                  data = ls_data ) ).
    ls_data-text = `235959`.
    temp259 = '235959'.
    cl_abap_unit_assert=>assert_equals( exp = |{ temp259 TIME = USER }|
                                        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{TEXT:time}`
                                                                                  data = ls_data ) ).
  ENDMETHOD.

  METHOD placeholders_of_a_text.
    DATA lt_name TYPE string_table.
    FIELD-SYMBOLS <temp260> LIKE LINE OF lt_name.
    DATA temp261 LIKE sy-tabix.
    FIELD-SYMBOLS <temp262> LIKE LINE OF lt_name.
    DATA temp263 LIKE sy-tabix.
    DATA temp264 TYPE string_table.
    lt_name = zabapdoc_cl_adoc_pdf_form=>placeholders( `{name}, { Head-City }: {NAME} {} {open` ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_name ) ).
    temp261 = sy-tabix.
    READ TABLE lt_name INDEX 1 ASSIGNING <temp260>.
    sy-tabix = temp261.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `NAME` act = <temp260> ).
    temp263 = sy-tabix.
    READ TABLE lt_name INDEX 2 ASSIGNING <temp262>.
    sy-tabix = temp263.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `HEAD-CITY` act = <temp262> ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_form=>placeholders( `no name` ) ).
    " the name of a placeholder with a format, without the format
    CLEAR temp264.
    INSERT `BSTDK` INTO TABLE temp264.
    INSERT `NETWR` INTO TABLE temp264.
    cl_abap_unit_assert=>assert_equals( exp = temp264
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
    DATA temp266 TYPE string_table.
    FIELD-SYMBOLS <temp268> LIKE LINE OF ls_sample-t_sorted.
    DATA temp269 LIKE sy-tabix.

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
    CLEAR temp266.
    INSERT `T_TEXT 1` INTO TABLE temp266.
    INSERT `T_TEXT 2` INTO TABLE temp266.
    INSERT `T_TEXT 3` INTO TABLE temp266.
    cl_abap_unit_assert=>assert_equals( exp = temp266
                                        act = ls_sample-t_text ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( ls_sample-t_sorted ) ).
    temp269 = sy-tabix.
    READ TABLE ls_sample-t_sorted WITH KEY key = 20 ASSIGNING <temp268>.
    sy-tabix = temp269.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `TEXT 2` act = <temp268>-text ).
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
    DATA temp270 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp271 LIKE LINE OF temp270.
    DATA temp55 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp56 LIKE LINE OF temp55.
    DATA lv_text TYPE string.
    DATA temp62 TYPE xsdboolean.
    " a form comes back from its text as it went in - with everything a
    " text can hold that XML or an ABAP literal has a meaning for
    ms_form-name = `NOTE`.
    ms_form-absolute = abap_true.
    ms_form-margin_left = `12.5`.
    CLEAR temp270.
    CLEAR temp271.
    temp271-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp271-name = `Odd`.
    temp271-x = 20.
    temp271-y = `95.25`.
    temp271-size = 16.
    temp271-text = |a < b & c > d, <FILL/> "quoted" `tick` 'single' \{X\}\nsecond line\r\n\ttab, &#10; end|.
    INSERT temp271 INTO TABLE temp270.
    CLEAR temp271.
    temp271-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp271-source = `T_ITEMS`.
    temp271-every_page = abap_true.
    CLEAR temp55.
    CLEAR temp56.
    temp56-name = `POS`.
    temp56-title = `Pos`.
    temp56-width = 20.
    temp56-align = `R`.
    INSERT temp56 INTO TABLE temp55.
    CLEAR temp56.
    temp56-name = `TEXT`.
    INSERT temp56 INTO TABLE temp55.
    temp271-t_column = temp55.
    INSERT temp271 INTO TABLE temp270.
    CLEAR temp271.
    temp271-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp271-image = image_rgb( ).
    INSERT temp271 INTO TABLE temp270.
    CLEAR temp271.
    temp271-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    INSERT temp271 INTO TABLE temp270.
    ms_form-t_element = temp270.
    lv_text = zabapdoc_cl_adoc_pdf_form=>stringify( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabapdoc_cl_adoc_pdf_form=>parse( lv_text ) ).
    " one line of printable characters: it is kept in ABAP literals
    temp62 = boolc( lv_text CA |\n\r\t| ).
    cl_abap_unit_assert=>assert_false( temp62 ).
  ENDMETHOD.

  METHOD text_without_initial.
    " what is initial is not written: the text is kept in a source code
    DATA temp272 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp273 LIKE LINE OF temp272.
    DATA lv_text TYPE string.
    DATA temp63 TYPE xsdboolean.
    DATA temp64 TYPE xsdboolean.
    DATA temp65 TYPE xsdboolean.
    DATA temp66 TYPE xsdboolean.
    DATA temp67 TYPE xsdboolean.
    DATA temp68 TYPE xsdboolean.
    CLEAR temp272.
    temp273-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp273-text = `Hello`.
    INSERT temp273 INTO TABLE temp272.
    ms_form-t_element = temp272.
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
    FIELD-SYMBOLS <temp274> LIKE LINE OF ls_form-t_element.
    DATA temp275 LIKE sy-tabix.
    FIELD-SYMBOLS <temp276> LIKE LINE OF ls_form-t_element.
    DATA temp277 LIKE sy-tabix.
    FIELD-SYMBOLS <temp278> LIKE LINE OF ls_form-t_element.
    DATA temp279 LIKE sy-tabix.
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
    temp275 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp274>.
    sy-tabix = temp275.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `a < b &amp; c` act = <temp274>-text ).
    temp277 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp276>.
    sy-tabix = temp277.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 12 act = <temp276>-x ).
    temp279 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 3 ASSIGNING <temp278>.
    sy-tabix = temp279.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp278> ).
    " a negative number is written with its sign in front, and read again
    temp69 = boolc( zabapdoc_cl_adoc_pdf_form=>stringify( ls_form ) CS `<MARGIN_TOP>-7.50</MARGIN_TOP>` ).
    cl_abap_unit_assert=>assert_true(
        temp69 ).
  ENDMETHOD.

  METHOD text_that_is_none.
    DATA temp280 TYPE string_table.
    DATA lt_text LIKE temp280.
    DATA lv_text LIKE LINE OF lt_text.
    " no text is a form to start on
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>new_form( )
                                        act = zabapdoc_cl_adoc_pdf_form=>parse( `` ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>new_form( )
                                        act = zabapdoc_cl_adoc_pdf_form=>parse( `   ` ) ).
    " no XML, another document, one that ends too early, a tag left open,
    " a text where a number belongs
    CLEAR temp280.
    INSERT `this is no form` INTO TABLE temp280.
    INSERT `<asx:abap><FORMAT>A4</FORMAT></asx:abap>` INTO TABLE temp280.
    INSERT `<form><FORMAT>A4` INTO TABLE temp280.
    INSERT `<form><FORMAT>A4</FORMAT` INTO TABLE temp280.
    INSERT `<form><T_ELEMENT><item><TYPE>TEXT</TYPE>` INTO TABLE temp280.
    INSERT `<form><MARGIN_LEFT>wide</MARGIN_LEFT></form>` INTO TABLE temp280.
    lt_text = temp280.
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
    FIELD-SYMBOLS <temp57> LIKE LINE OF ls_form-t_element.
    DATA temp58 LIKE sy-tabix.
    DATA li_none TYPE REF TO zabapdoc_if_adoc_pdf_data.
    CREATE OBJECT lo_demo TYPE zabapdoc_cl_adoc_pdf_demo.
    ls_form = zabapdoc_cl_adoc_pdf_form=>form_of( lo_demo ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_context=>rtti_get_ref_type_name( lo_name )
                                        act = ls_form-data_class ).
    cl_abap_unit_assert=>assert_equals( exp = `A4` act = ls_form-format ).
    cl_abap_unit_assert=>assert_equals( exp = 11 act = lines( ls_form-t_element ) ).
    temp58 = sy-tabix.
    READ TABLE ls_form-t_element WITH KEY type = zabapdoc_cl_adoc_pdf_form=>cs_type-table ASSIGNING <temp57>.
    sy-tabix = temp58.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_table = <temp57>.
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
    DATA temp282 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp283 LIKE LINE OF temp282.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_struct TYPE REF TO zabapdoc_cl_adoc_pdf_struct.
    DATA temp284 TYPE string_table.
    DATA lt_tag LIKE temp284.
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
    CLEAR temp282.
    CLEAR temp283.
    temp283-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp283-text = `A`.
    temp283-bookmark = 2.
    INSERT temp283 INTO TABLE temp282.
    CLEAR temp283.
    temp283-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp283-text = `B`.
    INSERT temp283 INTO TABLE temp282.
    CLEAR temp283.
    temp283-type = zabapdoc_cl_adoc_pdf_form=>cs_type-line.
    INSERT temp283 INTO TABLE temp282.
    CLEAR temp283.
    temp283-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp283-fixed = abap_true.
    temp283-x = 100.
    temp283-y = 10.
    temp283-text = `AB`.
    INSERT temp283 INTO TABLE temp282.
    CLEAR temp283.
    temp283-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp283-fixed = abap_true.
    temp283-every_page = abap_true.
    temp283-x = 100.
    temp283-y = 280.
    temp283-text = `BA`.
    INSERT temp283 INTO TABLE temp282.
    CLEAR temp283.
    temp283-type = zabapdoc_cl_adoc_pdf_form=>cs_type-rect.
    temp283-fixed = abap_true.
    temp283-x = 10.
    temp283-y = 10.
    temp283-w = 10.
    temp283-h = 10.
    INSERT temp283 INTO TABLE temp282.
    ms_form-t_element = temp282.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    lo_struct = lo_pdf->structure( ).
    CLEAR temp284.
    INSERT `Document` INTO TABLE temp284.
    INSERT `Div` INTO TABLE temp284.
    INSERT `H2` INTO TABLE temp284.
    INSERT `P` INTO TABLE temp284.
    INSERT `P` INTO TABLE temp284.
    lt_tag = temp284.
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
    DATA temp286 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp287 LIKE LINE OF temp286.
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
    CLEAR temp286.
    CLEAR temp287.
    temp287-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp287-x = 20.
    temp287-y = 40.
    temp287-w = 100.
    temp287-h = 10.
    temp287-text = lv_long.
    INSERT temp287 INTO TABLE temp286.
    CLEAR temp287.
    temp287-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp287-x = 20.
    temp287-y = 20.
    temp287-text = `A`.
    temp287-bookmark = 1.
    INSERT temp287 INTO TABLE temp286.
    ms_form-t_element = temp286.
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
    DATA temp288 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp289 LIKE LINE OF temp288.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_struct TYPE REF TO zabapdoc_cl_adoc_pdf_struct.
    DATA lv_hex TYPE string.
    DATA temp59 TYPE string_table.
    DATA temp290 LIKE temp59.
    DATA lv_alt LIKE LINE OF temp290.
      DATA temp79 TYPE xsdboolean.
    " an image is a figure when the form says what it shows, a barcode
    " always: it is read as what it encodes, or as the form says
    ms_form-pdfua = abap_true.
    ms_form-title = `AB`.
    ms_form-language = `en`.
    ms_form-fallback_font = font_format_4( ).
    CLEAR temp288.
    CLEAR temp289.
    temp289-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp289-image = image_rgb( ).
    temp289-alt = `The logo`.
    INSERT temp289 INTO TABLE temp288.
    CLEAR temp289.
    temp289-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp289-image = image_rgb( ).
    INSERT temp289 INTO TABLE temp288.
    CLEAR temp289.
    temp289-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp289-text = `4711`.
    INSERT temp289 INTO TABLE temp288.
    CLEAR temp289.
    temp289-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp289-fixed = abap_true.
    temp289-x = 100.
    temp289-y = 100.
    temp289-text = `4711`.
    temp289-alt = `Order number`.
    INSERT temp289 INTO TABLE temp288.
    ms_form-t_element = temp288.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    lo_struct = lo_pdf->structure( ).
    " the Div of the fixed barcode, the image, the barcode of the flow, the fixed one
    cl_abap_unit_assert=>assert_equals( exp = `Div` act = lo_struct->tag( 2 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Figure` act = lo_struct->tag( 3 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Figure` act = lo_struct->tag( 4 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Figure` act = lo_struct->tag( 5 ) ).
    cl_abap_unit_assert=>assert_initial( lo_struct->tag( 6 ) ).
    lv_hex = lo_pdf->render( ).
    CLEAR temp59.
    INSERT `The logo` INTO TABLE temp59.
    INSERT `Barcode 4711` INTO TABLE temp59.
    INSERT `Order number` INTO TABLE temp59.
    temp290 = temp59.
    LOOP AT temp290 INTO lv_alt.
      temp79 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( |/Alt <{ zabapdoc_cl_adoc_pdf_writer=>hex_utf16( lv_alt ) }>| ) ).
      cl_abap_unit_assert=>assert_true(
          act = temp79
          msg = lv_alt ).
    ENDLOOP.
  ENDMETHOD.

  METHOD pdfua_as_text.
    DATA temp291 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp292 LIKE LINE OF temp291.
    DATA lv_text TYPE string.
    DATA temp80 TYPE xsdboolean.
    DATA temp81 TYPE xsdboolean.
    " what makes a form tagged is in its text
    ms_form-pdfua = abap_true.
    ms_form-language = `it-IT`.
    CLEAR temp291.
    temp292-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp292-alt = `Logo`.
    INSERT temp292 INTO TABLE temp291.
    ms_form-t_element = temp291.
    lv_text = zabapdoc_cl_adoc_pdf_form=>stringify( ms_form ).
    temp80 = boolc( lv_text CS `<PDFUA>X</PDFUA><LANGUAGE>it-IT</LANGUAGE>` ).
    cl_abap_unit_assert=>assert_true( temp80 ).
    temp81 = boolc( lv_text CS `<ALT>Logo</ALT>` ).
    cl_abap_unit_assert=>assert_true( temp81 ).
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabapdoc_cl_adoc_pdf_form=>parse( lv_text ) ).
  ENDMETHOD.

  METHOD translate_texts.
    DATA temp293 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp294 LIKE LINE OF temp293.
    DATA temp61 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp62 LIKE LINE OF temp61.
    DATA temp295 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_translation.
    DATA temp296 LIKE LINE OF temp295.
    DATA ls_italian TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp297> LIKE LINE OF ls_italian-t_element.
    DATA temp298 LIKE sy-tabix.
    FIELD-SYMBOLS <temp299> LIKE LINE OF ls_italian-t_element.
    DATA temp300 LIKE sy-tabix.
    FIELD-SYMBOLS <temp301> LIKE LINE OF ls_italian-t_element.
    DATA temp302 LIKE sy-tabix.
    FIELD-SYMBOLS <temp303> LIKE LINE OF ls_italian-t_element.
    DATA temp304 LIKE sy-tabix.
    FIELD-SYMBOLS <temp305> LIKE LINE OF ls_italian-t_element.
    DATA temp306 LIKE sy-tabix.
    FIELD-SYMBOLS <temp63> LIKE LINE OF <temp305>-t_column.
    DATA temp64 LIKE sy-tabix.
    FIELD-SYMBOLS <temp307> LIKE LINE OF ls_italian-t_element.
    DATA temp308 LIKE sy-tabix.
    FIELD-SYMBOLS <temp65> LIKE LINE OF <temp307>-t_column.
    DATA temp66 LIKE sy-tabix.
    DATA ls_french TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp309> LIKE LINE OF ls_french-t_element.
    DATA temp310 LIKE sy-tabix.
    FIELD-SYMBOLS <temp311> LIKE LINE OF ls_french-t_element.
    DATA temp312 LIKE sy-tabix.
    " every text that has a translation is replaced, with its placeholders;
    " the others stay, and so does what a barcode encodes
    ms_form-title = `Delivery note`.
    ms_form-header = `Delivery note {NUMBER}`.
    ms_form-footer = `Page {page}`.
    ms_form-header_area-left = `Page {page}`.
    ms_form-footer_first-right = `Thank you`.
    CLEAR temp293.
    CLEAR temp294.
    temp294-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp294-text = `Dear {NAME}`.
    INSERT temp294 INTO TABLE temp293.
    CLEAR temp294.
    temp294-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp294-text = `Unknown`.
    INSERT temp294 INTO TABLE temp293.
    CLEAR temp294.
    temp294-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp294-text = `Thank you`.
    temp294-alt = `Thank you`.
    INSERT temp294 INTO TABLE temp293.
    CLEAR temp294.
    temp294-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp294-source = `T_ITEMS`.
    CLEAR temp61.
    temp62-name = `POS`.
    temp62-title = `Item`.
    INSERT temp62 INTO TABLE temp61.
    temp62-name = `TEXT`.
    temp62-title = `Text`.
    INSERT temp62 INTO TABLE temp61.
    temp294-t_column = temp61.
    INSERT temp294 INTO TABLE temp293.
    ms_form-t_element = temp293.
    CLEAR temp295.
    CLEAR temp296.
    temp296-language = `it`.
    temp296-text = `Delivery note`.
    temp296-translation = `Bolla di consegna`.
    INSERT temp296 INTO TABLE temp295.
    CLEAR temp296.
    temp296-language = `it`.
    temp296-text = `Delivery note {NUMBER}`.
    temp296-translation = `Bolla di consegna {NUMBER}`.
    INSERT temp296 INTO TABLE temp295.
    CLEAR temp296.
    temp296-language = `it`.
    temp296-text = `Page {page}`.
    temp296-translation = `Pagina {page}`.
    INSERT temp296 INTO TABLE temp295.
    CLEAR temp296.
    temp296-language = `it`.
    temp296-text = `Thank you`.
    temp296-translation = `Grazie`.
    INSERT temp296 INTO TABLE temp295.
    CLEAR temp296.
    temp296-language = `it`.
    temp296-text = `Dear {NAME}`.
    temp296-translation = `Ciao {NAME}`.
    INSERT temp296 INTO TABLE temp295.
    CLEAR temp296.
    temp296-language = `it`.
    temp296-text = `Item`.
    temp296-translation = `Pos.`.
    INSERT temp296 INTO TABLE temp295.
    CLEAR temp296.
    temp296-language = `it`.
    temp296-text = `Text`.
    temp296-translation = ``.
    INSERT temp296 INTO TABLE temp295.
    CLEAR temp296.
    temp296-language = `it`.
    temp296-language = `fr`.
    temp296-text = `Dear {NAME}`.
    temp296-translation = `Bonjour {NAME}`.
    INSERT temp296 INTO TABLE temp295.
    ms_form-t_translation = temp295.
    ls_italian = zabapdoc_cl_adoc_pdf_form=>to_language( val      = ms_form
                                                               language = `it` ).
    cl_abap_unit_assert=>assert_equals( exp = `it` act = ls_italian-language ).
    cl_abap_unit_assert=>assert_equals( exp = `Bolla di consegna` act = ls_italian-title ).
    cl_abap_unit_assert=>assert_equals( exp = `Bolla di consegna {NUMBER}` act = ls_italian-header ).
    cl_abap_unit_assert=>assert_equals( exp = `Pagina {page}` act = ls_italian-footer ).
    cl_abap_unit_assert=>assert_equals( exp = `Pagina {page}` act = ls_italian-header_area-left ).
    cl_abap_unit_assert=>assert_equals( exp = `Grazie` act = ls_italian-footer_first-right ).
    temp298 = sy-tabix.
    READ TABLE ls_italian-t_element INDEX 1 ASSIGNING <temp297>.
    sy-tabix = temp298.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Ciao {NAME}` act = <temp297>-text ).
    temp300 = sy-tabix.
    READ TABLE ls_italian-t_element INDEX 2 ASSIGNING <temp299>.
    sy-tabix = temp300.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Unknown` act = <temp299>-text ).
    temp302 = sy-tabix.
    READ TABLE ls_italian-t_element INDEX 3 ASSIGNING <temp301>.
    sy-tabix = temp302.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Thank you` act = <temp301>-text ).
    temp304 = sy-tabix.
    READ TABLE ls_italian-t_element INDEX 3 ASSIGNING <temp303>.
    sy-tabix = temp304.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Grazie` act = <temp303>-alt ).
    temp306 = sy-tabix.
    READ TABLE ls_italian-t_element INDEX 4 ASSIGNING <temp305>.
    sy-tabix = temp306.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp64 = sy-tabix.
    READ TABLE <temp305>-t_column INDEX 1 ASSIGNING <temp63>.
    sy-tabix = temp64.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Pos.` act = <temp63>-title ).
    temp308 = sy-tabix.
    READ TABLE ls_italian-t_element INDEX 4 ASSIGNING <temp307>.
    sy-tabix = temp308.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp66 = sy-tabix.
    READ TABLE <temp307>-t_column INDEX 2 ASSIGNING <temp65>.
    sy-tabix = temp66.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Text` act = <temp65>-title ).
    " the translations stay with the form: it can be translated again
    ls_french = zabapdoc_cl_adoc_pdf_form=>to_language( val      = ls_italian
                                                              language = `fr` ).
    temp310 = sy-tabix.
    READ TABLE ls_french-t_element INDEX 1 ASSIGNING <temp309>.
    sy-tabix = temp310.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Ciao {NAME}` act = <temp309>-text ).
    ls_french = zabapdoc_cl_adoc_pdf_form=>to_language( val      = ms_form
                                                        language = `fr` ).
    temp312 = sy-tabix.
    READ TABLE ls_french-t_element INDEX 1 ASSIGNING <temp311>.
    sy-tabix = temp312.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Bonjour {NAME}` act = <temp311>-text ).
    cl_abap_unit_assert=>assert_equals( exp = `Delivery note` act = ls_french-title ).
  ENDMETHOD.

  METHOD translate_language.
    " not case-sensitive; a region without translations of its own takes
    " those of its language; without a language the form is the form
    DATA temp313 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp314 LIKE LINE OF temp313.
    DATA temp315 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_translation.
    DATA temp316 LIKE LINE OF temp315.
    DATA ls_form TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp317> LIKE LINE OF ls_form-t_element.
    DATA temp318 LIKE sy-tabix.
    FIELD-SYMBOLS <temp319> LIKE LINE OF ls_form-t_element.
    DATA temp320 LIKE sy-tabix.
    FIELD-SYMBOLS <temp321> LIKE LINE OF ls_form-t_element.
    DATA temp322 LIKE sy-tabix.
    CLEAR temp313.
    temp314-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp314-text = `Colour`.
    INSERT temp314 INTO TABLE temp313.
    ms_form-t_element = temp313.
    CLEAR temp315.
    temp316-language = `it`.
    temp316-text = `Colour`.
    temp316-translation = `Colore`.
    INSERT temp316 INTO TABLE temp315.
    temp316-language = `en-US`.
    temp316-text = `Colour`.
    temp316-translation = `Color`.
    INSERT temp316 INTO TABLE temp315.
    ms_form-t_translation = temp315.
    ls_form = zabapdoc_cl_adoc_pdf_form=>to_language( val      = ms_form
                                                            language = `IT-ch` ).
    temp318 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp317>.
    sy-tabix = temp318.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Colore` act = <temp317>-text ).
    cl_abap_unit_assert=>assert_equals( exp = `IT-ch` act = ls_form-language ).
    ls_form = zabapdoc_cl_adoc_pdf_form=>to_language( val      = ms_form
                                                      language = `en-us` ).
    temp320 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp319>.
    sy-tabix = temp320.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Color` act = <temp319>-text ).
    " en has none: en-US is no fallback for it
    ls_form = zabapdoc_cl_adoc_pdf_form=>to_language( val      = ms_form
                                                      language = `en` ).
    temp322 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp321>.
    sy-tabix = temp322.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Colour` act = <temp321>-text ).
    cl_abap_unit_assert=>assert_equals( exp = `en` act = ls_form-language ).
    ms_form-language = `en-GB`.
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabapdoc_cl_adoc_pdf_form=>to_language( val      = ms_form
                                                                                      language = `` ) ).
  ENDMETHOD.

  METHOD translate_sums.
    " the texts of the sums: the form's, or the ones a table prints
    " without being told - those stay empty when they have no translation
    DATA temp323 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp324 LIKE LINE OF temp323.
    DATA temp67 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp68 LIKE LINE OF temp67.
    DATA temp7 TYPE string_table.
    DATA temp325 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_translation.
    DATA temp326 LIKE LINE OF temp325.
    DATA ls_form TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp327> LIKE LINE OF ls_form-t_element.
    DATA temp328 LIKE sy-tabix.
    FIELD-SYMBOLS <temp329> LIKE LINE OF ls_form-t_element.
    DATA temp330 LIKE sy-tabix.
    FIELD-SYMBOLS <temp331> LIKE LINE OF ls_form-t_element.
    DATA temp332 LIKE sy-tabix.
    FIELD-SYMBOLS <temp333> LIKE LINE OF ls_form-t_element.
    DATA temp334 LIKE sy-tabix.
    DATA temp335 TYPE string_table.
    CLEAR temp323.
    temp324-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp324-source = `T_ITEMS`.
    CLEAR temp67.
    temp68-name = `TEXT`.
    INSERT temp68 INTO TABLE temp67.
    temp68-name = `POS`.
    INSERT temp68 INTO TABLE temp67.
    temp324-t_column = temp67.
    CLEAR temp324-options.
    CLEAR temp7.
    INSERT `POS` INTO TABLE temp7.
    temp324-options-t_sum = temp7.
    temp324-options-carry = abap_true.
    temp324-options-carry_text = `To the next page`.
    INSERT temp324 INTO TABLE temp323.
    ms_form-t_element = temp323.
    CLEAR temp325.
    temp326-language = `it`.
    temp326-text = `Total`.
    temp326-translation = `Totale`.
    INSERT temp326 INTO TABLE temp325.
    temp326-text = `To the next page`.
    temp326-translation = `Riporto`.
    INSERT temp326 INTO TABLE temp325.
    ms_form-t_translation = temp325.
    ls_form = zabapdoc_cl_adoc_pdf_form=>to_language( val      = ms_form
                                                            language = `it` ).
    temp328 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp327>.
    sy-tabix = temp328.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Totale` act = <temp327>-options-total_text ).
    temp330 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp329>.
    sy-tabix = temp330.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Riporto` act = <temp329>-options-carry_text ).
    temp332 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp331>.
    sy-tabix = temp332.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp331>-options-brought_text ).
    temp334 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp333>.
    sy-tabix = temp334.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp333>-options-subtotal_text ).
    " what a translator is given: the texts that are printed
    CLEAR temp335.
    INSERT `Total` INTO TABLE temp335.
    INSERT `To the next page` INTO TABLE temp335.
    INSERT `Brought forward` INTO TABLE temp335.
    cl_abap_unit_assert=>assert_equals(
        exp = temp335
        act = zabapdoc_cl_adoc_pdf_form=>texts( ms_form ) ).
  ENDMETHOD.

  METHOD translate_lists_texts.
    DATA temp337 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp338 LIKE LINE OF temp337.
    DATA temp69 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp70 LIKE LINE OF temp69.
    DATA temp339 TYPE string_table.
    " each text once, in the order of the form; no barcode, nothing empty
    ms_form-title = `Note`.
    ms_form-footer = `Page {page}`.
    ms_form-header_area-right = `Note`.
    CLEAR temp337.
    CLEAR temp338.
    temp338-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp338-text = `Hello`.
    INSERT temp338 INTO TABLE temp337.
    CLEAR temp338.
    temp338-type = zabapdoc_cl_adoc_pdf_form=>cs_type-line.
    INSERT temp338 INTO TABLE temp337.
    CLEAR temp338.
    temp338-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp338-text = `4711`.
    INSERT temp338 INTO TABLE temp337.
    CLEAR temp338.
    temp338-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp338-alt = `The logo`.
    INSERT temp338 INTO TABLE temp337.
    CLEAR temp338.
    temp338-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    CLEAR temp69.
    CLEAR temp70.
    temp70-name = `POS`.
    temp70-title = `Item`.
    INSERT temp70 INTO TABLE temp69.
    CLEAR temp70.
    temp70-name = `TEXT`.
    INSERT temp70 INTO TABLE temp69.
    temp338-t_column = temp69.
    INSERT temp338 INTO TABLE temp337.
    CLEAR temp338.
    temp338-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp338-text = `Hello`.
    INSERT temp338 INTO TABLE temp337.
    ms_form-t_element = temp337.
    CLEAR temp339.
    INSERT `Note` INTO TABLE temp339.
    INSERT `Page {page}` INTO TABLE temp339.
    INSERT `Hello` INTO TABLE temp339.
    INSERT `The logo` INTO TABLE temp339.
    INSERT `Item` INTO TABLE temp339.
    cl_abap_unit_assert=>assert_equals(
        exp = temp339
        act = zabapdoc_cl_adoc_pdf_form=>texts( ms_form ) ).
  ENDMETHOD.

  METHOD translate_printed.
    DATA temp341 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp342 LIKE LINE OF temp341.
    DATA temp343 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_translation.
    DATA temp344 LIKE LINE OF temp343.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_hex TYPE string.
    DATA temp82 TYPE xsdboolean.
    DATA temp83 TYPE xsdboolean.
    DATA lo_demo TYPE REF TO zabapdoc_cl_adoc_pdf_demo.
    DATA temp84 TYPE xsdboolean.
    " asked for a language, a form is printed in it and says so
    ms_form-language = `en`.
    CLEAR temp341.
    temp342-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp342-text = `Dear {NAME}`.
    INSERT temp342 INTO TABLE temp341.
    ms_form-t_element = temp341.
    CLEAR temp343.
    temp344-language = `it`.
    temp344-text = `Dear {NAME}`.
    temp344-translation = `Ciao {NAME}`.
    INSERT temp344 INTO TABLE temp343.
    ms_form-t_translation = temp343.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val      = ms_form
                                                     data     = ms_data
                                                     language = `it` ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `Ciao Ada` ) ).
    " without data: the placeholders, translated
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val      = ms_form
                                               language = `it` ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `Ciao {NAME}` ) ).
    lv_hex = zabapdoc_cl_adoc_pdf_form=>render( val      = ms_form
                                                data     = ms_data
                                                language = `it` ).
    temp82 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/Lang <6974>` ) ).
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
    DATA temp345 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_translation.
    DATA temp346 LIKE LINE OF temp345.
    DATA lv_text TYPE string.
    DATA temp85 TYPE xsdboolean.
    CLEAR temp345.
    temp346-language = `it`.
    temp346-text = |Dear \{NAME\},\nthank you|.
    temp346-translation = |Ciao \{NAME\},\ngrazie|.
    INSERT temp346 INTO TABLE temp345.
    ms_form-t_translation = temp345.
    lv_text = zabapdoc_cl_adoc_pdf_form=>stringify( ms_form ).
    temp85 = boolc( lv_text CS
`<T_TRANSLATION><item><LANGUAGE>it</LANGUAGE><TEXT>Dear {NAME},&#10;thank you</TEXT>` &&
`<TRANSLATION>Ciao {NAME},&#10;grazie</TRANSLATION></item></T_TRANSLATION>` ).
    cl_abap_unit_assert=>assert_true( temp85 ).
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabapdoc_cl_adoc_pdf_form=>parse( lv_text ) ).
  ENDMETHOD.

  METHOD html_element.
    " an element that is HTML: flowed where it stands, in the font and
    " the size of the element; what follows goes on below it
    DATA temp347 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp348 LIKE LINE OF temp347.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_content TYPE string.
    DATA lo_courier TYPE REF TO zabapdoc_if_adoc_pdf_font.
    DATA temp86 TYPE xsdboolean.
    DATA temp87 TYPE xsdboolean.
    DATA temp88 TYPE xsdboolean.
    DATA lv_holder TYPE string.
    DATA temp89 TYPE xsdboolean.
    DATA temp349 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp350 LIKE LINE OF temp349.
    DATA lt_unknown TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    CLEAR temp347.
    CLEAR temp348.
    temp348-type = zabapdoc_cl_adoc_pdf_form=>cs_type-html.
    temp348-text = `<p>No. <b>{NUMBER}</b></p><ul><li>{HEAD-CITY}</li></ul>`.
    temp348-font = `Courier`.
    temp348-size = 10.
    INSERT temp348 INTO TABLE temp347.
    CLEAR temp348.
    temp348-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp348-text = `after`.
    INSERT temp348 INTO TABLE temp347.
    ms_form-t_element = temp347.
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
    CLEAR temp349.
    temp350-type = zabapdoc_cl_adoc_pdf_form=>cs_type-html.
    temp350-text = `<p>{NOPE}</p>`.
    INSERT temp350 INTO TABLE temp349.
    ms_form-t_element = temp349.
    lt_unknown = zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                         data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_unknown ) ).
  ENDMETHOD.

  METHOD html_values_are_text.
    DATA temp351 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp352 LIKE LINE OF temp351.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp90 TYPE xsdboolean.
    " a value is text, whatever is in it: no tag, no entity
    ms_data-name = `<b>A&amp;B</b>`.
    CLEAR temp351.
    temp352-type = zabapdoc_cl_adoc_pdf_form=>cs_type-html.
    temp352-text = `<p title="{NAME}">x {NAME} &amp; y</p>`.
    temp352-font = `Courier`.
    INSERT temp352 INTO TABLE temp351.
    ms_form-t_element = temp351.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                     data = ms_data ).
    temp90 = boolc( lo_pdf->page( 1 )->content( ) CS
|{ lo_pdf->font( `Courier` )->encode( `x <b>A&amp;B</b> & y` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp90 ).
  ENDMETHOD.

  METHOD right_to_left_form.
    DATA temp353 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp354 LIKE LINE OF temp353.
    DATA temp71 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp72 LIKE LINE OF temp71.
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
    CLEAR temp353.
    CLEAR temp354.
    temp354-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp354-text = `ab`.
    temp354-font = `Courier`.
    INSERT temp354 INTO TABLE temp353.
    CLEAR temp354.
    temp354-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp354-text = `cd`.
    temp354-font = `Courier`.
    temp354-align = `L`.
    INSERT temp354 INTO TABLE temp353.
    CLEAR temp354.
    temp354-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp354-source = `T_ITEMS`.
    temp354-font = `Courier`.
    CLEAR temp71.
    temp72-name = `POS`.
    temp72-width = 20.
    INSERT temp72 INTO TABLE temp71.
    temp72-name = `TEXT`.
    temp72-width = 30.
    INSERT temp72 INTO TABLE temp71.
    temp354-t_column = temp71.
    INSERT temp354 INTO TABLE temp353.
    ms_form-t_element = temp353.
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
    DATA temp355 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp356 LIKE LINE OF temp355.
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
    CLEAR temp355.
    CLEAR temp356.
    temp356-type = zabapdoc_cl_adoc_pdf_form=>cs_type-html.
    temp356-x = 30.
    temp356-y = 50.
    temp356-w = 20.
    temp356-h = 5.
    temp356-text = `<p>aaaa bbbb cccc</p><p>dd</p>`.
    temp356-font = `Courier`.
    INSERT temp356 INTO TABLE temp355.
    CLEAR temp356.
    temp356-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp356-x = 30.
    temp356-y = 60.
    temp356-text = `below`.
    temp356-font = `Courier`.
    INSERT temp356 INTO TABLE temp355.
    ms_form-t_element = temp355.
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

  METHOD markup_over_line_feeds.
    " a fixed text, with a width and without one
    DATA temp357 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp358 LIKE LINE OF temp357.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_bold TYPE string.
    DATA lv_content TYPE string.
    CLEAR temp357.
    CLEAR temp358.
    temp358-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp358-fixed = abap_true.
    temp358-markup = abap_true.
    temp358-x = 20.
    temp358-y = 100.
    temp358-w = 50.
    temp358-text = |<b>one\ntwo</b>|.
    INSERT temp358 INTO TABLE temp357.
    CLEAR temp358.
    temp358-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp358-fixed = abap_true.
    temp358-markup = abap_true.
    temp358-x = 20.
    temp358-y = 150.
    temp358-text = |<b>six\nten</b>|.
    INSERT temp358 INTO TABLE temp357.
    ms_form-t_element = temp357.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    lv_bold = |/{ lo_pdf->font( `Helvetica-Bold` )->resource( ) } |.
    lv_content = lo_pdf->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 4 act = count( val = lv_content sub = |BT { lv_bold }| ) ).
    cl_abap_unit_assert=>assert_equals( exp = 4 act = count( val = lv_content sub = `BT ` ) ).
  ENDMETHOD.

  METHOD source_by_path.
    " the rows of a table, of a block and the bytes of an image in a
    " structure of the data: named by their path, as fields( ) lists them
    DATA lo_order TYPE REF TO lcl_order.
    DATA temp359 TYPE lcl_order=>ty_s_order-t_items.
    DATA temp360 LIKE LINE OF temp359.
    DATA temp361 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp362 LIKE LINE OF temp361.
    DATA temp73 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp74 LIKE LINE OF temp73.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp101 TYPE xsdboolean.
    CREATE OBJECT lo_order TYPE lcl_order.
    CLEAR temp359.
    temp360-pos = 20.
    temp360-text = `Bolt`.
    INSERT temp360 INTO TABLE temp359.
    lo_order->order-t_items = temp359.
    lo_order->order-logo = image_rgb( ).
    CLEAR temp361.
    CLEAR temp362.
    temp362-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp362-source = `ORDER-T_ITEMS`.
    CLEAR temp73.
    temp74-name = `TEXT`.
    temp74-title = `Item`.
    INSERT temp74 INTO TABLE temp73.
    temp362-t_column = temp73.
    INSERT temp362 INTO TABLE temp361.
    CLEAR temp362.
    temp362-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp362-name = `item`.
    temp362-source = `order-t_items`.
    INSERT temp362 INTO TABLE temp361.
    CLEAR temp362.
    temp362-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp362-block = `item`.
    temp362-text = `Item {POS}`.
    INSERT temp362 INTO TABLE temp361.
    CLEAR temp362.
    temp362-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp362-source = `ORDER-LOGO`.
    temp362-w = 10.
    INSERT temp362 INTO TABLE temp361.
    ms_form-t_element = temp361.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                                           data = lo_order ) ).
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                     data = lo_order ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Bolt` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Item 20` ) ).
    temp101 = boolc( lo_pdf->page( 1 )->content( ) CS `/I1 Do` ).
    cl_abap_unit_assert=>assert_true( temp101 ).
  ENDMETHOD.

  METHOD block_values_are_text.
    " braces in a value of a row are text: they name nothing of the data
    DATA temp363 TYPE ltcl_form=>ty_s_data-t_items.
    DATA temp364 LIKE LINE OF temp363.
    DATA temp365 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp366 LIKE LINE OF temp365.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp367 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp368 LIKE LINE OF temp367.
    CLEAR temp363.
    temp364-pos = 1.
    temp364-text = `<{NAME}>`.
    INSERT temp364 INTO TABLE temp363.
    ms_data-t_items = temp363.
    CLEAR temp365.
    CLEAR temp366.
    temp366-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp366-name = `item`.
    temp366-source = `T_ITEMS`.
    INSERT temp366 INTO TABLE temp365.
    CLEAR temp366.
    temp366-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp366-block = `item`.
    temp366-text = `{TEXT} for {NAME}`.
    INSERT temp366 INTO TABLE temp365.
    CLEAR temp366.
    temp366-type = zabapdoc_cl_adoc_pdf_form=>cs_type-html.
    temp366-block = `item`.
    temp366-text = `<p>html {TEXT}</p>`.
    INSERT temp366 INTO TABLE temp365.
    ms_form-t_element = temp365.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                     data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `<{NAME}> for Ada` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `html <{NAME}>` ) ).

    ms_form-absolute = abap_true.
    CLEAR temp367.
    CLEAR temp368.
    temp368-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp368-name = `item`.
    temp368-source = `T_ITEMS`.
    temp368-x = 20.
    temp368-y = 50.
    temp368-h = 10.
    INSERT temp368 INTO TABLE temp367.
    CLEAR temp368.
    temp368-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp368-block = `item`.
    temp368-w = 100.
    temp368-text = `{TEXT} for {NAME}`.
    INSERT temp368 INTO TABLE temp367.
    ms_form-t_element = temp367.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                               data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `<{NAME}> for Ada` ) ).
  ENDMETHOD.

  METHOD barcode_turned_no_value.
    DATA temp369 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp370 LIKE LINE OF temp369.
    DATA lv_content TYPE string.
    TYPES temp1 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_word TYPE temp1.
    DATA lv_saved TYPE i.
    DATA lv_word LIKE LINE OF lt_word.
    " nothing to encode: what follows it is not turned with it
    CLEAR ms_data-name.
    CLEAR temp369.
    CLEAR temp370.
    temp370-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp370-fixed = abap_true.
    temp370-x = 20.
    temp370-y = 20.
    temp370-w = 50.
    temp370-h = 10.
    temp370-angle = 90.
    temp370-text = `{NAME}`.
    INSERT temp370 INTO TABLE temp369.
    CLEAR temp370.
    temp370-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp370-fixed = abap_true.
    temp370-x = 20.
    temp370-y = 60.
    temp370-text = `After`.
    INSERT temp370 INTO TABLE temp369.
    ms_form-t_element = temp369.
    lv_content = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                         data = ms_data )->page( 1 )->content( ).
    lv_content = replace( val = lv_content sub = |\n| with = ` ` occ = 0 ).
    SPLIT lv_content AT ` ` INTO TABLE lt_word.
    lv_saved = 0.
    LOOP AT lt_word INTO lv_word.
      CASE lv_word.
        WHEN `q`.
          lv_saved = lv_saved + 1.
        WHEN `Q`.
          lv_saved = lv_saved - 1.
      ENDCASE.
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( exp = 0 act = lv_saved ).
  ENDMETHOD.

  METHOD condition_with_a_value.
    " printed when the component has the value - and with ! when it has not
    DATA temp371 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp372 LIKE LINE OF temp371.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lt_unknown TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_unknown.
    FIELD-SYMBOLS <temp373> LIKE LINE OF lt_unknown.
    DATA temp374 LIKE sy-tabix.
    FIELD-SYMBOLS <temp75> LIKE LINE OF lt_unknown.
    DATA temp76 LIKE sy-tabix.
    CLEAR temp371.
    CLEAR temp372.
    temp372-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp372-text = `is Ada`.
    temp372-condition = `NAME=Ada`.
    INSERT temp372 INTO TABLE temp371.
    CLEAR temp372.
    temp372-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp372-text = `is Bob`.
    temp372-condition = `NAME=Bob`.
    INSERT temp372 INTO TABLE temp371.
    CLEAR temp372.
    temp372-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp372-text = `not Ada`.
    temp372-condition = `!NAME=Ada`.
    INSERT temp372 INTO TABLE temp371.
    CLEAR temp372.
    temp372-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp372-text = `not Bob`.
    temp372-condition = `! name = Bob`.
    INSERT temp372 INTO TABLE temp371.
    CLEAR temp372.
    temp372-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp372-text = `number`.
    temp372-condition = `NUMBER=4711`.
    INSERT temp372 INTO TABLE temp371.
    CLEAR temp372.
    temp372-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp372-text = `none`.
    temp372-condition = `NONE=1`.
    INSERT temp372 INTO TABLE temp371.
    CLEAR temp372.
    temp372-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp372-name = `item`.
    temp372-source = `T_ITEMS`.
    INSERT temp372 INTO TABLE temp371.
    CLEAR temp372.
    temp372-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp372-block = `item`.
    temp372-text = `Item {POS}`.
    temp372-condition = `TEXT=Bolt`.
    INSERT temp372 INTO TABLE temp371.
    ms_form-t_element = temp371.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                     data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `is Ada` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_pdf page = 1 text = `is Bob` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_pdf page = 1 text = `not Ada` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `not Bob` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `number` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_pdf page = 1 text = `none` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_pdf page = 1 text = `Item 10` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Item 20` ) ).
    " the one name the data does not have is reported, the others are not
    lt_unknown = zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                         data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_unknown ) ).
    temp374 = sy-tabix.
    READ TABLE lt_unknown INDEX 1 ASSIGNING <temp373>.
    sy-tabix = temp374.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp76 = sy-tabix.
    READ TABLE lt_unknown INDEX 1 ASSIGNING <temp75>.
    sy-tabix = temp76.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `NONE=1 CONDITION` act = |{ <temp373>-name } { <temp75>-part }| ).
  ENDMETHOD.

  METHOD resolve_choice.
    " a code as the text it stands for; one that is not in the list is
    " printed as it is
    DATA temp375 TYPE lcl_choice=>ty_s_data.
    DATA temp376 TYPE lcl_choice=>ty_s_data.
    DATA temp377 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp378 LIKE LINE OF temp377.
    CLEAR temp375.
    temp375-name = `Ada`.
    temp375-t = `x`.
    cl_abap_unit_assert=>assert_equals(
        exp = `Woman, 1: Man`
        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{NAME:choice:Bob=Man;Ada=Woman}, {T:choice:x=1: Man}`
                                                  data = temp375 ) ).
    CLEAR temp376.
    temp376-name = `Eve`.
    cl_abap_unit_assert=>assert_equals(
        exp = `Eve//`
        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{NAME:choice:Bob=Man;Ada=Woman}/{T:choice:Bob=Man}/{T:choice}`
                                                  data = temp376 ) ).
    CLEAR temp377.
    temp378-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp378-text = `{NAME:choice:A=B}`.
    INSERT temp378 INTO TABLE temp377.
    ms_form-t_element = temp377.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                                           data = ms_data ) ).
  ENDMETHOD.

  METHOD resolve_inner_brace.
    DATA temp379 TYPE string_table.
    " a brace that is text in front of a placeholder does not hide it
    cl_abap_unit_assert=>assert_equals(
        exp = `{a, Ada} {{Ada} { {none} Ada`
        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = `{a, {NAME}} {{{NAME}} { {none} {NAME}`
                                                  data = ms_data ) ).
    CLEAR temp379.
    INSERT `NAME` INTO TABLE temp379.
    cl_abap_unit_assert=>assert_equals(
        exp = temp379
        act = zabapdoc_cl_adoc_pdf_form=>placeholders( `{a, {NAME}}` ) ).
  ENDMETHOD.

  METHOD resolve_escaped_brace.
    " a brace behind which a word joiner (U+2060) stands is text: the
    " character has no width and is not written
    DATA lv_joiner TYPE string.
    DATA lv_text TYPE string.
    DATA temp381 TYPE string_table.
    DATA temp383 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp384 LIKE LINE OF temp383.
    lv_joiner = zabapdoc_cl_adoc_pdf_font_std=>char( 8288 ).
    lv_text = |\{{ lv_joiner }NAME\} is \{NAME\}|.
    cl_abap_unit_assert=>assert_equals( exp = |\{{ lv_joiner }NAME\} is Ada|
                                        act = zabapdoc_cl_adoc_pdf_form=>resolve( val  = lv_text
                                                                                  data = ms_data ) ).
    CLEAR temp381.
    INSERT `NAME` INTO TABLE temp381.
    cl_abap_unit_assert=>assert_equals( exp = temp381
                                        act = zabapdoc_cl_adoc_pdf_form=>placeholders( lv_text ) ).
    CLEAR temp383.
    temp384-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp384-text = lv_text.
    INSERT temp384 INTO TABLE temp383.
    ms_form-t_element = temp383.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_form=>check( val  = ms_form
                                                                           data = ms_data ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf  = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                                                                      data = ms_data )
                                                             page = 1
                                                             text = `{NAME} is Ada` ) ).
  ENDMETHOD.

  METHOD bookmark_of_a_markup_text.
    " the outline has the text of a heading, not its markup
    DATA temp385 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp386 LIKE LINE OF temp385.
    DATA temp387 TYPE string.
    DATA lv_hex LIKE temp387.
    DATA temp102 TYPE xsdboolean.
    DATA temp103 TYPE xsdboolean.
    CLEAR temp385.
    CLEAR temp386.
    temp386-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp386-text = |<b>Chapter</b> \{NAME\}\n1 <lt> 2|.
    temp386-bookmark = 1.
    temp386-markup = abap_true.
    INSERT temp386 INTO TABLE temp385.
    CLEAR temp386.
    temp386-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp386-text = `<i>Fixed</i>`.
    temp386-bookmark = 1.
    temp386-markup = abap_true.
    temp386-fixed = abap_true.
    temp386-x = 20.
    temp386-y = 200.
    INSERT temp386 INTO TABLE temp385.
    ms_form-t_element = temp385.
    temp387 = zabapdoc_cl_adoc_pdf_form=>build( val = ms_form
data = ms_data )->render( ).
    lv_hex = temp387.
    temp102 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
|/Title <{ zabapdoc_cl_adoc_pdf_writer=>hex_utf16( `Chapter Ada 1 < 2` ) }>| ) ).
    cl_abap_unit_assert=>assert_true(
        temp102 ).
    temp103 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
|/Title <{ zabapdoc_cl_adoc_pdf_writer=>hex_utf16( `Fixed` ) }>| ) ).
    cl_abap_unit_assert=>assert_true(
        temp103 ).
  ENDMETHOD.

  METHOD to_absolute_block.
    " a block of the flow is a block of the canvas: its elements stand from
    " the top of the block, and what is hidden takes no room
    DATA temp388 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp389 LIKE LINE OF temp388.
    DATA ls_absolute TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA ls_item TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp77> LIKE LINE OF ls_absolute-t_element.
    DATA temp78 LIKE sy-tabix.
    DATA ls_a TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp79> LIKE LINE OF ls_absolute-t_element.
    DATA temp80 LIKE sy-tabix.
    DATA ls_b TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp81> LIKE LINE OF ls_absolute-t_element.
    DATA temp82 LIKE sy-tabix.
    DATA ls_below TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp83> LIKE LINE OF ls_absolute-t_element.
    DATA temp84 LIKE sy-tabix.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    CLEAR temp388.
    CLEAR temp389.
    temp389-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp389-name = `gone`.
    temp389-text = `gone`.
    temp389-hidden = abap_true.
    INSERT temp389 INTO TABLE temp388.
    CLEAR temp389.
    temp389-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
    temp389-name = `item`.
    temp389-source = `T_ITEMS`.
    INSERT temp389 INTO TABLE temp388.
    CLEAR temp389.
    temp389-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp389-name = `a`.
    temp389-block = `item`.
    temp389-text = `Item {POS}`.
    INSERT temp389 INTO TABLE temp388.
    CLEAR temp389.
    temp389-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp389-name = `b`.
    temp389-block = `item`.
    temp389-text = `Text {TEXT}`.
    INSERT temp389 INTO TABLE temp388.
    CLEAR temp389.
    temp389-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp389-name = `below`.
    temp389-text = `below`.
    INSERT temp389 INTO TABLE temp388.
    ms_form-t_element = temp388.
    ls_absolute = zabapdoc_cl_adoc_pdf_form=>to_absolute( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 5 act = lines( ls_absolute-t_element ) ).
    temp78 = sy-tabix.
    READ TABLE ls_absolute-t_element WITH KEY name = `item` ASSIGNING <temp77>.
    sy-tabix = temp78.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_item = <temp77>.
    temp80 = sy-tabix.
    READ TABLE ls_absolute-t_element WITH KEY name = `a` ASSIGNING <temp79>.
    sy-tabix = temp80.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_a = <temp79>.
    temp82 = sy-tabix.
    READ TABLE ls_absolute-t_element WITH KEY name = `b` ASSIGNING <temp81>.
    sy-tabix = temp82.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_b = <temp81>.
    temp84 = sy-tabix.
    READ TABLE ls_absolute-t_element WITH KEY name = `below` ASSIGNING <temp83>.
    sy-tabix = temp84.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_below = <temp83>.
    cl_abap_unit_assert=>assert_equals( exp = `20.00 20.00 8.82` act = |{ ls_item-x } { ls_item-y } { ls_item-h }| ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 0.00 item` act = |{ ls_a-x } { ls_a-y } { ls_a-block }| ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 4.41 item` act = |{ ls_b-x } { ls_b-y } { ls_b-block }| ).
    cl_abap_unit_assert=>assert_equals( exp = `28.82` act = |{ ls_below-y }| ).
    " printed: every row once, one below the other
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( val  = ls_absolute
                                                     data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Item 10` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Text Bolt` ) ).
  ENDMETHOD.

  METHOD to_absolute_paragraphs.
    DATA temp390 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp391 LIKE LINE OF temp390.
    DATA ls_absolute TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp392> LIKE LINE OF ls_absolute-t_element.
    DATA temp393 LIKE sy-tabix.
    " the space around the paragraphs of the flow is there on the canvas too
    ms_form-space_after = 5.
    CLEAR temp390.
    temp391-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp391-text = `a`.
    INSERT temp391 INTO TABLE temp390.
    temp391-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp391-text = `b`.
    INSERT temp391 INTO TABLE temp390.
    ms_form-t_element = temp390.
    ls_absolute = zabapdoc_cl_adoc_pdf_form=>to_absolute( ms_form ).
    temp393 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 2 ASSIGNING <temp392>.
    sy-tabix = temp393.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `29.41` act = |{ <temp392>-y }| ).
  ENDMETHOD.

  METHOD absolute_beside_a_table.
    " two tables side by side: what stands below both follows the longer
    " one, in whatever order the form has them
    DATA temp394 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    DATA temp395 LIKE LINE OF temp394.
    DATA lt_column LIKE temp394.
TYPES BEGIN OF ty_s_two.
TYPES t_long TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.
TYPES t_short TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.
TYPES END OF ty_s_two.
    DATA ls_two TYPE ty_s_two.
      DATA temp396 TYPE ltcl_form=>ty_s_item.
    DATA temp397 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp398 LIKE LINE OF temp397.
    DATA lo_first TYPE REF TO zabapdoc_cl_adoc_pdf.
    FIELD-SYMBOLS <temp399> LIKE LINE OF ms_form-t_element.
    DATA temp400 LIKE sy-tabix.
    FIELD-SYMBOLS <temp401> LIKE LINE OF ms_form-t_element.
    DATA temp402 LIKE sy-tabix.
    DATA lo_second TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_below TYPE string.
    DATA lv_first TYPE string.
    DATA lv_second TYPE string.
    CLEAR temp394.
    temp395-name = `TEXT`.
    temp395-title = `Item`.
    INSERT temp395 INTO TABLE temp394.
    lt_column = temp394.
    DO 20 TIMES.
      CLEAR temp396.
      temp396-pos = sy-index.
      temp396-text = `Nut`.
      INSERT temp396 INTO TABLE ls_two-t_long.
    ENDDO.
    ms_form-absolute = abap_true.
    CLEAR temp397.
    CLEAR temp398.
    temp398-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp398-x = 20.
    temp398-y = 50.
    temp398-w = 60.
    temp398-h = 20.
    temp398-source = `t_long`.
    temp398-t_column = lt_column.
    INSERT temp398 INTO TABLE temp397.
    CLEAR temp398.
    temp398-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    temp398-x = 100.
    temp398-y = 50.
    temp398-w = 60.
    temp398-h = 20.
    temp398-source = `t_short`.
    temp398-t_column = lt_column.
    INSERT temp398 INTO TABLE temp397.
    CLEAR temp398.
    temp398-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp398-x = 20.
    temp398-y = 80.
    temp398-text = `Below`.
    INSERT temp398 INTO TABLE temp397.
    ms_form-t_element = temp397.
    lo_first = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                       data = ls_two ).
    temp400 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp399>.
    sy-tabix = temp400.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp399>-source = `t_short`.
    temp402 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 2 ASSIGNING <temp401>.
    sy-tabix = temp402.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp401>-source = `t_long`.
    lo_second = zabapdoc_cl_adoc_pdf_form=>build( val  = ms_form
                                                        data = ls_two ).
    lv_below = |{ lo_first->font( `Helvetica` )->encode( `Below` ) } Tj|.
    lv_first = substring_before( val = lo_first->page( 1 )->content( )
                                       sub = lv_below ).
    lv_second = substring_before( val = lo_second->page( 1 )->content( )
                                        sub = lv_below ).
    cl_abap_unit_assert=>assert_equals( exp = segment( val = lv_second index = -3 sep = ` ` )
                                        act = segment( val = lv_first index = -3 sep = ` ` ) ).
  ENDMETHOD.

  METHOD absolute_break_at_a_place.
    DATA temp403 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp404 LIKE LINE OF temp403.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    " what stands at the place of a page break is on the next page, also
    " when the form has it in front of the break
    ms_form-absolute = abap_true.
    CLEAR temp403.
    CLEAR temp404.
    temp404-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp404-x = 20.
    temp404-y = 100.
    temp404-text = `Next`.
    INSERT temp404 INTO TABLE temp403.
    CLEAR temp404.
    temp404-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    temp404-y = 100.
    INSERT temp404 INTO TABLE temp403.
    ms_form-t_element = temp403.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_pdf page = 1 text = `Next` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 2 text = `Next` ) ).
  ENDMETHOD.

  METHOD image_starts_a_page.
    " an image and a barcode of the flow are not drawn across the end of
    " the page - one that is higher than a page stays where it is
    DATA temp405 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp406 LIKE LINE OF temp405.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp104 TYPE xsdboolean.
    DATA temp105 TYPE xsdboolean.
    DATA temp106 TYPE xsdboolean.
    DATA temp407 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp408 LIKE LINE OF temp407.
    CLEAR temp405.
    CLEAR temp406.
    temp406-type = zabapdoc_cl_adoc_pdf_form=>cs_type-spacer.
    temp406-h = 240.
    INSERT temp406 INTO TABLE temp405.
    CLEAR temp406.
    temp406-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp406-w = 40.
    temp406-image = image_rgb( ).
    INSERT temp406 INTO TABLE temp405.
    CLEAR temp406.
    temp406-type = zabapdoc_cl_adoc_pdf_form=>cs_type-spacer.
    temp406-h = 200.
    INSERT temp406 INTO TABLE temp405.
    CLEAR temp406.
    temp406-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    temp406-h = 30.
    temp406-text = `ABC`.
    INSERT temp406 INTO TABLE temp405.
    ms_form-t_element = temp405.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lo_pdf->page_count( ) ).
    temp104 = boolc( lo_pdf->page( 1 )->content( ) NS ` Do` ).
    cl_abap_unit_assert=>assert_true( temp104 ).
    temp105 = boolc( lo_pdf->page( 2 )->content( ) CS ` Do` ).
    cl_abap_unit_assert=>assert_true( temp105 ).
    temp106 = boolc( lo_pdf->page( 3 )->content( ) CS ` re` ).
    cl_abap_unit_assert=>assert_true( temp106 ).
    CLEAR temp407.
    CLEAR temp408.
    temp408-type = zabapdoc_cl_adoc_pdf_form=>cs_type-spacer.
    temp408-h = 10.
    INSERT temp408 INTO TABLE temp407.
    CLEAR temp408.
    temp408-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    temp408-h = 400.
    temp408-image = image_rgb( ).
    INSERT temp408 INTO TABLE temp407.
    ms_form-t_element = temp407.
    cl_abap_unit_assert=>assert_equals( exp = 1 act = zabapdoc_cl_adoc_pdf_form=>build( ms_form )->page_count( ) ).
  ENDMETHOD.

ENDCLASS.
