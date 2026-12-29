CLASS ltcl_layout DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_row,
        name TYPE string,
        qty  TYPE i,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    DATA mo_pdf    TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA mo_layout TYPE REF TO zabapdoc_cl_adoc_pdf_layout.
    DATA mo_font   TYPE REF TO zabapdoc_if_adoc_pdf_font.

    METHODS markup_escaped_bracket  FOR TESTING.
    METHODS table_right_to_left     FOR TESTING.
    METHODS indent_moves_the_margin FOR TESTING.
    METHODS right_to_left_lines     FOR TESTING.
    METHODS right_to_left_markup    FOR TESTING.
    METHODS right_to_left_justified FOR TESTING.
    METHODS tagged_paragraphs       FOR TESTING.
    METHODS tagged_over_pages       FOR TESTING.
    METHODS tagged_table            FOR TESTING.
    METHODS tagged_table_repeats    FOR TESTING.
    METHODS tagged_margins          FOR TESTING.

    METHODS setup.

    "! A new document and layout, as every test begins with
    METHODS fresh.

    METHODS wrap_at_width           FOR TESTING.
    METHODS wrap_exact_fit          FOR TESTING.
    METHODS wrap_long_word          FOR TESTING.
    METHODS wrap_beyond_16_bits     FOR TESTING.
    METHODS wrap_blanks             FOR TESTING.
    METHODS default_margins         FOR TESTING.
    METHODS margins_wider_than_page FOR TESTING.
    METHODS text_first_line         FOR TESTING.
    METHODS text_aligned            FOR TESTING.
    METHODS text_wraps              FOR TESTING.
    METHODS text_line_feeds         FOR TESTING.
    METHODS text_page_break         FOR TESTING.
    METHODS text_without_font       FOR TESTING.
    METHODS text_color              FOR TESTING.
    METHODS line_height_factor      FOR TESTING.
    METHODS space_and_cursor        FOR TESTING.
    METHODS page_break_explicit     FOR TESTING.
    METHODS rule_line               FOR TESTING.
    METHODS table_cells             FOR TESTING.
    METHODS table_cell_wraps        FOR TESTING.
    METHODS table_page_break        FOR TESTING.
    METHODS table_by_position       FOR TESTING.
    METHODS table_header_font       FOR TESTING.
    METHODS table_without_columns   FOR TESTING.
    METHODS table_from_texts        FOR TESTING.
    METHODS table_nested_component  FOR TESTING.
    METHODS table_total             FOR TESTING.
    METHODS table_subtotal          FOR TESTING.
    METHODS table_carry_over        FOR TESTING.
    METHODS table_carry_wrapped     FOR TESTING.
    METHODS table_row_higher_page   FOR TESTING.
    METHODS table_zebra             FOR TESTING.
    METHODS table_border_none       FOR TESTING.
    METHODS table_border_rows       FOR TESTING.
    METHODS table_barcode_column    FOR TESTING.
    METHODS table_matrix_column     FOR TESTING.
    METHODS table_barcode_invalid   FOR TESTING.
    METHODS area_lines_and_parts    FOR TESTING.
    METHODS area_first_page         FOR TESTING.
    METHODS area_image              FOR TESTING.
    METHODS markup_wraps            FOR TESTING.
    METHODS markup_plain_brackets   FOR TESTING.
    METHODS markup_fonts_and_lines  FOR TESTING.
    METHODS markup_font_styles      FOR TESTING.
    METHODS justified               FOR TESTING.
    METHODS justified_markup        FOR TESTING.
    METHODS paragraph_spacing       FOR TESTING.
    METHODS keep_lines_orphan       FOR TESTING.
    METHODS keep_lines_widow        FOR TESTING.
    METHODS keep_lines_together     FOR TESTING.

    "! Words of four characters, aa01 aa02 ...: 16 make a line
    METHODS words
      IMPORTING
        val           TYPE i
        from          TYPE i DEFAULT 1
      RETURNING
        VALUE(result) TYPE string.
    METHODS finish_page_numbers     FOR TESTING.
    METHODS finish_header           FOR TESTING.
    METHODS finish_once             FOR TESTING.
    METHODS finish_nothing_to_do    FOR TESTING.
    METHODS markup_over_line_feeds  FOR TESTING.
    METHODS table_sum_larger_than_values FOR TESTING.
    METHODS table_header_with_a_row FOR TESTING.
    METHODS markup_color_is_hex     FOR TESTING.

    METHODS num
      IMPORTING
        val           TYPE f
      RETURNING
        VALUE(result) TYPE string.

    "! How often a text is shown on a page
    METHODS shown
      IMPORTING
        page          TYPE i
        text          TYPE string
      RETURNING
        VALUE(result) TYPE i.

ENDCLASS.

CLASS ltcl_layout IMPLEMENTATION.

  METHOD setup.
    fresh( ).
  ENDMETHOD.

  METHOD fresh.
    " A4 in points with a margin of 50: the lines are 495.28 wide and end
    " at 791.89. Courier at 10 points: 6 points per character, a line
    " every 12.5 points, 59 lines per page
    mo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    mo_font = mo_pdf->font( `Courier` ).
    CREATE OBJECT mo_layout EXPORTING PDF = mo_pdf.
    mo_layout->set_margins( left   = 50
                            top    = 50
                            right  = 50
                            bottom = 50 ).
    mo_layout->set_font( mo_font ).
  ENDMETHOD.

  METHOD num.
    result = zabapdoc_cl_adoc_pdf_writer=>num( val ).
  ENDMETHOD.

  METHOD shown.
    result = count( val = mo_pdf->page( page )->content( )
                    sub = |{ mo_font->encode( text ) } Tj| ).
  ENDMETHOD.

  METHOD wrap_at_width.
    " 60 points are ten characters
    DATA lt_line TYPE string_table.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_line.
    DATA temp2 LIKE sy-tabix.
    FIELD-SYMBOLS <temp3> LIKE LINE OF lt_line.
    DATA temp4 LIKE sy-tabix.
    lt_line = mo_layout->wrap( val   = `aaaa bbbb cccc`
                                     width = 60 ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_line ) ).
    temp2 = sy-tabix.
    READ TABLE lt_line INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `aaaa bbbb` act = <temp1> ).
    temp4 = sy-tabix.
    READ TABLE lt_line INDEX 2 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `cccc` act = <temp3> ).
  ENDMETHOD.

  METHOD wrap_exact_fit.
    DATA lt_line TYPE string_table.
    FIELD-SYMBOLS <temp5> LIKE LINE OF lt_line.
    DATA temp6 LIKE sy-tabix.
    lt_line = mo_layout->wrap( val   = `aaaa bbbbb`
                                     width = 60 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_line ) ).
    temp6 = sy-tabix.
    READ TABLE lt_line INDEX 1 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `aaaa bbbbb` act = <temp5> ).

    lt_line = mo_layout->wrap( val   = `aaaa bbbbbb`
                               width = 60 ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_line ) ).
  ENDMETHOD.

  METHOD wrap_long_word.
    " a word wider than the line is cut; what follows goes on behind its rest
    DATA lt_line TYPE string_table.
    FIELD-SYMBOLS <temp7> LIKE LINE OF lt_line.
    DATA temp8 LIKE sy-tabix.
    FIELD-SYMBOLS <temp9> LIKE LINE OF lt_line.
    DATA temp10 LIKE sy-tabix.
    FIELD-SYMBOLS <temp11> LIKE LINE OF lt_line.
    DATA temp12 LIKE sy-tabix.
    FIELD-SYMBOLS <temp13> LIKE LINE OF lt_line.
    DATA temp14 LIKE sy-tabix.
    lt_line = mo_layout->wrap( val   = `ab xxxxxxxxxxxxxxxxxxxxxxxxx yy`
                                     width = 60 ).
    cl_abap_unit_assert=>assert_equals( exp = 4 act = lines( lt_line ) ).
    temp8 = sy-tabix.
    READ TABLE lt_line INDEX 1 ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `ab` act = <temp7> ).
    temp10 = sy-tabix.
    READ TABLE lt_line INDEX 2 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `xxxxxxxxxx` act = <temp9> ).
    temp12 = sy-tabix.
    READ TABLE lt_line INDEX 3 ASSIGNING <temp11>.
    sy-tabix = temp12.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `xxxxxxxxxx` act = <temp11> ).
    temp14 = sy-tabix.
    READ TABLE lt_line INDEX 4 ASSIGNING <temp13>.
    sy-tabix = temp14.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `xxxxx yy` act = <temp13> ).
  ENDMETHOD.

  METHOD wrap_beyond_16_bits.
    " an emoji is two characters of the string: a cut never goes between them
    DATA lv_emoji TYPE string.
    DATA lv_two TYPE string.
    DATA lt_line TYPE string_table.
    DATA temp15 TYPE string_table.
    DATA temp17 TYPE string_table.
    lv_emoji = zabapdoc_cl_adoc_pdf_font_std=>char( 128512 ).
    lv_two = lv_emoji && lv_emoji.
    lt_line = mo_layout->wrap( val   = lv_two && lv_two && lv_emoji
                                     width = 15 ).
    CLEAR temp15.
    INSERT lv_two INTO TABLE temp15.
    INSERT lv_two INTO TABLE temp15.
    INSERT lv_emoji INTO TABLE temp15.
    cl_abap_unit_assert=>assert_equals( exp = temp15
                                        act = lt_line ).
    lt_line = mo_layout->wrap_markup( val   = lv_two && lv_two && lv_emoji
                                      width = 15 ).
    CLEAR temp17.
    INSERT lv_two INTO TABLE temp17.
    INSERT lv_two INTO TABLE temp17.
    INSERT lv_emoji INTO TABLE temp17.
    cl_abap_unit_assert=>assert_equals( exp = temp17
                                        act = lt_line ).
  ENDMETHOD.

  METHOD wrap_blanks.
    DATA lt_line TYPE string_table.
    FIELD-SYMBOLS <temp19> LIKE LINE OF lt_line.
    DATA temp20 LIKE sy-tabix.
    lt_line = mo_layout->wrap( val   = `  a   b  `
                                     width = 60 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_line ) ).
    temp20 = sy-tabix.
    READ TABLE lt_line INDEX 1 ASSIGNING <temp19>.
    sy-tabix = temp20.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `a b` act = <temp19> ).
    cl_abap_unit_assert=>assert_initial( mo_layout->wrap( val   = ``
                                                          width = 60 ) ).
    cl_abap_unit_assert=>assert_initial( mo_layout->wrap( val   = `   `
                                                          width = 60 ) ).
  ENDMETHOD.

  METHOD margins_wider_than_page.
      DATA lv_case LIKE sy-index.
              DATA temp21 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
              DATA temp22 LIKE LINE OF temp21.
              DATA temp1 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_text_row.
              DATA temp2 TYPE string_table.
          DATA lx_error TYPE REF TO zabapdoc_cx_adoc_pdf_error.
          DATA temp4 TYPE xsdboolean.
    DATA temp23 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp24 LIKE LINE OF temp23.
    DATA temp3 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_text_row.
    DATA temp5 TYPE string_table.
    DATA temp6 TYPE xsdboolean.
    DATA temp7 TYPE xsdboolean.
    " no room between the margins: a text would have a character per line
    DO 3 TIMES.
      lv_case = sy-index.
      fresh( ).
      mo_layout->set_margins( left   = 300
                              top    = 50
                              right  = 300
                              bottom = 50 ).
      TRY.
          CASE lv_case.
            WHEN 1.
              mo_layout->text( `Hello` ).
            WHEN 2.
              mo_layout->rich_text( `<b>Hello</b>` ).
            WHEN 3.
              CLEAR temp21.
              temp22-name = `A`.
              INSERT temp22 INTO TABLE temp21.
              CLEAR temp1.
              CLEAR temp2.
              INSERT `one` INTO TABLE temp2.
              INSERT temp2 INTO TABLE temp1.
              mo_layout->table_text( columns = temp21
                                     rows    = temp1 ).
          ENDCASE.
          cl_abap_unit_assert=>fail( |{ lv_case }| ).
        CATCH zabapdoc_cx_adoc_pdf_error INTO lx_error.
          temp4 = boolc( lx_error->get_text( ) CS `are 600 together` ).
          cl_abap_unit_assert=>assert_true( temp4 ).
      ENDTRY.
    ENDDO.
    " what needs no width is written all the same: a table whose columns
    " have one, an empty line
    fresh( ).
    mo_layout->set_margins( left   = 300
                            top    = 50
                            right  = 300
                            bottom = 50 ).
    mo_layout->text( `` ).
    CLEAR temp23.
    temp24-name = `A`.
    temp24-width = 60.
    INSERT temp24 INTO TABLE temp23.
    CLEAR temp3.
    CLEAR temp5.
    INSERT `one` INTO TABLE temp5.
    INSERT temp5 INTO TABLE temp3.
    mo_layout->table_text( columns = temp23
                           rows    = temp3 ).
    temp6 = boolc( mo_pdf->page( 1 )->content( ) CS |{ mo_font->encode( `one` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp6 ).
    " an indent alone does not end the document
    fresh( ).
    mo_layout->indent( 600 ).
    mo_layout->text( `ab` ).
    temp7 = boolc( mo_pdf->page( 1 )->content( ) CS |{ mo_font->encode( `a` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp7 ).
  ENDMETHOD.

  METHOD default_margins.
    " 20 mm on every side, in the unit of the document
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_layout TYPE REF TO zabapdoc_cl_adoc_pdf_layout.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( unit = `mm` ).
    CREATE OBJECT lo_layout TYPE zabapdoc_cl_adoc_pdf_layout EXPORTING PDF = lo_pdf.
    lo_layout->page( ).
    cl_abap_unit_assert=>assert_equals( exp = `20` act = num( lo_layout->y( ) ) ).

    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    CREATE OBJECT lo_layout TYPE zabapdoc_cl_adoc_pdf_layout EXPORTING PDF = lo_pdf.
    lo_layout->page( ).
    cl_abap_unit_assert=>assert_equals( exp = `56.693` act = num( lo_layout->y( ) ) ).
  ENDMETHOD.

  METHOD text_first_line.
    " nothing is there until content arrives
    cl_abap_unit_assert=>assert_equals( exp = 0 act = mo_pdf->page_count( ) ).
    mo_layout->text( `Hi` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = mo_pdf->page_count( ) ).
    " the line is 12.5 high, the letters (6.29 above and 1.57 below the
    " baseline) are centred in it: the baseline is 8.61 below the top
    cl_abap_unit_assert=>assert_equals( exp = `BT /F1 10 Tf 50 783.28 Td <4869> Tj ET`
                                        act = mo_pdf->page( 1 )->content( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `62.5` act = num( mo_layout->y( ) ) ).
  ENDMETHOD.

  METHOD text_aligned.
    " twelve points wide: it ends at 545.28, or is centred around 297.64
    mo_layout->text( val   = `Hi`
                     align = `R` ).
    mo_layout->text( val   = `Hi`
                     align = `c` ).
    cl_abap_unit_assert=>assert_equals(
        exp = |BT /F1 10 Tf 533.28 783.28 Td <4869> Tj ET\nBT /F1 10 Tf 291.64 770.78 Td <4869> Tj ET|
        act = mo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD text_wraps.
    " 82 characters fit into 495.28 points, the 83rd starts a new line
    DATA lv_text TYPE string.
    DO 20 TIMES.
      lv_text = lv_text && `abcd `.
    ENDDO.
    mo_layout->text( lv_text ).
    cl_abap_unit_assert=>assert_equals( exp = `75` act = num( mo_layout->y( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `abcd abcd abcd abcd` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = 1
        act = shown( page = 1
                     text = `abcd abcd abcd abcd abcd abcd abcd abcd abcd abcd abcd abcd abcd abcd abcd abcd` ) ).
  ENDMETHOD.

  METHOD text_line_feeds.
    " four lines, the third one empty; a Windows line end is one line end
    mo_layout->text( |a\nb\n\nc| ).
    cl_abap_unit_assert=>assert_equals( exp = `100` act = num( mo_layout->y( ) ) ).
    mo_layout->text( |d\r\ne| ).
    cl_abap_unit_assert=>assert_equals( exp = `125` act = num( mo_layout->y( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `e` ) ).
  ENDMETHOD.

  METHOD text_page_break.
    DO 59 TIMES.
      mo_layout->text( `x` ).
    ENDDO.
    cl_abap_unit_assert=>assert_equals( exp = 1 act = mo_pdf->page_count( ) ).
    mo_layout->text( `y` ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = mo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `62.5` act = num( mo_layout->y( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 59
                                        act = shown( page = 1
                                                     text = `x` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `BT /F1 10 Tf 50 783.28 Td <79> Tj ET`
                                        act = mo_pdf->page( 2 )->content( ) ).
  ENDMETHOD.

  METHOD text_without_font.
    DATA lo_layout TYPE REF TO zabapdoc_cl_adoc_pdf_layout.
    CREATE OBJECT lo_layout TYPE zabapdoc_cl_adoc_pdf_layout EXPORTING PDF = mo_pdf.
    TRY.
        lo_layout->text( `Hi` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        lo_layout->wrap( val   = `Hi`
                         width = 10 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
    cl_abap_unit_assert=>assert_equals( exp = 0 act = mo_pdf->page_count( ) ).
  ENDMETHOD.

  METHOD text_color.
    mo_layout->set_color( `0000FF` ).
    mo_layout->text( `Hi` ).
    cl_abap_unit_assert=>assert_equals( exp = `q 0 0 1 rg BT /F1 10 Tf 50 783.28 Td <4869> Tj ET Q`
                                        act = mo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD line_height_factor.
    mo_layout->set_line_height( 2 ).
    mo_layout->text( |a\nb| ).
    cl_abap_unit_assert=>assert_equals( exp = `90` act = num( mo_layout->y( ) ) ).

    " and the font size counts
    mo_layout->set_font( font = mo_font
                         size = 20 ).
    mo_layout->text( `c` ).
    cl_abap_unit_assert=>assert_equals( exp = `130` act = num( mo_layout->y( ) ) ).
  ENDMETHOD.

  METHOD space_and_cursor.
    mo_layout->add_space( 20 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = mo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `70` act = num( mo_layout->y( ) ) ).
    " without a height it is one line
    mo_layout->add_space( ).
    cl_abap_unit_assert=>assert_equals( exp = `82.5` act = num( mo_layout->y( ) ) ).
    mo_layout->set_y( 300 ).
    cl_abap_unit_assert=>assert_equals( exp = `300` act = num( mo_layout->y( ) ) ).
    mo_layout->text( `Hi` ).
    cl_abap_unit_assert=>assert_equals( exp = `BT /F1 10 Tf 50 533.28 Td <4869> Tj ET`
                                        act = mo_layout->page( )->content( ) ).
  ENDMETHOD.

  METHOD page_break_explicit.
    DATA temp8 TYPE xsdboolean.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_layout TYPE REF TO zabapdoc_cl_adoc_pdf_layout.
    mo_layout->text( `a` ).
    mo_layout->page_break( ).
    mo_layout->text( `b` ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = mo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 2
                                                     text = `b` ) ).
    temp8 = boolc( mo_layout->page( ) = mo_pdf->page( 2 ) ).
    cl_abap_unit_assert=>assert_true( temp8 ).

    " as the first thing it leaves an empty first page
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    CREATE OBJECT lo_layout TYPE zabapdoc_cl_adoc_pdf_layout EXPORTING PDF = lo_pdf.
    lo_layout->page_break( ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_pdf->page_count( ) ).
  ENDMETHOD.

  METHOD rule_line.
    " half a line of space, the line from margin to margin, half a line
    mo_layout->rule( ).
    cl_abap_unit_assert=>assert_equals( exp = `62.5` act = num( mo_layout->y( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = |0.6 0.6 0.6 RG\n0.5 w\n50 785.64 m 545.28 785.64 l S|
                                        act = mo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD table_cells.
    DATA temp25 TYPE ty_t_row.
    DATA temp26 LIKE LINE OF temp25.
    DATA lt_row LIKE temp25.
    DATA temp27 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp28 LIKE LINE OF temp27.
    DATA lv_content TYPE string.
    DATA temp9 TYPE xsdboolean.
    DATA temp10 TYPE xsdboolean.
    DATA temp11 TYPE xsdboolean.
    DATA temp12 TYPE xsdboolean.
    DATA temp13 TYPE xsdboolean.
    DATA temp14 TYPE xsdboolean.
    DATA temp15 TYPE xsdboolean.
    DATA temp16 TYPE xsdboolean.
    CLEAR temp25.
    temp26-name = `Nut`.
    temp26-qty = 7.
    INSERT temp26 INTO TABLE temp25.
    temp26-name = `Bolt`.
    temp26-qty = 12.
    INSERT temp26 INTO TABLE temp25.
    lt_row = temp25.
    CLEAR temp27.
    temp28-name = `NAME`.
    temp28-title = `Name`.
    temp28-width = 100.
    temp28-align = `L`.
    INSERT temp28 INTO TABLE temp27.
    temp28-name = `QTY`.
    temp28-title = `Qty`.
    temp28-width = 0.
    temp28-align = `R`.
    INSERT temp28 INTO TABLE temp27.
    mo_layout->table( columns = temp27
                      rows    = lt_row ).

    " a row is one line and three points above and below it: 18.5. The
    " second column takes the rest of the 495.28 points
    cl_abap_unit_assert=>assert_equals( exp = `105.5` act = num( mo_layout->y( ) ) ).
    lv_content = mo_pdf->page( 1 )->content( ).

    " the header row is filled, the rows below are outlined
    temp9 = boolc( lv_content CS |0.91 0.91 0.91 rg\n50 773.39 100 18.5 re B| ).
    cl_abap_unit_assert=>assert_true( temp9 ).
    temp10 = boolc( lv_content CS `150 773.39 395.28 18.5 re B` ).
    cl_abap_unit_assert=>assert_true( temp10 ).
    temp11 = boolc( lv_content CS `50 754.89 100 18.5 re S` ).
    cl_abap_unit_assert=>assert_true( temp11 ).
    temp12 = boolc( lv_content CS `150 736.39 395.28 18.5 re S` ).
    cl_abap_unit_assert=>assert_true( temp12 ).

    " left: three points from the line. Right: it ends three points before
    " the line at 545.28 - `7` is 6 wide, `12` is 12 wide
    temp13 = boolc( lv_content CS `q 0 0 0 rg BT /F1 10 Tf 53 780.28 Td <4E616D65> Tj ET Q` ).
    cl_abap_unit_assert=>assert_true(
        temp13 ).
    temp14 = boolc( lv_content CS `q 0 0 0 rg BT /F1 10 Tf 53 761.78 Td <4E7574> Tj ET Q` ).
    cl_abap_unit_assert=>assert_true(
        temp14 ).
    temp15 = boolc( lv_content CS `q 0 0 0 rg BT /F1 10 Tf 536.28 761.78 Td <37> Tj ET Q` ).
    cl_abap_unit_assert=>assert_true(
        temp15 ).
    temp16 = boolc( lv_content CS `q 0 0 0 rg BT /F1 10 Tf 530.28 743.28 Td <3132> Tj ET Q` ).
    cl_abap_unit_assert=>assert_true(
        temp16 ).
  ENDMETHOD.

  METHOD table_barcode_column.
    " the name as text and as Code 128: the header row stays a text, a data
    " row is as many lines high as the bars need - 30 points are three
    " lines of 12.5 - and an empty cell is an empty cell of one line
    DATA temp29 TYPE ty_t_row.
    DATA temp30 LIKE LINE OF temp29.
    DATA lt_row LIKE temp29.
    DATA temp31 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp32 LIKE LINE OF temp31.
    DATA lv_content TYPE string.
    DATA temp17 TYPE xsdboolean.
    DATA lv_modules TYPE string.
    DATA temp18 TYPE xsdboolean.
    CLEAR temp29.
    temp30-name = `AB`.
    temp30-qty = 1.
    INSERT temp30 INTO TABLE temp29.
    temp30-name = ``.
    temp30-qty = 2.
    INSERT temp30 INTO TABLE temp29.
    lt_row = temp29.
    CLEAR temp31.
    CLEAR temp32.
    temp32-name = `NAME`.
    temp32-title = `Name`.
    temp32-width = 100.
    temp32-align = `L`.
    INSERT temp32 INTO TABLE temp31.
    CLEAR temp32.
    temp32-name = `NAME`.
    temp32-title = `Code`.
    temp32-width = 200.
    temp32-symbology = `CODE128`.
    temp32-height = 30.
    INSERT temp32 INTO TABLE temp31.
    mo_layout->table( columns = temp31
                      rows    = lt_row ).
    cl_abap_unit_assert=>assert_equals( exp = `130.5` act = num( mo_layout->y( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `AB` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `Code` ) ).
    lv_content = mo_pdf->page( 1 )->content( ).
    temp17 = boolc( lv_content CS `50 729.89 100 43.5 re S` ).
    cl_abap_unit_assert=>assert_true( temp17 ).

    " one filled rectangle per bar, 3 points below the top of the row and
    " 30 high; the first behind the padding and the quiet zone of ten
    " modules - 194 points are the 57 modules of the symbol and 20 more
    lv_modules = zabapdoc_cl_adoc_pdf_barcode=>code128( `AB` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 + count( val = lv_modules
                                                         sub = `01` )
                                        act = count( val = lv_content
                                                     sub = ` re f` ) ).
    temp18 = boolc( lv_content CS `178.195 740.39 5.039 30 re f` ).
    cl_abap_unit_assert=>assert_true( temp18 ).
  ENDMETHOD.

  METHOD table_matrix_column.
    " a QR code is square: the width of the column inside its padding, or
    " the height when that is smaller
    DATA temp33 TYPE ty_t_row.
    DATA temp34 LIKE LINE OF temp33.
    DATA lt_row LIKE temp33.
    DATA temp35 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp36 LIKE LINE OF temp35.
    DATA temp37 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp38 LIKE LINE OF temp37.
    CLEAR temp33.
    temp34-name = `AB`.
    temp34-qty = 1.
    INSERT temp34 INTO TABLE temp33.
    lt_row = temp33.
    CLEAR temp35.
    temp36-name = `NAME`.
    temp36-width = 56.
    temp36-symbology = `QR`.
    INSERT temp36 INTO TABLE temp35.
    mo_layout->table( columns = temp35
                      rows    = lt_row ).
    " 50 points of the symbol are four lines: 50 + 6
    cl_abap_unit_assert=>assert_equals( exp = `106` act = num( mo_layout->y( ) ) ).
    fresh( ).
    CLEAR temp37.
    temp38-name = `NAME`.
    temp38-width = 56.
    temp38-symbology = `qr`.
    temp38-height = 21.
    INSERT temp38 INTO TABLE temp37.
    mo_layout->table( columns = temp37
                      rows    = lt_row ).
    " 21 points are two lines
    cl_abap_unit_assert=>assert_equals( exp = `81` act = num( mo_layout->y( ) ) ).
  ENDMETHOD.

  METHOD table_barcode_invalid.
    " what the symbology cannot encode is an error, as of a barcode element
    DATA temp39 TYPE ty_t_row.
    DATA temp40 LIKE LINE OF temp39.
    DATA lt_row LIKE temp39.
        DATA temp41 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
        DATA temp42 LIKE LINE OF temp41.
    CLEAR temp39.
    temp40-name = `AB`.
    temp40-qty = 1.
    INSERT temp40 INTO TABLE temp39.
    lt_row = temp39.
    TRY.
        CLEAR temp41.
        temp42-name = `NAME`.
        temp42-width = 100.
        temp42-symbology = `EAN13`.
        INSERT temp42 INTO TABLE temp41.
        mo_layout->table( columns = temp41
                          rows    = lt_row ).
        cl_abap_unit_assert=>fail( `AB is no EAN-13` ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD table_cell_wraps.
    " the cell is 94 points wide inside: 15 characters, one word per line
    DATA temp43 TYPE ty_t_row.
    DATA temp44 LIKE LINE OF temp43.
    DATA lt_row LIKE temp43.
    DATA temp45 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp46 LIKE LINE OF temp45.
    DATA lv_content TYPE string.
    DATA temp19 TYPE xsdboolean.
    DATA temp20 TYPE xsdboolean.
    DATA temp21 TYPE xsdboolean.
    CLEAR temp43.
    temp44-name = `aaaaaaaaaa bbbbbbbbbb cccccccccc`.
    temp44-qty = 1.
    INSERT temp44 INTO TABLE temp43.
    lt_row = temp43.
    CLEAR temp45.
    temp46-name = `NAME`.
    temp46-title = ``.
    temp46-width = 100.
    temp46-align = `L`.
    INSERT temp46 INTO TABLE temp45.
    temp46-name = `QTY`.
    temp46-title = ``.
    temp46-width = 50.
    temp46-align = `C`.
    INSERT temp46 INTO TABLE temp45.
    mo_layout->table( columns = temp45
                      rows    = lt_row ).
    " no titles, no header row: one row of three lines
    cl_abap_unit_assert=>assert_equals( exp = `93.5` act = num( mo_layout->y( ) ) ).
    lv_content = mo_pdf->page( 1 )->content( ).
    temp19 = boolc( lv_content CS `50 748.39 100 43.5 re S` ).
    cl_abap_unit_assert=>assert_true( temp19 ).
    temp20 = boolc( lv_content CS `150 748.39 50 43.5 re S` ).
    cl_abap_unit_assert=>assert_true( temp20 ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `bbbbbbbbbb` ) ).
    " centred in its column, in the first line of the row
    temp21 = boolc( lv_content CS `BT /F1 10 Tf 172 780.28 Td <31> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp21 ).
  ENDMETHOD.

  METHOD table_page_break.
    " 40 rows of 18.5 fit on a page: the header and 39 rows, then the
    " header again and the other 11
    DATA lt_row TYPE ty_t_row.
      DATA temp47 TYPE ltcl_layout=>ty_s_row.
    DATA temp48 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp49 LIKE LINE OF temp48.
    DO 50 TIMES.
      CLEAR temp47.
      temp47-name = |Row { sy-index }|.
      temp47-qty = sy-index.
      INSERT temp47 INTO TABLE lt_row.
    ENDDO.
    CLEAR temp48.
    temp49-name = `NAME`.
    temp49-title = `Name`.
    temp49-width = 100.
    temp49-align = `L`.
    INSERT temp49 INTO TABLE temp48.
    temp49-name = `QTY`.
    temp49-title = `Qty`.
    temp49-width = 100.
    temp49-align = `R`.
    INSERT temp49 INTO TABLE temp48.
    mo_layout->table( columns = temp48
                      rows    = lt_row ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = mo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `Name` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 2
                                                     text = `Name` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `Row 39` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = shown( page = 1
                                                     text = `Row 40` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 2
                                                     text = `Row 40` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `272` act = num( mo_layout->y( ) ) ).

    " what follows the table is not a row of it
    mo_layout->page_break( ).
    mo_layout->text( `after` ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = shown( page = 3
                                                     text = `Name` ) ).
  ENDMETHOD.

  METHOD table_by_position.
    " without a name the column takes the component at its position; a
    " name the row does not have is an empty cell
    DATA temp50 TYPE ty_t_row.
    DATA temp51 LIKE LINE OF temp50.
    DATA lt_row LIKE temp50.
    DATA temp52 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp53 LIKE LINE OF temp52.
    CLEAR temp50.
    temp51-name = `Nut`.
    temp51-qty = 7.
    INSERT temp51 INTO TABLE temp50.
    lt_row = temp50.
    CLEAR temp52.
    temp53-name = ``.
    temp53-title = ``.
    temp53-width = 100.
    temp53-align = ``.
    INSERT temp53 INTO TABLE temp52.
    temp53-name = ``.
    temp53-title = ``.
    temp53-width = 100.
    temp53-align = ``.
    INSERT temp53 INTO TABLE temp52.
    temp53-name = `NONE`.
    temp53-title = ``.
    temp53-width = 100.
    temp53-align = ``.
    INSERT temp53 INTO TABLE temp52.
    mo_layout->table( columns = temp52
                      rows    = lt_row ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `Nut` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `7` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = count( val = mo_pdf->page( 1 )->content( )
                                                     sub = ` Tj` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = count( val = mo_pdf->page( 1 )->content( )
                                                     sub = ` re S` ) ).
  ENDMETHOD.

  METHOD table_header_font.
    DATA lo_bold TYPE REF TO zabapdoc_if_adoc_pdf_font.
    DATA temp54 TYPE ty_t_row.
    DATA temp55 LIKE LINE OF temp54.
    DATA lt_row LIKE temp54.
    DATA temp56 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp57 LIKE LINE OF temp56.
    DATA lv_content TYPE string.
    DATA temp22 TYPE xsdboolean.
    DATA temp23 TYPE xsdboolean.
    lo_bold = mo_pdf->font( `Courier-Bold` ).
    CLEAR temp54.
    temp55-name = `Nut`.
    temp55-qty = 7.
    INSERT temp55 INTO TABLE temp54.
    lt_row = temp54.
    CLEAR temp56.
    temp57-name = `NAME`.
    temp57-title = `Name`.
    temp57-width = 100.
    temp57-align = `L`.
    INSERT temp57 INTO TABLE temp56.
    mo_layout->table( columns     = temp56
                      rows        = lt_row
                      header_font = lo_bold ).
    lv_content = mo_pdf->page( 1 )->content( ).
    " the bold cut reaches 6.26 above and 1.42 below the baseline
    temp22 = boolc( lv_content CS `BT /F2 10 Tf 53 780.22 Td <4E616D65> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp22 ).
    temp23 = boolc( lv_content CS `BT /F1 10 Tf 53 761.78 Td <4E7574> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp23 ).
  ENDMETHOD.

  METHOD table_without_columns.
    DATA lt_row TYPE ty_t_row.
    DATA lt_column TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp58 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp59 LIKE LINE OF temp58.
    mo_layout->table( columns = lt_column
                      rows    = lt_row ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = mo_pdf->page_count( ) ).

    " columns and no rows: the header row alone
    CLEAR temp58.
    temp59-name = `NAME`.
    temp59-title = `Name`.
    temp59-width = 100.
    temp59-align = `L`.
    INSERT temp59 INTO TABLE temp58.
    mo_layout->table( columns = temp58
                      rows    = lt_row ).
    cl_abap_unit_assert=>assert_equals( exp = `68.5` act = num( mo_layout->y( ) ) ).
  ENDMETHOD.

  METHOD table_nested_component.
    " a component that is a table is an empty cell, not a dump
    TYPES:
      BEGIN OF ty_s_deep,
        name  TYPE string,
        t_sub TYPE string_table,
      END OF ty_s_deep.
    TYPES temp1 TYPE STANDARD TABLE OF ty_s_deep WITH DEFAULT KEY.
DATA lt_deep TYPE temp1.
    DATA temp60 TYPE ty_s_deep.
    DATA temp5 TYPE string_table.
    DATA temp61 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp62 LIKE LINE OF temp61.
    CLEAR temp60.
    temp60-name = `Nut`.
    CLEAR temp5.
    INSERT `x` INTO TABLE temp5.
    temp60-t_sub = temp5.
    INSERT temp60 INTO TABLE lt_deep.
    CLEAR temp61.
    temp62-name = `NAME`.
    temp62-title = ``.
    temp62-width = 100.
    temp62-align = `L`.
    INSERT temp62 INTO TABLE temp61.
    temp62-name = `T_SUB`.
    temp62-title = ``.
    temp62-width = 100.
    temp62-align = `L`.
    INSERT temp62 INTO TABLE temp61.
    mo_layout->table( columns = temp61
                      rows    = lt_deep ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = mo_pdf->page( 1 )->content( )
                                                     sub = ` Tj` ) ).
  ENDMETHOD.

  METHOD table_from_texts.
    " cells that are texts already; a row with fewer cells than columns
    " has empty ones at its end
    DATA lt_row TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_text_row.
    DATA temp63 TYPE string_table.
    DATA temp65 TYPE string_table.
    DATA temp67 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp68 LIKE LINE OF temp67.
    DATA lv_content TYPE string.
    DATA temp24 TYPE xsdboolean.
    CLEAR temp63.
    INSERT `Nut` INTO TABLE temp63.
    INSERT `7` INTO TABLE temp63.
    INSERT temp63 INTO TABLE lt_row.
    CLEAR temp65.
    INSERT `Bolt` INTO TABLE temp65.
    INSERT temp65 INTO TABLE lt_row.
    CLEAR temp67.
    temp68-name = ``.
    temp68-title = `Name`.
    temp68-width = 100.
    temp68-align = `L`.
    INSERT temp68 INTO TABLE temp67.
    temp68-name = ``.
    temp68-title = `Qty`.
    temp68-width = 100.
    temp68-align = `R`.
    INSERT temp68 INTO TABLE temp67.
    mo_layout->table_text( columns = temp67
                           rows    = lt_row ).
    cl_abap_unit_assert=>assert_equals( exp = `105.5` act = num( mo_layout->y( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `Bolt` ) ).
    lv_content = mo_pdf->page( 1 )->content( ).
    temp24 = boolc( lv_content CS `q 0 0 0 rg BT /F1 10 Tf 241 761.78 Td <37> Tj ET Q` ).
    cl_abap_unit_assert=>assert_true(
        temp24 ).
    " header 2, first row 2, second row 1
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = count( val = lv_content
                                                     sub = ` Tj` ) ).
  ENDMETHOD.

  METHOD finish_page_numbers.
    DATA lv_content TYPE string.
    DATA temp25 TYPE xsdboolean.
    DATA temp26 TYPE xsdboolean.
    mo_layout->set_footer( `{page}/{pages}` ).
    mo_layout->text( `a` ).
    mo_layout->page_break( ).
    mo_layout->text( `b` ).
    mo_layout->finish( ).

    " in the middle of the bottom margin, 8 points, centred: three
    " characters are 14.4 wide
    lv_content = mo_pdf->page( 1 )->content( ).
    temp25 = boolc( lv_content CS `BT /F1 8 Tf 290.44 25 Td <312F32> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp25 ).
    lv_content = mo_pdf->page( 2 )->content( ).
    temp26 = boolc( lv_content CS `BT /F1 8 Tf 290.44 25 Td <322F32> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp26 ).
  ENDMETHOD.

  METHOD finish_header.
    DATA lv_content TYPE string.
    DATA temp27 TYPE xsdboolean.
    mo_layout->set_header( val   = `Page {page}`
                           align = `r`
                           size  = 10 ).
    mo_layout->text( `a` ).
    mo_layout->finish( ).
    " in the middle of the top margin, ending at the right margin: six
    " characters are 36 wide
    lv_content = mo_pdf->page( 1 )->content( ).
    temp27 = boolc( lv_content CS `BT /F1 10 Tf 509.28 816.89 Td <506167652031> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp27 ).
  ENDMETHOD.

  METHOD finish_once.
    mo_layout->set_footer( `x` ).
    mo_layout->text( `a` ).
    mo_layout->finish( ).
    mo_layout->finish( ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `x` ) ).
  ENDMETHOD.

  METHOD finish_nothing_to_do.
    " no header, no footer, not even a font: nothing happens
    DATA lo_layout TYPE REF TO zabapdoc_cl_adoc_pdf_layout.
    CREATE OBJECT lo_layout TYPE zabapdoc_cl_adoc_pdf_layout EXPORTING PDF = mo_pdf.
    lo_layout->finish( ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = mo_pdf->page_count( ) ).

    " a footer needs a font
    CREATE OBJECT lo_layout TYPE zabapdoc_cl_adoc_pdf_layout EXPORTING PDF = mo_pdf.
    lo_layout->set_footer( `x` ).
    lo_layout->page( ).
    TRY.
        lo_layout->finish( ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD table_total.
    DATA temp69 TYPE ty_t_row.
    DATA temp70 LIKE LINE OF temp69.
    DATA lt_row LIKE temp69.
    DATA temp71 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp72 LIKE LINE OF temp71.
    DATA temp7 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_table_options.
    DATA temp10 TYPE string_table.
    DATA temp73 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp74 LIKE LINE OF temp73.
    DATA temp8 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_table_options.
    DATA temp12 TYPE string_table.
    DATA temp75 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp76 LIKE LINE OF temp75.
    DATA temp9 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_table_options.
    DATA temp14 TYPE string_table.
    CLEAR temp69.
    temp70-name = `Nut`.
    temp70-qty = 7.
    INSERT temp70 INTO TABLE temp69.
    temp70-name = `Bolt`.
    temp70-qty = 12.
    INSERT temp70 INTO TABLE temp69.
    lt_row = temp69.
    CLEAR temp71.
    temp72-name = `NAME`.
    temp72-title = `Name`.
    temp72-width = 100.
    temp72-align = `L`.
    INSERT temp72 INTO TABLE temp71.
    temp72-name = `QTY`.
    temp72-title = `Qty`.
    temp72-width = 100.
    temp72-align = `R`.
    INSERT temp72 INTO TABLE temp71.
    CLEAR temp7.
    CLEAR temp10.
    INSERT `qty` INTO TABLE temp10.
    temp7-t_sum = temp10.
    mo_layout->table( columns = temp71
                      rows    = lt_row
                      options = temp7 ).
    " the header, two rows and the total: four rows of 18.5
    cl_abap_unit_assert=>assert_equals( exp = `124` act = num( mo_layout->y( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `Total` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `19` ) ).

    " a text of its own
    fresh( ).
    CLEAR temp73.
    temp74-name = `NAME`.
    temp74-title = `Name`.
    temp74-width = 100.
    temp74-align = `L`.
    INSERT temp74 INTO TABLE temp73.
    temp74-name = `QTY`.
    temp74-title = `Qty`.
    temp74-width = 100.
    temp74-align = `R`.
    INSERT temp74 INTO TABLE temp73.
    CLEAR temp8.
    CLEAR temp12.
    INSERT `QTY` INTO TABLE temp12.
    temp8-t_sum = temp12.
    temp8-total_text = `Sum`.
    mo_layout->table( columns = temp73
                      rows    = lt_row
                      options = temp8 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `Sum` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( page = 1 text = `Total` ) ).

    " nothing to add up, no total
    fresh( ).
    CLEAR temp75.
    temp76-name = `NAME`.
    temp76-title = `Name`.
    temp76-width = 100.
    temp76-align = `L`.
    INSERT temp76 INTO TABLE temp75.
    CLEAR temp9.
    CLEAR temp14.
    INSERT `QTY` INTO TABLE temp14.
    temp9-t_sum = temp14.
    mo_layout->table( columns = temp75
                      rows    = lt_row
                      options = temp9 ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( page = 1 text = `Total` ) ).
  ENDMETHOD.

  METHOD table_subtotal.
    DATA temp77 TYPE ty_t_row.
    DATA temp78 LIKE LINE OF temp77.
    DATA lt_row LIKE temp77.
    DATA temp79 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp80 LIKE LINE OF temp79.
    DATA temp10 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_table_options.
    DATA temp16 TYPE string_table.
    CLEAR temp77.
    temp78-name = `Nut`.
    temp78-qty = 1.
    INSERT temp78 INTO TABLE temp77.
    temp78-name = `Nut`.
    temp78-qty = 2.
    INSERT temp78 INTO TABLE temp77.
    temp78-name = `Bolt`.
    temp78-qty = 5.
    INSERT temp78 INTO TABLE temp77.
    lt_row = temp77.
    CLEAR temp79.
    temp80-name = `NAME`.
    temp80-title = `Name`.
    temp80-width = 100.
    temp80-align = `L`.
    INSERT temp80 INTO TABLE temp79.
    temp80-name = `QTY`.
    temp80-title = `Qty`.
    temp80-width = 100.
    temp80-align = `R`.
    INSERT temp80 INTO TABLE temp79.
    CLEAR temp10.
    CLEAR temp16.
    INSERT `QTY` INTO TABLE temp16.
    temp10-t_sum = temp16.
    temp10-group = `name`.
    mo_layout->table( columns = temp79
                      rows    = lt_row
                      options = temp10 ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = shown( page = 1 text = `Subtotal` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `3` ) ).
    " the subtotal of Bolt and its row
    cl_abap_unit_assert=>assert_equals( exp = 2 act = shown( page = 1 text = `5` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `8` ) ).
    " the header, three rows, two subtotals and the total
    cl_abap_unit_assert=>assert_equals( exp = `179.5` act = num( mo_layout->y( ) ) ).
  ENDMETHOD.

  METHOD table_carry_over.
    " the rows of a page leave room for the carry-over: 38 rows below the
    " header, then the sum of 1 to 38 carried to the next page
    DATA lt_row TYPE ty_t_row.
      DATA temp81 TYPE ltcl_layout=>ty_s_row.
    DATA temp82 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp83 LIKE LINE OF temp82.
    DATA temp11 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_table_options.
    DATA temp18 TYPE string_table.
    DATA temp28 TYPE xsdboolean.
    DO 50 TIMES.
      CLEAR temp81.
      temp81-name = |Row { sy-index }|.
      temp81-qty = sy-index.
      INSERT temp81 INTO TABLE lt_row.
    ENDDO.
    CLEAR temp82.
    temp83-name = `NAME`.
    temp83-title = `Name`.
    temp83-width = 100.
    temp83-align = `L`.
    INSERT temp83 INTO TABLE temp82.
    temp83-name = `QTY`.
    temp83-title = `Qty`.
    temp83-width = 100.
    temp83-align = `R`.
    INSERT temp83 INTO TABLE temp82.
    CLEAR temp11.
    CLEAR temp18.
    INSERT `QTY` INTO TABLE temp18.
    temp11-t_sum = temp18.
    temp11-carry = abap_true.
    mo_layout->table( columns = temp82
                      rows    = lt_row
                      options = temp11 ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = mo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `Row 38` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `Carried forward` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `741` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = `Name` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = `Brought forward` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = `741` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = `Row 39` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = `1275` ) ).
    " the carry-over is below the last row, above the bottom margin
    temp28 = boolc( mo_pdf->page( 1 )->content( ) CS `50 51.89 100 18.5 re S` ).
    cl_abap_unit_assert=>assert_true(
        temp28 ).
  ENDMETHOD.

  METHOD table_carry_wrapped.
    " in a narrow first column the text of the carry-over takes two lines:
    " the rows leave room for a row of that height, not for one line - it
    " was written across the bottom margin
    DATA lt_row TYPE ty_t_row.
      DATA temp84 TYPE ltcl_layout=>ty_s_row.
    DATA temp85 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp86 LIKE LINE OF temp85.
    DATA temp12 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_table_options.
    DATA temp20 TYPE string_table.
    DATA temp29 TYPE xsdboolean.
    DO 50 TIMES.
      CLEAR temp84.
      temp84-name = |R{ sy-index }|.
      temp84-qty = sy-index.
      INSERT temp84 INTO TABLE lt_row.
    ENDDO.
    CLEAR temp85.
    temp86-name = `NAME`.
    temp86-title = `Name`.
    temp86-width = 50.
    temp86-align = `L`.
    INSERT temp86 INTO TABLE temp85.
    temp86-name = `QTY`.
    temp86-title = `Qty`.
    temp86-width = 100.
    temp86-align = `R`.
    INSERT temp86 INTO TABLE temp85.
    CLEAR temp12.
    CLEAR temp20.
    INSERT `QTY` INTO TABLE temp20.
    temp12-t_sum = temp20.
    temp12-carry = abap_true.
    mo_layout->table( columns = temp85
                      rows    = lt_row
                      options = temp12 ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = mo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `Carried` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `forward` ) ).
    " 37 rows, one less than with a carry-over of one line; the two lines
    " end 7.89 points above the bottom margin of 50
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `R37` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( page = 1 text = `R38` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = `R38` ) ).
    temp29 = boolc( mo_pdf->page( 1 )->content( ) CS `50 57.89 50 31 re S` ).
    cl_abap_unit_assert=>assert_true( temp29 ).
  ENDMETHOD.

  METHOD table_row_higher_page.
    " 80 words of ten characters, one per line: 1000 points, more than a
    " page. 58 lines fit on the first page, 22 go on on the second
    DATA lv_name TYPE string.
    DATA temp87 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp88 LIKE LINE OF temp87.
    DATA temp13 TYPE ty_t_row.
    DATA temp14 LIKE LINE OF temp13.
    DO 80 TIMES.
      lv_name = |{ lv_name } aaaaaaaaaa|.
    ENDDO.
    CLEAR temp87.
    temp88-name = `NAME`.
    temp88-title = ``.
    temp88-width = 100.
    temp88-align = `L`.
    INSERT temp88 INTO TABLE temp87.
    CLEAR temp13.
    temp14-name = lv_name.
    INSERT temp14 INTO TABLE temp13.
    mo_layout->table( columns = temp87
                      rows    = temp13 ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = mo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 58 act = shown( page = 1 text = `aaaaaaaaaa` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 22 act = shown( page = 2 text = `aaaaaaaaaa` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `331` act = num( mo_layout->y( ) ) ).
  ENDMETHOD.

  METHOD table_zebra.
    DATA temp89 TYPE ty_t_row.
    DATA temp90 LIKE LINE OF temp89.
    DATA lt_row LIKE temp89.
    DATA temp91 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp92 LIKE LINE OF temp91.
    DATA temp15 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_table_options.
    DATA lv_content TYPE string.
    DATA temp30 TYPE xsdboolean.
    CLEAR temp89.
    temp90-name = `A`.
    INSERT temp90 INTO TABLE temp89.
    temp90-name = `B`.
    INSERT temp90 INTO TABLE temp89.
    temp90-name = `C`.
    INSERT temp90 INTO TABLE temp89.
    lt_row = temp89.
    CLEAR temp91.
    temp92-name = `NAME`.
    temp92-title = `Name`.
    temp92-width = 100.
    temp92-align = `L`.
    INSERT temp92 INTO TABLE temp91.
    CLEAR temp15.
    temp15-zebra = `CCCCCC`.
    mo_layout->table( columns = temp91
                      rows    = lt_row
                      options = temp15 ).
    lv_content = mo_pdf->page( 1 )->content( ).
    " the second row is filled, the first and the third are not
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = lv_content sub = `0.8 0.8 0.8 rg` ) ).
    temp30 = boolc( lv_content CS |0.8 0.8 0.8 rg\n50 736.39 100 18.5 re B| ).
    cl_abap_unit_assert=>assert_true( temp30 ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = count( val = lv_content sub = `re S` ) ).
  ENDMETHOD.

  METHOD table_border_none.
    DATA temp93 TYPE ty_t_row.
    DATA temp94 LIKE LINE OF temp93.
    DATA lt_row LIKE temp93.
    DATA temp95 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp96 LIKE LINE OF temp95.
    DATA temp16 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_table_options.
    DATA lv_content TYPE string.
    DATA temp31 TYPE xsdboolean.
    CLEAR temp93.
    temp94-name = `A`.
    INSERT temp94 INTO TABLE temp93.
    temp94-name = `B`.
    INSERT temp94 INTO TABLE temp93.
    lt_row = temp93.
    CLEAR temp95.
    temp96-name = `NAME`.
    temp96-title = `Name`.
    temp96-width = 100.
    temp96-align = `L`.
    INSERT temp96 INTO TABLE temp95.
    CLEAR temp16.
    temp16-border = `none`.
    temp16-zebra = `CCCCCC`.
    temp16-header_fill = `FFFFFF`.
    mo_layout->table( columns = temp95
                      rows    = lt_row
                      options = temp16 ).
    lv_content = mo_pdf->page( 1 )->content( ).
    " filled without an outline, no lines at all
    cl_abap_unit_assert=>assert_equals( exp = 0 act = count( val = lv_content sub = `re S` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = count( val = lv_content sub = `re B` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = count( val = lv_content sub = `re f` ) ).
    temp31 = boolc( lv_content CS |1 1 1 rg\n50 773.39 100 18.5 re f| ).
    cl_abap_unit_assert=>assert_true( temp31 ).
  ENDMETHOD.

  METHOD table_border_rows.
    DATA temp97 TYPE ty_t_row.
    DATA temp98 LIKE LINE OF temp97.
    DATA lt_row LIKE temp97.
    DATA temp99 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp100 LIKE LINE OF temp99.
    DATA temp17 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_table_options.
    DATA lv_content TYPE string.
    DATA temp32 TYPE xsdboolean.
    DATA temp33 TYPE xsdboolean.
    DATA temp34 TYPE xsdboolean.
    CLEAR temp97.
    temp98-name = `A`.
    INSERT temp98 INTO TABLE temp97.
    temp98-name = `B`.
    INSERT temp98 INTO TABLE temp97.
    lt_row = temp97.
    CLEAR temp99.
    temp100-name = `NAME`.
    temp100-title = ``.
    temp100-width = 100.
    temp100-align = `L`.
    INSERT temp100 INTO TABLE temp99.
    CLEAR temp17.
    temp17-border = zabapdoc_cl_adoc_pdf_layout=>cs_border-rows.
    temp17-border_color = `FF0000`.
    mo_layout->table( columns = temp99
                      rows    = lt_row
                      options = temp17 ).
    lv_content = mo_pdf->page( 1 )->content( ).
    " a red line below each row, no cells
    cl_abap_unit_assert=>assert_equals( exp = 0 act = count( val = lv_content sub = `re S` ) ).
    temp32 = boolc( lv_content CS `1 0 0 RG` ).
    cl_abap_unit_assert=>assert_true( temp32 ).
    temp33 = boolc( lv_content CS `50 773.39 m 150 773.39 l S` ).
    cl_abap_unit_assert=>assert_true( temp33 ).
    temp34 = boolc( lv_content CS `50 754.89 m 150 754.89 l S` ).
    cl_abap_unit_assert=>assert_true( temp34 ).
  ENDMETHOD.

  METHOD area_lines_and_parts.
    DATA temp101 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_area.
    DATA lv_content TYPE string.
    DATA temp35 TYPE xsdboolean.
    DATA temp36 TYPE xsdboolean.
    DATA temp37 TYPE xsdboolean.
    CLEAR temp101.
    temp101-left = |A\nB|.
    temp101-right = `C{page}`.
    mo_layout->set_header_area( temp101 ).
    mo_layout->text( `a` ).
    mo_layout->finish( ).
    " 8 points, a line every 10: two lines around the middle of the top
    " margin, at 20 and 30 from the top; one line in the middle at 25
    lv_content = mo_pdf->page( 1 )->content( ).
    temp35 = boolc( lv_content CS `BT /F1 8 Tf 50 821.89 Td <41> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp35 ).
    temp36 = boolc( lv_content CS `BT /F1 8 Tf 50 811.89 Td <42> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp36 ).
    temp37 = boolc( lv_content CS `BT /F1 8 Tf 535.68 816.89 Td <4331> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp37 ).
  ENDMETHOD.

  METHOD area_first_page.
    DATA temp102 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_area.
    DATA temp103 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_area.
    DATA temp104 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_area.
    CLEAR temp102.
    temp102-center = `other`.
    mo_layout->set_footer_area( temp102 ).
    CLEAR temp103.
    temp103-center = `first`.
    mo_layout->set_footer_area( val        = temp103
                                first_page = abap_true ).
    mo_layout->set_header( `header` ).
    " the first page without a header
    CLEAR temp104.
    mo_layout->set_header_area( val        = temp104
                                first_page = abap_true ).
    mo_layout->text( `a` ).
    mo_layout->page_break( ).
    mo_layout->text( `b` ).
    mo_layout->finish( ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `first` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( page = 1 text = `other` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( page = 1 text = `header` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( page = 2 text = `first` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = `other` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = `header` ) ).
  ENDMETHOD.

  METHOD area_image.
    " a PNG of 2 x 2 pixels, 20 high: 20 wide, at the right margin, centred
    " in the top margin - from 15 to 35 from the top
    DATA lv_hex TYPE string.
    DATA lv_png TYPE xstring.
    DATA temp105 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_area.
    DATA temp38 TYPE xsdboolean.
    lv_hex = `89504E470D0A1A0A0000000D4948445200000002000000020802000000FDD49A73000000054944415478DA63F8CF51E86AD7` &&
             `0000000D49444154C0C000C20CFF8100001FEE05FB61FE8DCC0000000049454E44AE426082`.
    lv_png = lv_hex.
    CLEAR temp105.
    temp105-image = mo_pdf->image( lv_png ).
    temp105-image_align = `R`.
    temp105-image_h = 20.
    mo_layout->set_header_area( temp105 ).
    mo_layout->text( `a` ).
    mo_layout->finish( ).
    temp38 = boolc( mo_pdf->page( 1 )->content( ) CS `q 20 0 0 20 525.28 806.89 cm /I1 Do Q` ).
    cl_abap_unit_assert=>assert_true(
        temp38 ).
  ENDMETHOD.

  METHOD markup_wraps.
    " the blanks between the words keep their style; a line is markup of
    " its own
    DATA temp106 TYPE string_table.
    DATA temp108 TYPE string_table.
    DATA temp110 TYPE string_table.
    CLEAR temp106.
    INSERT `a <b>bold</b> c` INTO TABLE temp106.
    cl_abap_unit_assert=>assert_equals(
        exp = temp106
        act = mo_layout->wrap_markup( val   = `a <b>bold</b> c`
                                      width = 500 ) ).
    " ten characters a line - Courier-Bold is as wide as Courier
    CLEAR temp108.
    INSERT `<b>aaaa</b> bbbb` INTO TABLE temp108.
    INSERT `<i>cc</i>cc` INTO TABLE temp108.
    cl_abap_unit_assert=>assert_equals(
        exp = temp108
        act = mo_layout->wrap_markup( val   = `<b>aaaa</b> bbbb <i>cc</i>cc`
                                      width = 60 ) ).
    " nested, and a colour inside of it
    CLEAR temp110.
    INSERT `<b>x</b><b><i>y</i></b><color=FF0000><b><u>z</u></b></color>` INTO TABLE temp110.
    cl_abap_unit_assert=>assert_equals(
        exp = temp110
        act = mo_layout->wrap_markup( val   = `<B>x<i>y</i><color=ff0000><u>z</u></color></b>`
                                      width = 500 ) ).
  ENDMETHOD.

  METHOD markup_plain_brackets.
    " a < that opens no markup is a <, a tag that is never closed lasts to
    " the end
    DATA temp112 TYPE string_table.
    DATA temp114 TYPE string_table.
    CLEAR temp112.
    INSERT `a < b <x> c<d` INTO TABLE temp112.
    cl_abap_unit_assert=>assert_equals(
        exp = temp112
        act = mo_layout->wrap_markup( val   = `a < b <x> c<d`
                                      width = 500 ) ).
    CLEAR temp114.
    INSERT `<u>open</u>` INTO TABLE temp114.
    cl_abap_unit_assert=>assert_equals(
        exp = temp114
        act = mo_layout->wrap_markup( val   = `<u>open`
                                      width = 500 ) ).
  ENDMETHOD.

  METHOD markup_fonts_and_lines.
    DATA lv_content TYPE string.
    DATA temp39 TYPE xsdboolean.
    DATA temp40 TYPE xsdboolean.
    DATA temp41 TYPE xsdboolean.
    DATA temp42 TYPE xsdboolean.
    mo_layout->rich_text( `x <b>y</b> <u>u</u> <color=FF0000>r</color>` ).
    lv_content = mo_pdf->page( 1 )->content( ).
    " the bold cut of Courier is the second font of the document
    temp39 = boolc( lv_content CS |BT /F1 10 Tf 50 783.28 Td { mo_font->encode( `x ` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp39 ).
    temp40 = boolc( lv_content CS |BT /F2 10 Tf 62 783.28 Td { mo_font->encode( `y` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp40 ).
    " underlined: a line a point below the baseline, from 74 to 80
    temp41 = boolc( lv_content CS `74 782.28 m 80 782.28 l S` ).
    cl_abap_unit_assert=>assert_true( temp41 ).
    temp42 = boolc( lv_content CS |q 1 0 0 rg BT /F1 10 Tf 86 783.28 Td { mo_font->encode( `r` ) } Tj ET Q| ).
    cl_abap_unit_assert=>assert_true( temp42 ).
    cl_abap_unit_assert=>assert_equals( exp = `62.5` act = num( mo_layout->y( ) ) ).
  ENDMETHOD.

  METHOD markup_font_styles.
    DATA temp43 TYPE xsdboolean.
    " a cut of its own: here Times-Roman for the bold text
    mo_layout->set_font_styles( bold = mo_pdf->font( `Times-Roman` ) ).
    mo_layout->rich_text( `<b>t</b>` ).
    temp43 = boolc( mo_pdf->page( 1 )->content( ) CS `/F2 10 Tf` ).
    cl_abap_unit_assert=>assert_true( temp43 ).
    cl_abap_unit_assert=>assert_equals( exp = `Times-Roman`
                                        act = zabapdoc_cl_adoc_pdf_font_std=>styled( name   = `Times-BoldItalic`
                                                                                     bold   = abap_false
                                                                                     italic = abap_false ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Helvetica-BoldOblique`
                                        act = zabapdoc_cl_adoc_pdf_font_std=>styled( name   = `Helvetica`
                                                                                     bold   = abap_true
                                                                                     italic = abap_true ) ).
  ENDMETHOD.

  METHOD words.
    DATA lv_number TYPE n LENGTH 2.
    DO val TIMES.
      lv_number = from + sy-index - 1.
      result = |{ result } aa{ lv_number }|.
    ENDDO.
    result = condense( result ).
  ENDMETHOD.

  METHOD justified.
    DATA lv_content TYPE string.
    DATA temp44 TYPE xsdboolean.
    DATA temp45 TYPE xsdboolean.
    DATA temp46 TYPE xsdboolean.
    " 16 words of 24 points on the first line leave 111.28 points for 15
    " gaps: the last word ends at the right margin. The last line of the
    " paragraph is not stretched
    mo_layout->text( val   = words( 20 )
                     align = `J` ).
    lv_content = mo_pdf->page( 1 )->content( ).
    temp44 = boolc( lv_content CS |50 783.28 Td { mo_font->encode( `aa01` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp44 ).
    temp45 = boolc( lv_content CS |521.28 783.28 Td { mo_font->encode( `aa16` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp45 ).
    temp46 = boolc( lv_content CS |50 770.78 Td { mo_font->encode( `aa17 aa18 aa19 aa20` ) } Tj| ).
    cl_abap_unit_assert=>assert_true(
        temp46 ).
  ENDMETHOD.

  METHOD justified_markup.
    DATA lv_content TYPE string.
    DATA temp47 TYPE xsdboolean.
    mo_layout->rich_text( val   = |<b>{ words( 20 ) }</b>|
                          align = `j` ).
    lv_content = mo_pdf->page( 1 )->content( ).
    temp47 = boolc( lv_content CS |/F2 10 Tf 521.28 783.28 Td { mo_font->encode( `aa16` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp47 ).
  ENDMETHOD.

  METHOD paragraph_spacing.
    " nothing before the first paragraph at the top of the page: 12.5 + 5,
    " then 10 + 12.5 + 5
    mo_layout->set_paragraph_spacing( before = 10
                                      after  = 5 ).
    mo_layout->text( |a\nb| ).
    cl_abap_unit_assert=>assert_equals( exp = `95` act = num( mo_layout->y( ) ) ).
  ENDMETHOD.

  METHOD keep_lines_orphan.
    " one line is left on the page; a paragraph of three lines does not
    " leave one of them there
    mo_layout->set_keep_lines( min = 2 ).
    mo_layout->set_y( `776.89` ).
    mo_layout->text( words( 48 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = mo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = count( val = mo_pdf->page( 1 )->content( ) sub = `Tj` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `87.5` act = num( mo_layout->y( ) ) ).
  ENDMETHOD.

  METHOD keep_lines_widow.
    " three lines are left; the fourth would be alone on the next page, so
    " the third goes along. Two lines left would leave the first one alone:
    " then the whole paragraph goes
    mo_layout->set_keep_lines( min = 2 ).
    mo_layout->set_y( `751.89` ).
    mo_layout->text( words( 64 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = words( 16 ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = words( val = 16 from = 17 ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = words( val = 16 from = 33 ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = words( val = 16 from = 49 ) ) ).

    " without the rule, three lines here and one there
    fresh( ).
    mo_layout->set_y( `751.89` ).
    mo_layout->text( words( 64 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = words( val = 16 from = 33 ) ) ).
  ENDMETHOD.

  METHOD keep_lines_together.
    mo_layout->set_keep_lines( min      = 1
                               together = abap_true ).
    mo_layout->set_y( `764.39` ).
    mo_layout->text( words( 48 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = count( val = mo_pdf->page( 1 )->content( ) sub = `Tj` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = words( 16 ) ) ).
  ENDMETHOD.

  METHOD tagged_paragraphs.
    DATA lo_struct TYPE REF TO zabapdoc_cl_adoc_pdf_struct.
    " every paragraph is an element: a heading when it is asked for, an
    " empty line is nothing
    mo_pdf->set_pdfua( ).
    mo_layout->text( val = `Title`
                     tag = `H1` ).
    mo_layout->text( |one\n\ntwo| ).
    lo_struct = mo_pdf->structure( ).
    cl_abap_unit_assert=>assert_equals( exp = `H1` act = lo_struct->tag( 2 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `P` act = lo_struct->tag( 3 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `P` act = lo_struct->tag( 4 ) ).
    cl_abap_unit_assert=>assert_initial( lo_struct->tag( 5 ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = |/H1 << /MCID 0 >> BDC\nBT /F1 10 Tf 50 783.28 Td { mo_font->encode( `Title` ) } Tj ET\nEMC\n| &&
              |/P << /MCID 1 >> BDC\nBT /F1 10 Tf 50 770.78 Td { mo_font->encode( `one` ) } Tj ET\nEMC\n| &&
              |/P << /MCID 2 >> BDC\nBT /F1 10 Tf 50 745.78 Td { mo_font->encode( `two` ) } Tj ET\nEMC|
        act = mo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD tagged_over_pages.
    " a paragraph of 60 lines: one element, marked once on each page
    DATA lv_text TYPE string.
    DATA lv_first TYPE string.
    DATA lv_second TYPE string.
    mo_pdf->set_pdfua( ).
    DO 60 TIMES.
      " 82 characters a line: every word is a line
      lv_text = |{ lv_text }{ repeat( val = `x`
                                      occ = 80 ) } |.
    ENDDO.
    mo_layout->text( lv_text ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = mo_pdf->page_count( ) ).
    lv_first = mo_pdf->page( 1 )->content( ).
    lv_second = mo_pdf->page( 2 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_first
                                                     sub = `/P << /MCID 0 >> BDC` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_first
                                                     sub = `EMC` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 59
                                        act = count( val = lv_first
                                                     sub = ` Tj ET` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_second
                                                     sub = `/P << /MCID 0 >> BDC` ) ).
    cl_abap_unit_assert=>assert_initial( mo_pdf->structure( )->tag( 3 ) ).
  ENDMETHOD.

  METHOD tagged_table.
    DATA temp116 TYPE ty_t_row.
    DATA temp117 LIKE LINE OF temp116.
    DATA lt_row LIKE temp116.
    DATA temp118 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp119 LIKE LINE OF temp118.
    DATA lo_struct TYPE REF TO zabapdoc_cl_adoc_pdf_struct.
    DATA temp120 TYPE string_table.
    DATA lt_tag LIKE temp120.
    DATA lv_tag LIKE LINE OF lt_tag.
    DATA lv_content TYPE string.
    DATA temp48 TYPE xsdboolean.
    " a table, its rows, the cells of the header row as headers of their
    " columns; the lines and the grey of the cells are artifacts
    mo_pdf->set_pdfua( ).
    CLEAR temp116.
    temp117-name = `Nut`.
    temp117-qty = 7.
    INSERT temp117 INTO TABLE temp116.
    lt_row = temp116.
    CLEAR temp118.
    temp119-name = `NAME`.
    temp119-title = `Name`.
    temp119-width = 100.
    temp119-align = `L`.
    INSERT temp119 INTO TABLE temp118.
    temp119-name = `QTY`.
    temp119-title = ``.
    temp119-width = 0.
    temp119-align = `R`.
    INSERT temp119 INTO TABLE temp118.
    mo_layout->table( columns = temp118
                      rows    = lt_row ).
    mo_layout->text( `after` ).
    lo_struct = mo_pdf->structure( ).
    CLEAR temp120.
    INSERT `Document` INTO TABLE temp120.
    INSERT `Table` INTO TABLE temp120.
    INSERT `TR` INTO TABLE temp120.
    INSERT `TH` INTO TABLE temp120.
    INSERT `TH` INTO TABLE temp120.
    INSERT `TR` INTO TABLE temp120.
    INSERT `TD` INTO TABLE temp120.
    INSERT `TD` INTO TABLE temp120.
    INSERT `P` INTO TABLE temp120.
    lt_tag = temp120.
    LOOP AT lt_tag INTO lv_tag.
      cl_abap_unit_assert=>assert_equals( exp = lv_tag
                                          act = lo_struct->tag( sy-tabix )
                                          msg = |element { sy-tabix }| ).
    ENDLOOP.
    lv_content = mo_pdf->page( 1 )->content( ).
    " a header cell without a title has no content, the others one each
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_content
                                                     sub = `/TH << /MCID ` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = count( val = lv_content
                                                     sub = `/TD << /MCID ` ) ).
    temp48 = boolc( lv_content CS
|/Artifact BMC\n50 773.39 100 18.5 re B\nEMC\n/TH << /MCID 0 >> BDC| ).
    cl_abap_unit_assert=>assert_true( temp48 ).
    " as many marks as ends, nothing drawn outside of them
    cl_abap_unit_assert=>assert_equals( exp = count( val = lv_content
                                                     sub = `EMC` )
                                        act = count( val = lv_content
                                                     sub = ` BDC` ) + count( val = lv_content
                                                                             sub = ` BMC` ) ).
  ENDMETHOD.

  METHOD tagged_table_repeats.
    " the header row a page break repeats is read once: on the next page
    " it is an artifact, as the rows of a carry-over are
    DATA lt_row TYPE ty_t_row.
      DATA temp122 TYPE ltcl_layout=>ty_s_row.
    DATA temp123 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp124 LIKE LINE OF temp123.
    DATA temp18 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_table_options.
    DATA temp22 TYPE string_table.
    DATA lv_first TYPE string.
    DATA lv_second TYPE string.
    mo_pdf->set_pdfua( ).
    DO 50 TIMES.
      CLEAR temp122.
      temp122-name = |Row { sy-index }|.
      temp122-qty = sy-index.
      INSERT temp122 INTO TABLE lt_row.
    ENDDO.
    CLEAR temp123.
    CLEAR temp124.
    temp124-name = `NAME`.
    temp124-title = `Name`.
    temp124-width = 100.
    INSERT temp124 INTO TABLE temp123.
    CLEAR temp124.
    temp124-name = `QTY`.
    temp124-title = `Qty`.
    temp124-width = 100.
    temp124-align = `R`.
    INSERT temp124 INTO TABLE temp123.
    CLEAR temp18.
    CLEAR temp22.
    INSERT `QTY` INTO TABLE temp22.
    temp18-t_sum = temp22.
    temp18-carry = abap_true.
    mo_layout->table( columns = temp123
                      rows    = lt_row
                      options = temp18 ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = mo_pdf->page_count( ) ).
    lv_first = mo_pdf->page( 1 )->content( ).
    lv_second = mo_pdf->page( 2 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = count( val = lv_first
                                                     sub = `/TH << /MCID ` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = count( val = lv_second
                                                     sub = `/TH << /MCID ` ) ).
    " the header and the carry-over are drawn on the second page all the same
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 2
                                                     text = `Name` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 2
                                                     text = `Brought forward` ) ).
    " 50 rows and the total, two cells each, over both pages
    cl_abap_unit_assert=>assert_equals( exp = 102
                                        act = count( val = lv_first
                                                     sub = `/TD << /MCID ` ) + count( val = lv_second
                                                                                      sub = `/TD << /MCID ` ) ).
    " one table, one header row, 50 rows, the total: the last element is its last cell
    cl_abap_unit_assert=>assert_equals( exp = `TD` act = mo_pdf->structure( )->tag( 2 + 3 + 51 * 3 ) ).
    cl_abap_unit_assert=>assert_initial( mo_pdf->structure( )->tag( 3 + 3 + 51 * 3 ) ).
  ENDMETHOD.

  METHOD tagged_margins.
    DATA lv_content TYPE string.
    DATA temp49 TYPE xsdboolean.
    " header and footer are on every page and read on none
    mo_pdf->set_pdfua( ).
    mo_layout->text( `body` ).
    mo_layout->set_header( `head` ).
    mo_layout->set_footer( `Page {page}` ).
    mo_layout->finish( ).
    lv_content = mo_pdf->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_content
                                                     sub = ` BDC` ) ).
    temp49 = boolc( lv_content CS |EMC\n/Artifact BMC\nBT /F1 8 Tf| ).
    cl_abap_unit_assert=>assert_true( temp49 ).
    cl_abap_unit_assert=>assert_initial( mo_pdf->structure( )->tag( 3 ) ).
  ENDMETHOD.

  METHOD right_to_left_lines.
    " a paragraph that starts with a Hebrew letter: every line of it runs
    " from right to left, also one that starts with a Latin word - a
    " mark in front of the line says so
    DATA lv_alef TYPE string.
    DATA lt_line TYPE string_table.
    FIELD-SYMBOLS <temp125> LIKE LINE OF lt_line.
    DATA temp126 LIKE sy-tabix.
    FIELD-SYMBOLS <temp127> LIKE LINE OF lt_line.
    DATA temp128 LIKE sy-tabix.
    FIELD-SYMBOLS <temp129> LIKE LINE OF lt_line.
    DATA temp130 LIKE sy-tabix.
    lv_alef = zabapdoc_cl_adoc_pdf_font_std=>char( 1488 ).
    lt_line = mo_layout->wrap( val   = |{ lv_alef } aa bb|
                                     width = 30 ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_line ) ).
    temp126 = sy-tabix.
    READ TABLE lt_line INDEX 1 ASSIGNING <temp125>.
    sy-tabix = temp126.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = |{ zabapdoc_cl_adoc_pdf_bidi=>mark( ) }{ lv_alef } aa|
                                        act = <temp125> ).
    temp128 = sy-tabix.
    READ TABLE lt_line INDEX 2 ASSIGNING <temp127>.
    sy-tabix = temp128.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = |{ zabapdoc_cl_adoc_pdf_bidi=>mark( ) }bb|
                                        act = <temp127> ).
    " a paragraph from left to right with a Hebrew word in it has none
    lt_line = mo_layout->wrap( val   = |aa { lv_alef } bb|
                               width = 30 ).
    temp130 = sy-tabix.
    READ TABLE lt_line INDEX 1 ASSIGNING <temp129>.
    sy-tabix = temp130.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = |aa { lv_alef }|
                                        act = <temp129> ).
    " drawn, the mark is gone and the line is turned: aa stands before
    " the letter, which Courier writes as a question mark
    mo_layout->text( val   = |{ lv_alef } aa|
                     align = `R` ).
    cl_abap_unit_assert=>assert_equals( exp = |BT /F1 10 Tf 521.28 783.28 Td <6161203F> Tj ET|
                                        act = mo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD right_to_left_justified.
    " justified: the words of a line from right to left are spread in the
    " order they are drawn in, the last line of the paragraph ends at the
    " right margin. 82 characters fit into a line
    DATA lv_alef TYPE string.
    DATA lv_word TYPE string.
    DATA lv_content TYPE string.
    TYPES temp2 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_show TYPE temp2.
    FIELD-SYMBOLS <temp131> LIKE LINE OF lt_show.
    DATA temp132 LIKE sy-tabix.
    FIELD-SYMBOLS <temp133> LIKE LINE OF lt_show.
    DATA temp134 LIKE sy-tabix.
    FIELD-SYMBOLS <temp135> LIKE LINE OF lt_show.
    DATA temp136 LIKE sy-tabix.
    lv_alef = zabapdoc_cl_adoc_pdf_font_std=>char( 1488 ).
    lv_word = repeat( val = `x`
                            occ = 40 ).
    mo_layout->text( val   = |{ lv_alef } { lv_word } { lv_word } end|
                     align = `J` ).
    lv_content = mo_pdf->page( 1 )->content( ).
    SPLIT lv_content AT |\n| INTO TABLE lt_show.
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( lt_show ) ).
    " the first line: the long word at the left margin, the letter - a
    " question mark in Courier - at the right one
    temp132 = sy-tabix.
    READ TABLE lt_show INDEX 1 ASSIGNING <temp131>.
    sy-tabix = temp132.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = |BT /F1 10 Tf 50 783.28 Td { mo_font->encode( lv_word ) } Tj ET|
                                        act = <temp131> ).
    temp134 = sy-tabix.
    READ TABLE lt_show INDEX 2 ASSIGNING <temp133>.
    sy-tabix = temp134.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = |BT /F1 10 Tf 539.28 783.28 Td <3F> Tj ET|
                                        act = <temp133> ).
    " the last line: 44 characters that end at 545.28
    temp136 = sy-tabix.
    READ TABLE lt_show INDEX 3 ASSIGNING <temp135>.
    sy-tabix = temp136.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = |BT /F1 10 Tf 281.28 770.78 Td { mo_font->encode( |{ lv_word } end| ) } Tj ET|
                                        act = <temp135> ).
  ENDMETHOD.

  METHOD markup_escaped_bracket.
    " <lt> is a < of the text: what follows it is no tag. A line the
    " layout hands back writes it so where it would be one
    DATA temp137 TYPE string_table.
    DATA lv_content TYPE string.
    DATA temp50 TYPE xsdboolean.
    DATA temp51 TYPE xsdboolean.
    CLEAR temp137.
    INSERT `<lt>b> is <b>bold</b>` INTO TABLE temp137.
    cl_abap_unit_assert=>assert_equals(
        exp = temp137
        act = mo_layout->wrap_markup( val   = `<lt>b> is <b>bold</b>`
                                      width = 500 ) ).
    mo_layout->rich_text( `<lt>b> is <b>bold</b>` ).
    lv_content = mo_pdf->page( 1 )->content( ).
    temp50 = boolc( lv_content CS |BT /F1 10 Tf 50 783.28 Td { mo_font->encode( `<b> is ` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp50 ).
    temp51 = boolc( lv_content CS |BT /F2 10 Tf 92 783.28 Td { mo_font->encode( `bold` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp51 ).
  ENDMETHOD.

  METHOD table_right_to_left.
    " the first column ends at the right margin, the second one stands
    " left of it; a column without an alignment ends at its right edge
    DATA temp139 TYPE ty_t_row.
    DATA temp140 LIKE LINE OF temp139.
    DATA lt_row LIKE temp139.
    DATA temp141 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp142 LIKE LINE OF temp141.
    DATA temp19 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_table_options.
    DATA lv_content TYPE string.
    DATA temp52 TYPE xsdboolean.
    DATA temp53 TYPE xsdboolean.
    DATA temp54 TYPE xsdboolean.
    DATA temp55 TYPE xsdboolean.
    DATA temp56 TYPE xsdboolean.
    DATA temp143 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp144 LIKE LINE OF temp143.
    DATA temp20 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_table_options.
    DATA temp57 TYPE xsdboolean.
    DATA temp58 TYPE xsdboolean.
    CLEAR temp139.
    temp140-name = `Nut`.
    temp140-qty = 7.
    INSERT temp140 INTO TABLE temp139.
    lt_row = temp139.
    CLEAR temp141.
    CLEAR temp142.
    temp142-name = `NAME`.
    temp142-title = `Name`.
    temp142-width = 100.
    INSERT temp142 INTO TABLE temp141.
    CLEAR temp142.
    temp142-name = `QTY`.
    temp142-title = `Qty`.
    temp142-width = 0.
    temp142-align = `L`.
    INSERT temp142 INTO TABLE temp141.
    CLEAR temp19.
    temp19-rtl = abap_true.
    mo_layout->table( columns = temp141
                      rows    = lt_row
                      options = temp19 ).
    lv_content = mo_pdf->page( 1 )->content( ).
    temp52 = boolc( lv_content CS |0.91 0.91 0.91 rg\n445.28 773.39 100 18.5 re B| ).
    cl_abap_unit_assert=>assert_true( temp52 ).
    temp53 = boolc( lv_content CS `50 773.39 395.28 18.5 re B` ).
    cl_abap_unit_assert=>assert_true( temp53 ).
    temp54 = boolc( lv_content CS `445.28 754.89 100 18.5 re S` ).
    cl_abap_unit_assert=>assert_true( temp54 ).
    " `Nut` is 18 wide and ends three points before the line at 545.28
    temp55 = boolc( lv_content CS `q 0 0 0 rg BT /F1 10 Tf 524.28 761.78 Td <4E7574> Tj ET Q` ).
    cl_abap_unit_assert=>assert_true(
        temp55 ).
    temp56 = boolc( lv_content CS `q 0 0 0 rg BT /F1 10 Tf 53 761.78 Td <37> Tj ET Q` ).
    cl_abap_unit_assert=>assert_true(
        temp56 ).

    " a table that is narrower than the page stands at the right margin,
    " and so does the line below its rows
    fresh( ).
    CLEAR temp143.
    temp144-name = `NAME`.
    temp144-width = 100.
    INSERT temp144 INTO TABLE temp143.
    temp144-name = `QTY`.
    temp144-width = 100.
    INSERT temp144 INTO TABLE temp143.
    CLEAR temp20.
    temp20-rtl = abap_true.
    temp20-border = zabapdoc_cl_adoc_pdf_layout=>cs_border-rows.
    mo_layout->table( columns = temp143
                      rows    = lt_row
                      options = temp20 ).
    lv_content = mo_pdf->page( 1 )->content( ).
    temp57 = boolc( lv_content CS `345.28 773.39 m 545.28 773.39 l S` ).
    cl_abap_unit_assert=>assert_true( temp57 ).
    temp58 = boolc( lv_content CS |BT /F1 10 Tf 436.28 780.28 Td <37> Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp58 ).
  ENDMETHOD.

  METHOD indent_moves_the_margin.
    mo_layout->indent( 20 ).
    cl_abap_unit_assert=>assert_equals( exp = `70` act = num( mo_layout->margin_left( ) ) ).
    mo_layout->text( `a` ).
    mo_layout->indent( -20 ).
    mo_layout->text( `b` ).
    cl_abap_unit_assert=>assert_equals(
        exp = |BT /F1 10 Tf 70 783.28 Td <61> Tj ET\nBT /F1 10 Tf 50 770.78 Td <62> Tj ET|
        act = mo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD right_to_left_markup.
    " a line with markup is put into the order it is drawn in as a whole:
    " the bold word of a line from right to left stands at the left, the
    " Hebrew letter - a question mark in Courier - at the right margin
    DATA lv_alef TYPE string.
    DATA lt_line TYPE string_table.
    FIELD-SYMBOLS <temp145> LIKE LINE OF lt_line.
    DATA temp146 LIKE sy-tabix.
    lv_alef = zabapdoc_cl_adoc_pdf_font_std=>char( 1488 ).
    mo_layout->rich_text( val   = |{ lv_alef } <b>ab</b>|
                          align = `R` ).
    cl_abap_unit_assert=>assert_equals(
        exp = |BT /F2 10 Tf 521.28 783.28 Td { mo_font->encode( `ab` ) } Tj ET\n| &&
              |BT /F1 10 Tf 533.28 783.28 Td <203F> Tj ET|
        act = mo_pdf->page( 1 )->content( ) ).
    " the lines of such a paragraph carry the mark of its direction
    lt_line = mo_layout->wrap_markup( val   = |{ lv_alef } <b>ab</b>|
                                            width = 500 ).
    temp146 = sy-tabix.
    READ TABLE lt_line INDEX 1 ASSIGNING <temp145>.
    sy-tabix = temp146.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = |{ zabapdoc_cl_adoc_pdf_bidi=>mark( ) }{ lv_alef } <b>ab</b>|
                                        act = <temp145> ).
    " the right margin moves like the left one
    fresh( ).
    mo_layout->indent( val   = 20
                       right = abap_true ).
    mo_layout->text( val   = `ab`
                     align = `R` ).
    cl_abap_unit_assert=>assert_equals( exp = `BT /F1 10 Tf 513.28 783.28 Td <6162> Tj ET`
                                        act = mo_pdf->page( 1 )->content( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `50` act = num( mo_layout->margin_left( ) ) ).
  ENDMETHOD.

  METHOD markup_over_line_feeds.
    " what is open where a line ends is open in the next one again; a line
    " that is whole stays as it is written
    DATA temp147 TYPE string_table.
    DATA temp149 TYPE string_table.
    DATA lv_content TYPE string.
    CLEAR temp147.
    INSERT `a <b>one` INTO TABLE temp147.
    INSERT `` INTO TABLE temp147.
    INSERT `<b>two</b> c` INTO TABLE temp147.
    INSERT `<B>d</B> < e` INTO TABLE temp147.
    cl_abap_unit_assert=>assert_equals(
        exp = temp147
        act = zabapdoc_cl_adoc_pdf_layout=>markup_lines( |a <b>one\n\ntwo</b> c\n<B>d</B> < e| ) ).
    CLEAR temp149.
    INSERT `a` INTO TABLE temp149.
    INSERT `b` INTO TABLE temp149.
    cl_abap_unit_assert=>assert_equals(
        exp = temp149
        act = zabapdoc_cl_adoc_pdf_layout=>markup_lines( |a\nb| ) ).
    " and so it is drawn: both lines in the second font, the bold one
    mo_layout->rich_text( |<b>one\ntwo</b>| ).
    lv_content = mo_layout->page( )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = count( val = lv_content sub = `BT /F2 ` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = count( val = lv_content sub = `BT /F1 ` ) ).
  ENDMETHOD.

  METHOD table_sum_larger_than_values.
    " the sum of values has more digits than their type
    TYPES:
      BEGIN OF ty_s_small,
        name TYPE string,
        qty  TYPE p LENGTH 2 DECIMALS 1,
        pcs  TYPE i,
      END OF ty_s_small.
    TYPES temp3 TYPE STANDARD TABLE OF ty_s_small WITH DEFAULT KEY.
DATA lt_row TYPE temp3.
    DATA temp151 LIKE lt_row.
    DATA temp152 LIKE LINE OF temp151.
    DATA temp153 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp154 LIKE LINE OF temp153.
    DATA temp21 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_table_options.
    DATA temp24 TYPE string_table.
    CLEAR temp151.
    temp152-name = `A`.
    temp152-qty = '99.5'.
    temp152-pcs = 2000000000.
    INSERT temp152 INTO TABLE temp151.
    temp152-name = `B`.
    temp152-qty = '99.5'.
    temp152-pcs = 2000000000.
    INSERT temp152 INTO TABLE temp151.
    lt_row = temp151.
    CLEAR temp153.
    temp154-name = `NAME`.
    temp154-title = `Name`.
    temp154-width = 100.
    temp154-align = `L`.
    INSERT temp154 INTO TABLE temp153.
    temp154-name = `QTY`.
    temp154-title = `Qty`.
    temp154-width = 100.
    temp154-align = `R`.
    INSERT temp154 INTO TABLE temp153.
    temp154-name = `PCS`.
    temp154-title = `Pcs`.
    temp154-width = 100.
    temp154-align = `R`.
    INSERT temp154 INTO TABLE temp153.
    CLEAR temp21.
    CLEAR temp24.
    INSERT `QTY` INTO TABLE temp24.
    INSERT `PCS` INTO TABLE temp24.
    temp21-t_sum = temp24.
    mo_layout->table( columns = temp153
                      rows    = lt_row
                      options = temp21 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `199.0` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `4000000000` ) ).
  ENDMETHOD.

  METHOD table_header_with_a_row.
    DATA temp155 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp156 LIKE LINE OF temp155.
    DATA temp22 TYPE ty_t_row.
    DATA temp23 LIKE LINE OF temp22.
    DATA temp26 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_table_options.
    DATA temp1 TYPE string_table.
    " a header row is not left alone at the end of a page: with its first
    " row it goes to the next one, and nothing is carried there
    mo_layout->text( `above` ).
    mo_layout->set_y( 760 ).
    CLEAR temp155.
    temp156-name = `NAME`.
    temp156-title = `Name`.
    temp156-width = 100.
    temp156-align = `L`.
    INSERT temp156 INTO TABLE temp155.
    temp156-name = `QTY`.
    temp156-title = `Qty`.
    temp156-width = 100.
    temp156-align = `R`.
    INSERT temp156 INTO TABLE temp155.
    CLEAR temp22.
    temp23-name = `Nut`.
    temp23-qty = 7.
    INSERT temp23 INTO TABLE temp22.
    CLEAR temp26.
    CLEAR temp1.
    INSERT `QTY` INTO TABLE temp1.
    temp26-t_sum = temp1.
    temp26-carry = abap_true.
    mo_layout->table( columns = temp155
                      rows    = temp22
                      options = temp26 ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = mo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( page = 1 text = `Name` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( page = 1 text = `Carried forward` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = `Name` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( page = 2 text = `Brought forward` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = `Nut` ) ).
  ENDMETHOD.

  METHOD markup_color_is_hex.
    " what is no colour is text, and no error
    mo_layout->rich_text( `a <color=zzzzzz>b</color>` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `a <color=zzzzzz>b` ) ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_grouped DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS grouped FOR TESTING.
ENDCLASS.
CLASS ltcl_grouped IMPLEMENTATION.
  METHOD grouped.
    DATA doc TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA layout TYPE REF TO zabapdoc_cl_adoc_pdf_layout.
    DATA temp157 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA temp158 LIKE LINE OF temp157.
    DATA temp24 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_groups.
    DATA temp25 LIKE LINE OF temp24.
    DATA temp27 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_text_row.
    DATA temp3 TYPE string_table.
    DATA temp29 TYPE string_table.
    doc = zabapdoc_cl_adoc_pdf=>create( ).
    CREATE OBJECT layout TYPE zabapdoc_cl_adoc_pdf_layout EXPORTING PDF = doc.
    layout->set_font( font = doc->font( ) size = 11 ).
    CLEAR temp157.
    temp158-title = `Part`.
    INSERT temp158 INTO TABLE temp157.
    temp158-title = `Net`.
    INSERT temp158 INTO TABLE temp157.
    CLEAR temp24.
    temp25-heading = `North`.
    CLEAR temp27.
    CLEAR temp3.
    INSERT `Pump` INTO TABLE temp3.
    INSERT `15` INTO TABLE temp3.
    INSERT temp3 INTO TABLE temp27.
    temp25-rows = temp27.
    CLEAR temp29.
    INSERT `Total` INTO TABLE temp29.
    INSERT `15` INTO TABLE temp29.
    temp25-subtotal = temp29.
    INSERT temp25 INTO TABLE temp24.
    layout->grouped( columns = temp157
                     groups  = temp24 ).
    layout->finish( ).
    cl_abap_unit_assert=>assert_not_initial( doc->render( ) ).
  ENDMETHOD.
ENDCLASS.
